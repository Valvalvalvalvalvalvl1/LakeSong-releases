extends Node3D
## LakeSong: two-player voxel clearing for blind and visual players together.
## Built-in speech only, direct connection, Vintage Story-style cooking.
## Host-authoritative shared state: inventory, campfire, gathered nodes,
## placed blocks, chat. Single player runs the same host logic offline.

const Core := preload("res://scripts/core.gd")
const AudioScript := preload("res://scripts/audio.gd")
const KeybindSettingsScript := preload("res://scripts/settings/keybind_settings.gd")
const KeybindSettingsPanelScene := preload("res://scenes/menus/keybind_settings_panel.tscn")

const SIZE := 36
const HALF := SIZE / 2
const DEFAULT_PORT := 47770
const DISCOVERY_PORT := 47771
const HOST_BIND_ADDRESS := "*"  # all interfaces: LAN-accessible, not localhost-only
const CAMP := Vector3(-5.0, 0.0, 1.0)
const LAKE_CENTER := Vector2(10.0, 10.0)
const SAVE_PATH := "user://lakesong_save.json"
const SETTINGS_PATH := "user://lakesong_settings.cfg"
const CRASH_LOG_PATH := "user://lakesong_crash_log.txt"
# Player collision cylinder (feet at player_pos.y). Movement, sliding,
# and depenetration all use this radius against solid footprints, so
# the camera centre can never end up inside a rock, trunk, bush,
# campfire, placed block, or steep terrain cell.
const PLAYER_RADIUS := 0.35
const PLAYER_HEIGHT := 1.7
const STEP_UP := 1.15

# Settings (persisted)
var speech_rate := 1.0
var speech_volume := 80.0
var sound_volume := 0.8
var announce_amount := 1  # 0 minimal, 1 normal, 2 verbose
var brightness := 1.0
var saturation := 1.0
var fov := 70.0
var camera_motion := false
var speech_voice_id := ""
var speech_enabled := true  # persistent Options toggle: Speech: On/Off
var keybind_settings: Node  # KeybindSettings node (scripts/settings/keybind_settings.gd)

# Game state
var in_game := false
var is_host := true
var inv: Core.Inventory = Core.Inventory.new()
var fire: Core.Campfire = Core.Campfire.new()
var interactables: Array = []  # {id, kind, pos, label, amount, node}
var removed_ids: Dictionary = {}
var placed: Dictionary = {}  # "x,y,z" -> block type
var placed_nodes: Dictionary = {}
var hunger := 100.0
var selected_block := "plank_block"
var beacon_on := false
var saved_player_pos := Vector3.ZERO
var has_saved_player_pos := false
# Crash investigation: ring buffer of recent action names only (no
# chat text, no PIN, no addresses), flushed to CRASH_LOG_PATH on
# gather/state changes so an unreproduced crash leaves evidence.
var crash_log_lines: Array[String] = []
var crash_log_previous_unclean := false
var depenetration_count := 0
var last_depenetrate_announce_msec := -100000

# Player
var player_pos := Vector3(-5.0, 1.5, 4.0)
var yaw := 0.6
var pitch := -0.08
var vel_y := 0.0
var on_ground := true
var step_accum := 0.0
var bob_t := 0.0

var camera: Camera3D
var env: WorldEnvironment
var audio: Node
var sun: DirectionalLight3D
var fire_light: OmniLight3D
var fire_visual: Node3D
var partner_marker: Node3D
var partner_pos := Vector3.ZERO
var partner_known := false
var my_id := 1

# UI
var hud_label: Label
var announce_label: Label
var menu_panel: Control
var join_panel: Control
var options_panel: Control
var keybind_panel: Control  # KeybindSettingsPanel scene instance
var keybind_box: VBoxContainer
var keybind_options_index := -1
var help_menu_button: Button
var stop_speech_button: Button
var pause_panel: Control
var fire_panel: Control
var inv_panel: Control
var chat_panel: Control
var chat_log: RichTextLabel
var chat_lines: Array[String] = []
var chat_input: LineEdit
var ip_input: LineEdit
var port_input: LineEdit
var join_button: Button
var speech_toggle_button: Button
var join_cancel_button: Button
var join_status_label: Label
var connecting := false
var join_peer: WebSocketMultiplayerPeer = null
var join_time_left := 0.0
const JOIN_TIMEOUT_SECONDS := 20.0
var pin_input: LineEdit
var join_pin_button: Button
var host_pin := ""
var join_pin := ""
var searching := false
var saw_wrong_pin_host := false
var discovery_peer: PacketPeerUDP = null
var discovery_broadcasting := false
var discovery_timer := 0.0
var pending_auth: Dictionary = {}  # peer id -> seconds left to present PIN
var fire_box: VBoxContainer
var inv_box: VBoxContainer
var menu_buttons: Array = []
var options_return: Control = null
var options_return_text := ""
var options_return_index := -1
var options_back_button: Button
var help_panel: Control
var gps_panel: Control
var log_panel: Control
var help_box: VBoxContainer
var gps_box: VBoxContainer
var log_box: VBoxContainer
const LOG_MAX := 50
var announcement_log: Array[String] = []
var last_spoken := ""
var suppress_next_button_speech := false
var last_button_spoken: Button = null
var all_boxes: Array = []
# Focus guard state: the entry keyboard focus is supposed to be on.
# Rapid Enter used to deselect the whole menu (panel rebuilds freed the
# focused button and deferred restore could re-focus the dying button,
# which then freed and left focus null, requiring a mouse click).
var focus_intended_panel: Control = null
var focus_intended_text := ""
var focus_intended_index := -1
var focus_guard_recoveries := 0
var activation_in_progress := false
var activation_lock_until_msec := 0
var last_activation_msec := -100000
var last_activation_text := ""
const ACTIVATION_LOCK_MSEC := 180
var help_return: Control = null
var help_return_text := ""
var help_return_index := -1

var faced_label := ""
var faced_id := ""
var faced_announced_id := ""
var last_announce_text := ""
var last_announce_msec := -100000
var cook_half_announced := false
var timers := {"sync": 0.0, "beacon": 0.0, "hunger": 0.0}
var mp_test_mode := ""
var mp_test_done := false
var shot_mode := false


func _crash_log(event: String, flush: bool = false) -> void:
	crash_log_lines.append("%d %s" % [Time.get_ticks_msec(), event])
	while crash_log_lines.size() > 40:
		crash_log_lines.pop_front()
	if flush:
		_flush_crash_log()


func _flush_crash_log() -> void:
	var f := FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
	if f:
		f.store_string("LakeSong last-actions log. Action names only; no chat text, no PIN, no addresses.\n")
		f.store_string("clean_exit=false\n")
		for line in crash_log_lines:
			f.store_string(line + "\n")
		f.flush()


func _crash_log_session_start() -> void:
	if FileAccess.file_exists(CRASH_LOG_PATH):
		var f := FileAccess.open(CRASH_LOG_PATH, FileAccess.READ)
		if f:
			var prev := f.get_as_text()
			crash_log_previous_unclean = prev.contains("clean_exit=false")
	_crash_log("session_start previous_unclean=%s" % str(crash_log_previous_unclean), true)


var _quitting := false


func _quit_clean(code: int = 0) -> void:
	# Single exit route. Stopping audio in _exit_tree is too late: the
	# audio server still holds the active AudioStreamPlaybackWAV (and
	# its AudioStreamWAV) past ObjectDB cleanup, leaking 2 instances.
	# Stop players, drop stream refs, give the server frames to
	# release playbacks, then quit.
	if _quitting:
		return
	_quitting = true
	if audio:
		audio.shutdown()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(0.05).timeout
	get_tree().quit(code)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_clean(0)


func _ready() -> void:
	get_tree().auto_accept_quit = false
	Engine.max_fps = 60  # cap frame churn/CPU on small computers
	_crash_log_session_start()
	audio = AudioScript.new()
	add_child(audio)
	keybind_settings = KeybindSettingsScript.new()
	keybind_settings.name = "KeybindSettings"
	add_child(keybind_settings)  # _ready loads bindings/profiles paths
	_load_settings()
	_build_world_data()
	_build_rendering()
	_build_ui()
	_fit_all_panels()
	_apply_settings()
	var args := OS.get_cmdline_user_args()
	if "--keybind-shot" in args:
		_keybind_shot()
		return
	if "--selftest" in args:
		_run_selftest()
		return
	if "--leaktest" in args:
		_run_leaktest()
		return
	if "--mp-host" in args:
		mp_test_mode = "host"
		start_host()
		_mp_timeout(25.0)
	elif "--mp-client" in args:
		mp_test_mode = "client"
		start_join("127.0.0.1", DEFAULT_PORT)
		_mp_timeout(25.0)
	elif "--mp-pin-client" in args:
		mp_test_mode = "client"
		show_panel(join_panel)
		start_pin_search(OS.get_environment("LAKESONG_MP_PIN"))
		_mp_timeout(25.0)
	elif "--shots" in args:
		shot_mode = true
		start_host(true)
		_take_shots()
	else:
		show_menu()


# ---------------------------------------------------------------- settings
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		speech_rate = float(cfg.get_value("s", "speech_rate", speech_rate))
		speech_volume = float(cfg.get_value("s", "speech_volume", speech_volume))
		sound_volume = float(cfg.get_value("s", "sound_volume", sound_volume))
		announce_amount = int(cfg.get_value("s", "announce_amount", announce_amount))
		brightness = float(cfg.get_value("s", "brightness", brightness))
		saturation = float(cfg.get_value("s", "saturation", saturation))
		fov = float(cfg.get_value("s", "fov", fov))
		camera_motion = bool(cfg.get_value("s", "camera_motion", camera_motion))
		speech_voice_id = str(cfg.get_value("s", "speech_voice_id", speech_voice_id))
		speech_enabled = bool(cfg.get_value("s", "speech_enabled", speech_enabled))
	if speech_toggle_button:
		speech_toggle_button.text = speech_toggle_label()


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # preserve keybinds section owned by KeybindSettings node
	cfg.set_value("s", "speech_rate", speech_rate)
	cfg.set_value("s", "speech_volume", speech_volume)
	cfg.set_value("s", "sound_volume", sound_volume)
	cfg.set_value("s", "announce_amount", announce_amount)
	cfg.set_value("s", "brightness", brightness)
	cfg.set_value("s", "saturation", saturation)
	cfg.set_value("s", "fov", fov)
	cfg.set_value("s", "camera_motion", camera_motion)
	cfg.set_value("s", "speech_voice_id", speech_voice_id)
	cfg.set_value("s", "speech_enabled", speech_enabled)
	cfg.save(SETTINGS_PATH)


func _apply_settings() -> void:
	if camera:
		camera.fov = fov
	if env and env.environment:
		env.environment.adjustment_brightness = brightness
		env.environment.adjustment_saturation = saturation
	if audio:
		audio.volume_db = linear_to_db(maxf(sound_volume, 0.001)) - 2.0
	_save_settings()

# ---------------------------------------------------------------- keybinds
# Architecture: KeybindSettings node (scripts/settings/) owns binding
# data, persistence, and profiles. KeybindSettingsPanel scene
# (scenes/menus/ + scripts/menus/) owns the menu and capture state.
# Main only instantiates/connects them, routes panel visibility and
# capture keys, and queries bindings for input/help/labels.
func _bound_key(action: String) -> int:
	return keybind_settings.bound_key(action)


func _key_name(code: int) -> String:
	return keybind_settings.key_name(code)


func _action_for_key(code: int) -> String:
	return keybind_settings.action_for_key(code)


func _event_key_code(event: InputEventKey) -> int:
	# Physical position first (layout-independent WASD etc.), falling
	# back to logical keycode for synthetic/headless events.
	return int(event.physical_keycode) if int(event.physical_keycode) != 0 else int(event.keycode)


func _bound_pressed(action: String) -> bool:
	return keybind_settings.is_pressed(action)


func _refresh_keybind_labels() -> void:
	if help_menu_button:
		help_menu_button.text = "Help (%s)." % _key_name(_bound_key("help"))
	if stop_speech_button:
		stop_speech_button.text = "Stop current speech (%s)." % _key_name(_bound_key("stop_speech"))
	if help_box:
		_build_help()
	if keybind_panel and keybind_panel.visible:
		keybind_panel.refresh()


func _open_keybinds() -> void:
	keybind_panel.capture_action = ""
	var owner := get_viewport().gui_get_focus_owner()
	keybind_options_index = _panel_entries(options_panel).find(owner) if owner != null else -1
	keybind_panel.refresh()
	show_panel(keybind_panel)


func _keybind_shot() -> void:
	# Rendered-path check for the separate keybind menu scene.
	show_panel(options_panel)
	_open_keybinds()
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png("/tmp/lakesong-keybind-panel.png")
	print("KEYBIND SHOT err=%d size=%s panel_visible=%s focus=%s" % [err, str(img.get_size()), str(keybind_panel.visible), _entry_text(get_viewport().gui_get_focus_owner())])
	_quit_clean(0 if err == OK else 1)


func _close_keybinds() -> void:
	keybind_panel.capture_action = ""
	show_panel(options_panel)
	var entry := _choose_entry(options_panel, "Keybind settings.", keybind_options_index)
	if entry != null:
		_focus_entry(options_panel, entry, true)


# ---------------------------------------------------------------- speech
# Two separate controls, do not conflate:
# - speech_enabled: persistent Options toggle ("Speech: On."/"Speech: Off.").
#   Off blocks every built-in utterance until turned back On; text still
#   records to the announcement log and HUD label.
# - stop_current_speech() (K key / "Stop current speech (K)."): temporary
#   interrupt of the current utterance/queue only; setting unchanged.
var _tts_voices_cache: Array = []
var speech_spoken_count := 0  # utterances accepted for TTS (test evidence)


func speak(text: String, interrupt: bool = true, record: bool = true) -> void:
	if text.strip_edges() == "":
		return
	if record:
		last_spoken = text
		if announcement_log.is_empty() or announcement_log[-1] != text:
			announcement_log.append(text)
			while announcement_log.size() > LOG_MAX:
				announcement_log.pop_front()
	if announce_label:
		announce_label.text = text
	if not speech_enabled:
		return  # Speech: Off. Log/HUD above still record visually.
	speech_spoken_count += 1
	if DisplayServer.get_name() == "headless":
		return
	if _tts_voices_cache.is_empty():
		_tts_voices_cache = DisplayServer.tts_get_voices_for_language("en")
	if _tts_voices_cache.is_empty():
		return  # No TTS voice available on this system; text still shown.
	var voice: String = _tts_voices_cache[0]
	if speech_voice_id in _tts_voices_cache:
		voice = speech_voice_id
	if interrupt:
		DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, voice, int(speech_volume), 1.0, speech_rate)


func _tts_stop_now() -> void:
	# Stops the current utterance and clears queued utterances.
	if DisplayServer.get_name() != "headless":
		DisplayServer.tts_stop()


func stop_current_speech() -> void:
	# Temporary only (K key): interrupt current speech/queue. The
	# persistent Speech: On/Off setting is not changed, so the next
	# announcement speaks normally when Speech is On, and stays silent
	# when Speech is Off.
	_tts_stop_now()
	if announce_label:
		announce_label.text = "Current speech stopped."


func speech_toggle_label() -> String:
	return "Speech: On." if speech_enabled else "Speech: Off."


func set_speech_enabled(enabled: bool) -> void:
	speech_enabled = enabled
	_save_settings()
	if speech_toggle_button:
		speech_toggle_button.text = speech_toggle_label()
	if enabled:
		speak("Speech on.")
	else:
		_tts_stop_now()
		# Recorded to log/HUD by speak(); not spoken, Speech is now Off.
		speak("Speech off.")


func announce(text: String, level: int = 1, interrupt: bool = true) -> void:
	# level 0 = always, 1 = normal+, 2 = verbose only.
	# Identical announcements inside the cooldown are dropped: periodic
	# callers (faced object, blocked movement, cooking progress) must
	# never loop or repeatedly truncate speech. Direct speak() calls
	# (focused button, player-triggered readouts) are not deduped.
	if level > announce_amount and level != 0:
		return
	var now := Time.get_ticks_msec()
	if text == last_announce_text and now - last_announce_msec < 4000:
		return
	last_announce_text = text
	last_announce_msec = now
	speak(text, interrupt)


# ---------------------------------------------------------------- world data
func height_at(x: int, z: int) -> int:
	var d_lake := Vector2(x, z).distance_to(LAKE_CENTER)
	if d_lake < 5.5:
		return -1
	if Vector2(x, z).distance_to(Vector2(11, -11)) < 4.0:
		return 1 if (x + z) % 3 != 0 else 2
	if absi(x) >= HALF - 2 or absi(z) >= HALF - 2:
		return 1
	return 0


func surface_at(x: int, z: int) -> String:
	var d_lake := Vector2(x, z).distance_to(LAKE_CENTER)
	if d_lake < 5.5:
		return "water"
	if d_lake < 7.0:
		return "sand"
	if Vector2(x, z).distance_to(Vector2(11, -11)) < 4.5:
		return "stone"
	if Vector2(x, z).distance_to(Vector2(CAMP.x, CAMP.z)) < 2.5:
		return "dirt"
	return "grass"


func _cell_coord(v: float) -> int:
	# Voxel cubes are centred on integer coordinates, so the cell that
	# visually contains v is round(v), not floor(v). Using floor put
	# collision half a block away from the rendered rock/terrain.
	return floori(v + 0.5)


func ground_top(x: float, z: float) -> float:
	# Support height under the player centre: terrain voxel, placed
	# blocks, and low steppable rocks the centre is over.
	var top := float(height_at(_cell_coord(x), _cell_coord(z))) + 0.5
	for key in placed:
		var p := _key_to_vec(key)
		if absf(x - p.x) <= 0.6 and absf(z - p.z) <= 0.6:
			top = maxf(top, p.y + 0.5)
	for it in interactables:
		if it["kind"] == "stone" and not removed_ids.has(it["id"]):
			var pos: Vector3 = it["pos"]
			if _point_in_obb(Vector2(x, z), Vector2(pos.x, pos.z), Vector2(0.45, 0.45), 0.4, 0.1):
				top = maxf(top, pos.y + 0.4)
	return top


# ---------------------------------------------------------------- collision
# Solids are oriented boxes (footprint + bottom/top). Steppable solids
# (low rocks, placed blocks) let the player step/jump on top instead
# of clipping in; non-steppable solids (trunks, bushes, campfire,
# steep terrain) block and slide. Depenetration guarantees recovery
# if a save load, placed block, or sync ever overlaps the player.
func _point_in_obb(p: Vector2, center: Vector2, half: Vector2, rot: float, grow: float = 0.0) -> bool:
	var local := (p - center).rotated(-rot)
	return absf(local.x) <= half.x + grow and absf(local.y) <= half.y + grow


func _circle_hits_obb(p: Vector2, radius: float, center: Vector2, half: Vector2, rot: float) -> bool:
	var local := (p - center).rotated(-rot)
	var closest := Vector2(clampf(local.x, -half.x, half.x), clampf(local.y, -half.y, half.y))
	return local.distance_to(closest) < radius - 0.002


func _solids_near(pos: Vector3) -> Array:
	var solids: Array = []
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var ip: Vector3 = it["pos"]
		if Vector2(ip.x - pos.x, ip.z - pos.z).length() > 4.0:
			continue
		match it["kind"]:
			"stone":
				solids.append({"label": "stone outcrop", "center": Vector2(ip.x, ip.z), "half": Vector2(0.45, 0.45), "rot": 0.4, "bottom": ip.y - 0.4, "top": ip.y + 0.4, "steppable": true})
			"tree":
				solids.append({"label": "tree", "center": Vector2(ip.x, ip.z), "half": Vector2(0.275, 0.275), "rot": 0.0, "bottom": ip.y - 1.5, "top": ip.y + 1.1, "steppable": false})
			"berries":
				solids.append({"label": "berry bush", "center": Vector2(ip.x, ip.z), "half": Vector2(0.45, 0.45), "rot": 0.0, "bottom": ip.y - 0.4, "top": ip.y + 0.4, "steppable": false})
			"campfire":
				var fire_top := 1.3 if fire.state in ["pot", "cooking", "done"] else 0.85
				solids.append({"label": "campfire", "center": Vector2(CAMP.x, CAMP.z), "half": Vector2(0.85, 0.85), "rot": 0.0, "bottom": 0.5, "top": fire_top, "steppable": false})
	for key in placed:
		var bp := _key_to_vec(key)
		if Vector2(bp.x - pos.x, bp.z - pos.z).length() > 4.0:
			continue
		solids.append({"label": "placed block", "center": Vector2(bp.x, bp.z), "half": Vector2(0.5, 0.5), "rot": 0.0, "bottom": bp.y - 0.5, "top": bp.y + 0.5, "steppable": true})
	# Steep terrain cells around the query point (outcrop steps, lake
	# bank, border ring): cells too high to step onto are solid walls.
	var cx := _cell_coord(pos.x)
	var cz := _cell_coord(pos.z)
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var h := height_at(cx + dx, cz + dz)
			var cell_top := float(h) + 0.5
			if cell_top - pos.y > STEP_UP:
				solids.append({"label": "rocky ground", "center": Vector2(cx + dx, cz + dz), "half": Vector2(0.5, 0.5), "rot": 0.0, "bottom": cell_top - 1.0, "top": cell_top, "steppable": false})
	return solids


func _solid_blocks(solid: Dictionary, p: Vector2, feet: float) -> bool:
	# True when the player cylinder at p/feet intersects this solid in
	# a way movement must refuse. Steppable solids within step height
	# are entered by stepping up (ground_top), never by clipping in.
	if feet >= float(solid["top"]) - 0.02:
		return false  # standing on or above it
	if feet + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
		return false  # entirely below it (head clearance is fine)
	if bool(solid["steppable"]) and float(solid["top"]) - feet <= STEP_UP:
		return false
	return _circle_hits_obb(p, PLAYER_RADIUS, solid["center"], solid["half"], float(solid["rot"]))


func _solid_penetration(solid: Dictionary, p: Vector2, feet: float) -> float:
	if feet >= float(solid["top"]) - 0.02:
		return 0.0
	if feet + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
		return 0.0
	if bool(solid["steppable"]) and float(solid["top"]) - feet <= STEP_UP and not _point_in_obb(p, solid["center"], solid["half"], float(solid["rot"])):
		return 0.0
	var local := (p - Vector2(solid["center"])).rotated(-float(solid["rot"]))
	var half: Vector2 = solid["half"]
	if absf(local.x) <= half.x and absf(local.y) <= half.y:
		return PLAYER_RADIUS + minf(half.x - absf(local.x), half.y - absf(local.y))
	var closest := Vector2(clampf(local.x, -half.x, half.x), clampf(local.y, -half.y, half.y))
	return maxf(0.0, PLAYER_RADIUS - local.distance_to(closest))


func _penetration_depth(pos: Vector3) -> float:
	var depth := 0.0
	for solid in _solids_near(pos):
		depth = maxf(depth, _solid_penetration(solid, Vector2(pos.x, pos.z), pos.y))
	return depth


func _overlapping_solid(pos: Vector3) -> Dictionary:
	# Deep overlap needing recovery: centre inside a solid footprint
	# below its top, or cylinder penetrating deeply. Merely touching
	# a wall or brushing a low rock edge is contact, not overlap, and
	# must never trigger a teleport-clear.
	var p := Vector2(pos.x, pos.z)
	for solid in _solids_near(pos):
		if pos.y >= float(solid["top"]) - 0.02:
			continue
		if pos.y + PLAYER_HEIGHT <= float(solid["bottom"]) + 0.02:
			continue
		if _point_in_obb(p, solid["center"], solid["half"], float(solid["rot"])):
			return solid
		if _solid_penetration(solid, p, pos.y) > 0.18:
			return solid
	return {}


func _position_free(pos: Vector3) -> bool:
	if absf(pos.x) > HALF - 1.0 or absf(pos.z) > HALF - 1.0:
		return false
	return _overlapping_solid(pos).is_empty() and _penetration_depth(pos) <= 0.05


func _depenetrate() -> bool:
	# Automatic recovery from any overlap (save load inside a rock,
	# block placed onto the player, partner sync): nearest free
	# space, spoken once, never a teleport across the map.
	var solid := _overlapping_solid(player_pos)
	if solid.is_empty():
		return false
	var label := str(solid["label"])
	# Standing on top of the same solid is the nearest free space.
	var on_top := Vector3(player_pos.x, float(solid["top"]), player_pos.z)
	if _position_free(on_top):
		player_pos = on_top
		vel_y = 0.0
		depenetration_count += 1
		_crash_log("depenetrate onto %s" % label, true)
		if Time.get_ticks_msec() - last_depenetrate_announce_msec > 4000:
			last_depenetrate_announce_msec = Time.get_ticks_msec()
			announce("Moved clear of the %s." % label, 0)
		return true
	for ring in range(1, 41):
		var r := ring * 0.1
		for i in 16:
			var a := TAU * i / 16.0
			var cand := Vector3(player_pos.x + cos(a) * r, player_pos.y, player_pos.z + sin(a) * r)
			var support := ground_top(cand.x, cand.z)
			if support - player_pos.y > STEP_UP or player_pos.y - support > 2.0:
				continue
			cand.y = support
			if _position_free(cand):
				player_pos = cand
				vel_y = 0.0
				depenetration_count += 1
				_crash_log("depenetrate from %s r=%.1f" % [label, r], true)
				if Time.get_ticks_msec() - last_depenetrate_announce_msec > 4000:
					last_depenetrate_announce_msec = Time.get_ticks_msec()
					announce("Moved clear of the %s." % label, 0)
				return true
	return false


func _key_to_vec(key: String) -> Vector3:
	var parts := key.split(",")
	return Vector3(int(parts[0]), int(parts[1]), int(parts[2]))


func _add_interactable(id: String, kind: String, pos: Vector3, label: String, amount: int = 1) -> void:
	interactables.append({"id": id, "kind": kind, "pos": pos, "label": label,
		"amount": amount, "node": null})


func _build_world_data() -> void:
	# Free existing visual holders first: resetting the data without
	# freeing nodes leaked a full set of holders on every save load /
	# new game cycle (found by gather/movement soak leak sampling).
	for it in interactables:
		if it["node"] != null and is_instance_valid(it["node"]):
			it["node"].queue_free()
	interactables.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261214
	# Forest edge: west and north tree lines.
	var tree_spots: Array[Vector2] = []
	for i in 14:
		tree_spots.append(Vector2(-9 - rng.randi_range(0, 7), -14 + i * 2 + rng.randi_range(0, 1)))
	for i in 10:
		tree_spots.append(Vector2(-14 + i * 3, -13 - rng.randi_range(0, 3)))
	for i in tree_spots.size():
		var t := tree_spots[i]
		var h := height_at(int(t.x), int(t.y))
		_add_interactable("tree%d" % i, "tree", Vector3(t.x, h + 1.5, t.y), "tree", 3)
	# Stone outcrop nodes.
	for i in 8:
		var x := 9 + rng.randi_range(0, 4)
		var z := -13 + rng.randi_range(0, 4)
		_add_interactable("stone%d" % i, "stone", Vector3(x, height_at(x, z) + 1.0, z), "stone outcrop", 2)
	# Dry grass tufts in the clearing.
	for i in 16:
		var x := rng.randi_range(-8, 6)
		var z := rng.randi_range(-8, 7)
		if surface_at(x, z) != "grass":
			continue
		_add_interactable("grass%d" % i, "dry_grass", Vector3(x, 0.8, z), "dry grass tuft")
	# Puffball mushrooms near the forest edge.
	for i in 10:
		var x := rng.randi_range(-10, -3)
		var z := rng.randi_range(-10, 8)
		if surface_at(x, z) == "water":
			continue
		_add_interactable("puff%d" % i, "puffball", Vector3(x, 0.7, z), "puffball mushroom")
	# Berry bushes.
	for i in 6:
		var x := rng.randi_range(-7, 5)
		var z := rng.randi_range(-9, 6)
		if surface_at(x, z) != "grass":
			continue
		_add_interactable("berry%d" % i, "berries", Vector3(x, 0.9, z), "berry bush", 2)
	# Camp items: pot, jug, firestarter, torch.
	_add_interactable("camp_pot", "pot", CAMP + Vector3(1.5, 0.7, 1.0), "cooking pot")
	_add_interactable("camp_jug", "jug", CAMP + Vector3(2.2, 0.7, 1.0), "empty jug")
	_add_interactable("camp_firestarter", "firestarter", CAMP + Vector3(1.5, 0.7, -1.0), "firestarter")
	_add_interactable("camp_torch", "torch", CAMP + Vector3(2.2, 0.7, 0.0), "torch")
	_add_interactable("campfire", "campfire", CAMP + Vector3(0, 0.6, 0), "campfire site", 999)
	_add_interactable("lake", "lake", Vector3(6.5, 0.4, 7.5), "lake shore", 999)


# ---------------------------------------------------------------- rendering
var _mat_cache: Dictionary = {}
var _mesh_cache: Dictionary = {}


func _mat(color: Color, rough: float = 0.95) -> StandardMaterial3D:
	# Cached: visual rebuilds must not allocate a new material per node
	# per state change (allocator/RAM growth over a session).
	var key := "%s|%f" % [color, rough]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	_mat_cache[key] = m
	return m


func _multimesh(transforms: Array, mesh: Mesh, mat: Material) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = mm
	inst.material_override = mat
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(inst)
	return inst


func _box(size: Vector3) -> BoxMesh:
	var key := "box|%s" % size
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var b := BoxMesh.new()
	b.size = size
	_mesh_cache[key] = b
	return b


func _sphere(radius: float, height: float) -> SphereMesh:
	var key := "sphere|%f|%f" % [radius, height]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var s := SphereMesh.new()
	s.radius = radius
	s.height = height
	_mesh_cache[key] = s
	return s


func _cylinder(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var key := "cyl|%f|%f|%f" % [top_radius, bottom_radius, height]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var c := CylinderMesh.new()
	c.top_radius = top_radius
	c.bottom_radius = bottom_radius
	c.height = height
	_mesh_cache[key] = c
	return c


func _build_rendering() -> void:
	# Soft daylight, gentle haze, muted palette: visual comfort requirements.
	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.25, 0.45, 0.68)
	sky_mat.sky_horizon_color = Color(0.62, 0.72, 0.78)
	sky_mat.ground_bottom_color = Color(0.42, 0.46, 0.38)
	sky_mat.ground_horizon_color = Color(0.72, 0.78, 0.74)
	sky.sky_material = sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.5
	e.fog_enabled = true
	e.fog_light_color = Color(0.76, 0.83, 0.86)
	e.fog_density = 0.008
	e.adjustment_enabled = true
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)

	camera = Camera3D.new()
	camera.fov = fov
	camera.far = 120.0
	add_child(camera)

	# Ground voxels grouped by surface, subtle per-instance tint variation.
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var by_surface: Dictionary = {"grass": [], "dirt": [], "sand": [], "stone": [], "lakebed": []}
	for x in range(-HALF, HALF):
		for z in range(-HALF, HALF):
			var h := height_at(x, z)
			var s := surface_at(x, z)
			var key := "lakebed" if s == "water" else s
			var t := Transform3D(Basis.IDENTITY, Vector3(x, h, z))
			by_surface[key].append(t)
			if h > 0:
				by_surface["dirt"].append(Transform3D(Basis.IDENTITY, Vector3(x, h - 1, z)))
	var palette := {
		"grass": Color(0.13, 0.3, 0.11), "dirt": Color(0.32, 0.23, 0.15),
		"sand": Color(0.5, 0.42, 0.28), "stone": Color(0.34, 0.35, 0.37),
		"lakebed": Color(0.25, 0.32, 0.24),
	}
	for key in by_surface:
		if by_surface[key].size() > 0:
			_multimesh(by_surface[key], _box(Vector3.ONE), _mat(palette[key]))

	# Water surface: calm, translucent, no flashing.
	var water := MeshInstance3D.new()
	var wm := _box(Vector3(10.6, 0.18, 10.6))
	water.mesh = wm
	var wmat := _mat(Color(0.12, 0.36, 0.48, 0.82), 0.25)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(LAKE_CENTER.x, 0.12, LAKE_CENTER.y)
	add_child(water)

	_refresh_interactable_visuals()
	_build_campfire_visual()
	_build_partner_marker()


func _marker(pos: Vector3, size: Vector3, color: Color, shape: String = "box") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	if shape == "sphere":
		mi.mesh = _sphere(size.x * 0.5, size.y)
	elif shape == "cone":
		mi.mesh = _cylinder(0.02, size.x * 0.5, size.y)
	else:
		mi.mesh = _box(size)
	mi.material_override = _mat(color)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	return mi


func _refresh_interactable_visuals() -> void:
	# Diff-based: keep unchanged nodes. Recreating every node, mesh, and
	# material on each state change churned the allocator and grew RAM.
	for it in interactables:
		if removed_ids.has(it["id"]):
			if it["node"] != null and is_instance_valid(it["node"]):
				it["node"].queue_free()
			it["node"] = null
			continue
		if it["node"] != null and is_instance_valid(it["node"]):
			continue
		var pos: Vector3 = it["pos"]
		var holder := Node3D.new()
		add_child(holder)
		it["node"] = holder
		match it["kind"]:
			"tree":
				var trunk := MeshInstance3D.new()
				trunk.mesh = _box(Vector3(0.55, 2.6, 0.55))
				trunk.material_override = _mat(Color(0.26, 0.18, 0.12))
				trunk.position = Vector3(pos.x, pos.y - 0.2, pos.z)
				trunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				holder.add_child(trunk)
				for off in [Vector3(0, 2.2, 0), Vector3(0.7, 1.7, 0.2), Vector3(-0.7, 1.8, -0.2), Vector3(0.1, 1.6, 0.7)]:
					var leaf := MeshInstance3D.new()
					leaf.mesh = _box(Vector3(1.5, 1.1, 1.5))
					leaf.material_override = _mat(Color(0.1, 0.27, 0.1))
					leaf.position = Vector3(pos.x, pos.y, pos.z) + off
					leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
					holder.add_child(leaf)
			"stone":
				var rock := MeshInstance3D.new()
				rock.mesh = _box(Vector3(0.9, 0.8, 0.9))
				rock.material_override = _mat(Color(0.36, 0.37, 0.39))
				rock.position = pos
				rock.rotation.y = 0.4
				holder.add_child(rock)
			"dry_grass":
				var tuft := MeshInstance3D.new()
				tuft.mesh = _cylinder(0.03, 0.28, 0.55)
				tuft.material_override = _mat(Color(0.55, 0.46, 0.22))
				tuft.position = pos
				holder.add_child(tuft)
			"puffball":
				var puff := MeshInstance3D.new()
				puff.mesh = _sphere(0.24, 0.44)
				puff.material_override = _mat(Color(0.78, 0.74, 0.65))
				puff.position = pos
				holder.add_child(puff)
			"berries":
				var bush := MeshInstance3D.new()
				bush.mesh = _box(Vector3(0.9, 0.8, 0.9))
				bush.material_override = _mat(Color(0.17, 0.36, 0.16))
				bush.position = pos
				holder.add_child(bush)
				for off in [Vector3(0.4, 0.2, 0.3), Vector3(-0.35, 0.35, -0.2), Vector3(0.1, 0.45, 0.42)]:
					var berry := MeshInstance3D.new()
					berry.mesh = _sphere(0.09, 0.18)
					berry.material_override = _mat(Color(0.55, 0.3, 0.45))
					berry.position = pos + off
					holder.add_child(berry)
			"pot":
				var pot := MeshInstance3D.new()
				pot.mesh = _cylinder(0.34, 0.28, 0.45)
				pot.material_override = _mat(Color(0.4, 0.36, 0.34), 0.6)
				pot.position = pos
				holder.add_child(pot)
			"jug":
				var jug := MeshInstance3D.new()
				jug.mesh = _cylinder(0.16, 0.22, 0.42)
				jug.material_override = _mat(Color(0.55, 0.42, 0.34), 0.6)
				jug.position = pos
				holder.add_child(jug)
			"firestarter", "torch":
				var stick := MeshInstance3D.new()
				stick.mesh = _box(Vector3(0.12, 0.7, 0.12))
				stick.material_override = _mat(Color(0.55, 0.42, 0.28) if it["kind"] == "firestarter" else Color(0.62, 0.45, 0.26))
				stick.position = pos
				stick.rotation.z = 0.35
				holder.add_child(stick)


var _fire_visual_state := "__unset__"


func _build_campfire_visual() -> void:
	if fire_visual and is_instance_valid(fire_visual) and _fire_visual_state == fire.state:
		return
	_fire_visual_state = fire.state
	if fire_visual and is_instance_valid(fire_visual):
		fire_visual.queue_free()
	fire_visual = Node3D.new()
	add_child(fire_visual)
	# Stone ring always marks the campfire site.
	for i in 8:
		var a := TAU * i / 8.0
		var stone := MeshInstance3D.new()
		stone.mesh = _box(Vector3(0.32, 0.24, 0.32))
		stone.material_override = _mat(Color(0.35, 0.36, 0.38))
		stone.position = CAMP + Vector3(cos(a) * 0.75, 0.62, sin(a) * 0.75)
		fire_visual.add_child(stone)
	if fire.state != "none":
		for i in 4:
			var log := MeshInstance3D.new()
			log.mesh = _box(Vector3(0.9, 0.18, 0.18))
			log.material_override = _mat(Color(0.25, 0.17, 0.11))
			log.position = CAMP + Vector3(0, 0.62, 0)
			log.rotation.y = i * PI / 4.0
			fire_visual.add_child(log)
	if fire.state in ["lit", "pot", "cooking", "done"]:
		var flame := MeshInstance3D.new()
		flame.mesh = _cylinder(0.05, 0.34, 0.75)
		var fm := _mat(Color(0.92, 0.55, 0.25, 0.85))
		fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fm.emission_enabled = true
		fm.emission = Color(0.9, 0.45, 0.15)
		fm.emission_energy_multiplier = 1.2
		flame.material_override = fm
		flame.position = CAMP + Vector3(0, 0.95, 0)
		fire_visual.add_child(flame)
		fire_light = OmniLight3D.new()
		fire_light.light_color = Color(1.0, 0.72, 0.45)
		fire_light.light_energy = 1.1
		fire_light.omni_range = 7.0
		fire_light.position = CAMP + Vector3(0, 1.4, 0)
		fire_visual.add_child(fire_light)
	if fire.state in ["pot", "cooking", "done"]:
		var pot := MeshInstance3D.new()
		pot.mesh = _cylinder(0.38, 0.32, 0.5)
		pot.material_override = _mat(Color(0.38, 0.34, 0.32), 0.55)
		pot.position = CAMP + Vector3(0, 1.05, 0)
		fire_visual.add_child(pot)
		if fire.state == "done":
			var soup := MeshInstance3D.new()
			soup.mesh = _cylinder(0.33, 0.33, 0.06)
			soup.material_override = _mat(Color(0.72, 0.6, 0.42), 0.4)
			soup.position = CAMP + Vector3(0, 1.3, 0)
			fire_visual.add_child(soup)


func _build_partner_marker() -> void:
	partner_marker = Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = _box(Vector3(0.55, 1.1, 0.35))
	body.material_override = _mat(Color(0.35, 0.48, 0.62))
	body.position.y = 0.95
	partner_marker.add_child(body)
	var head := MeshInstance3D.new()
	head.mesh = _box(Vector3(0.42, 0.42, 0.42))
	head.material_override = _mat(Color(0.82, 0.68, 0.55))
	head.position.y = 1.75
	partner_marker.add_child(head)
	var label := Label3D.new()
	label.text = "Partner"
	label.position.y = 2.25
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 64
	label.modulate = Color(0.95, 0.95, 0.9)
	label.outline_size = 8
	partner_marker.add_child(label)
	partner_marker.visible = false
	add_child(partner_marker)


func _refresh_placed_visuals() -> void:
	# Diff-based: only free removed/changed blocks, only create new ones.
	for key in placed_nodes.keys():
		if not placed.has(key) or placed_nodes[key].get_meta("kind", "") != placed[key]:
			if is_instance_valid(placed_nodes[key]):
				placed_nodes[key].queue_free()
			placed_nodes.erase(key)
	for key in placed:
		if placed_nodes.has(key) and is_instance_valid(placed_nodes[key]):
			continue
		var p := _key_to_vec(key)
		var color := Color(0.62, 0.5, 0.36) if placed[key] == "plank_block" else Color(0.57, 0.58, 0.6)
		placed_nodes[key] = _marker(p, Vector3.ONE, color)
		placed_nodes[key].set_meta("kind", placed[key])


# ---------------------------------------------------------------- UI
func _panel(title: String) -> Array:
	var layer := CanvasLayer.new()
	add_child(layer)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.2, 0.18, 0.94)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	panel.add_child(scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	scroll.custom_minimum_size = Vector2(440, 420)
	scroll.add_child(box)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	all_boxes.append(box)
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 34)
	label.add_theme_color_override("font_color", Color(0.93, 0.94, 0.88))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	center.visible = false
	return [center, box]


func _fit_panel(box: VBoxContainer) -> void:
	var scroll := box.get_parent() as ScrollContainer
	if not scroll:
		return
	# Manual height: autowrap labels inflate combined minimum size at
	# narrow widths, which made panels taller than their content.
	var total := 0.0
	for child in box.get_children():
		if _is_dying(child):
			continue
		if child is Button:
			total += 52.0
		elif child is HSlider:
			total += 36.0
		elif child is LineEdit:
			total += 48.0
		elif child is RichTextLabel:
			total += 220.0
		elif child is Label:
			total += 44.0
		else:
			total += 40.0
		total += 12.0
	scroll.custom_minimum_size = Vector2(440, clampf(total, 120.0, 580.0))


func _button(parent: Container, text: String, callable: Callable, speak_record: bool = true) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(380, 52)
	b.add_theme_font_size_override("font_size", 24)
	b.set_meta("speak_record", speak_record)
	b.pressed.connect(func() -> void: _activate_button(b, callable))
	b.focus_entered.connect(func() -> void:
		_record_intended(_panel_of(b), b)
		_speak_button(b))
	b.mouse_entered.connect(func() -> void: _speak_button(b))
	b.focus_exited.connect(func() -> void:
		if last_button_spoken == b:
			last_button_spoken = null)
	b.mouse_exited.connect(func() -> void:
		if last_button_spoken == b and not b.has_focus():
			last_button_spoken = null)
	parent.add_child(b)
	return b


func _speak_button(b: Button) -> void:
	if suppress_next_button_speech:
		suppress_next_button_speech = false
		last_button_spoken = b
		return
	if last_button_spoken == b:
		return
	last_button_spoken = b
	audio.play("ui_move")
	speak(b.text, true, bool(b.get_meta("speak_record", true)))


func _label(parent: Container, text: String, size: int = 20) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.9, 0.91, 0.85))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _slider(parent: Container, text: String, min_v: float, max_v: float, value: float, step: float, callable: Callable) -> HSlider:
	_label(parent, text)
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(380, 36)
	s.set_meta("focus_label", text)
	s.value_changed.connect(callable)
	s.focus_entered.connect(func() -> void:
		_record_intended(_panel_of(s), s)
		speak(text))
	parent.add_child(s)
	return s


# ---------------------------------------------------------------- focus guard
# Keyboard-only must never require mouse recovery. Panel rebuilds mark
# removed controls dying (disabled, unfocusable, excluded from entry
# lists) and restore focus synchronously to the replacement entry; a
# per-frame guard plus any-key recovery in _input restore the intended
# entry whenever focus is null/invalid/outside the open panel.
func _is_dying(c: Variant) -> bool:
	if c == null or not is_instance_valid(c):
		return true
	if c is Node and (c as Node).is_queued_for_deletion():
		return true
	return c is Object and bool((c as Object).get_meta("dying", false))


func _entry_text(c: Control) -> String:
	if c is Button:
		return (c as Button).text
	if c.has_meta("focus_label"):
		return str(c.get_meta("focus_label"))
	if c is LineEdit:
		return (c as LineEdit).placeholder_text
	return c.name


func _panel_of(entry: Control) -> Control:
	if entry == null:
		return null
	for panel in all_panels():
		if panel and (panel == entry or panel.is_ancestor_of(entry)):
			return panel
	return null


func _visible_panel() -> Control:
	for panel in all_panels():
		if panel and panel.visible:
			return panel
	return null


func _panel_entries(panel: Control) -> Array:
	var entries: Array = []
	if panel == null:
		return entries
	for child in panel.find_children("", "Control", true, false):
		var c := child as Control
		if _is_dying(c) or not c.is_visible_in_tree():
			continue
		if c.focus_mode == Control.FOCUS_NONE:
			continue
		if c is Button and (c as Button).disabled:
			continue
		if c is LineEdit and not (c as LineEdit).editable:
			continue
		if c is Button or c is HSlider or c is LineEdit:
			entries.append(c)
	return entries


func _record_intended(panel: Control, entry: Control) -> void:
	if panel == null or entry == null or _is_dying(entry):
		return
	focus_intended_panel = panel
	focus_intended_text = _entry_text(entry)
	focus_intended_index = _panel_entries(panel).find(entry)


func _default_entry(panel: Control) -> Control:
	if panel == chat_panel and chat_input and not _is_dying(chat_input):
		return chat_input
	var entries := _panel_entries(panel)
	for e in entries:
		if e is Button:
			return e
	return entries[0] if not entries.is_empty() else null


func _focus_entry(panel: Control, entry: Control, suppress_speech: bool = false) -> bool:
	if panel == null or entry == null or _is_dying(entry):
		return false
	if suppress_speech and entry is Button:
		suppress_next_button_speech = true
	elif entry is Button:
		# Guard recovery speaks the recovered entry exactly once.
		last_button_spoken = null
	entry.grab_focus()
	if suppress_next_button_speech and entry.has_focus():
		suppress_next_button_speech = false
		if entry is Button:
			last_button_spoken = entry
	_record_intended(panel, entry)
	return entry.has_focus()


func _focus_owner_valid(panel: Control) -> bool:
	if panel == null:
		return false
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or _is_dying(owner):
		return false
	if not panel.is_ancestor_of(owner) or not owner.is_visible_in_tree():
		return false
	if owner.focus_mode == Control.FOCUS_NONE:
		return false
	if owner is Button and (owner as Button).disabled:
		return false
	if owner is LineEdit and not (owner as LineEdit).editable:
		return false
	return owner is Button or owner is HSlider or owner is LineEdit


func _choose_entry(panel: Control, wanted_text: String, wanted_index: int) -> Control:
	var entries := _panel_entries(panel)
	if entries.is_empty():
		return null
	if wanted_text != "":
		var prefix := wanted_text.split(". Needs")[0]
		for e in entries:
			if _entry_text(e) == wanted_text or _entry_text(e).begins_with(prefix):
				return e
	if wanted_index >= 0:
		return entries[clampi(wanted_index, 0, entries.size() - 1)]
	return _default_entry(panel)


func _focus_guard() -> bool:
	# Returns true when focus had to be recovered.
	var panel := _visible_panel()
	if panel == null:
		if not in_game and not shot_mode and mp_test_mode == "" and menu_panel:
			# Menu level must never be keyboard-stranded with no panel.
			show_menu()
			return true
		return false
	if _focus_owner_valid(panel):
		_record_intended(panel, get_viewport().gui_get_focus_owner())
		return false
	var wanted_text := focus_intended_text if focus_intended_panel == panel else ""
	var wanted_index := focus_intended_index if focus_intended_panel == panel else -1
	var entry := _choose_entry(panel, wanted_text, wanted_index)
	if entry == null:
		return false
	focus_guard_recoveries += 1
	_focus_entry(panel, entry, false)
	if entry is LineEdit:
		speak(_entry_text(entry))
	return true


func _activate_button(b: Button, callable: Callable) -> void:
	# Rapid Enter protection: no re-entry, no activation of dying or
	# disabled buttons, a short lock after any activation that changes
	# the open panel or the focused entry (rebuild/transition), and a
	# short same-entry debounce. Deliberate presses after the lock work.
	if activation_in_progress or _is_dying(b) or b.disabled:
		return
	var now := Time.get_ticks_msec()
	if now < activation_lock_until_msec:
		return
	if now - last_activation_msec < ACTIVATION_LOCK_MSEC and last_activation_text == b.text:
		return
	activation_in_progress = true
	var panel_before := _visible_panel()
	var owner_before := get_viewport().gui_get_focus_owner()
	audio.play("ui_select")
	callable.call()
	last_activation_msec = now
	last_activation_text = b.text
	var panel_after := _visible_panel()
	var owner_after := get_viewport().gui_get_focus_owner()
	if panel_after != panel_before or owner_after != owner_before or (panel_after != null and not _focus_owner_valid(panel_after)):
		activation_lock_until_msec = now + ACTIVATION_LOCK_MSEC
	activation_in_progress = false
	if panel_after != null:
		_focus_guard()


func _tag_line_edit(le: LineEdit, label: String) -> void:
	le.set_meta("focus_label", label)
	le.focus_entered.connect(func() -> void:
		_record_intended(_panel_of(le), le)
		speak(label))



func _build_ui() -> void:
	var hud_layer := CanvasLayer.new()
	add_child(hud_layer)
	hud_label = Label.new()
	hud_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud_label.position = Vector2(18, 12)
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.9))
	hud_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	hud_layer.add_child(hud_label)
	announce_label = Label.new()
	announce_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	announce_label.position = Vector2(18, -64)
	announce_label.size = Vector2(1100, 52)
	announce_label.add_theme_font_size_override("font_size", 24)
	announce_label.add_theme_color_override("font_color", Color(0.97, 0.96, 0.9))
	announce_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	announce_label.add_theme_constant_override("shadow_offset_x", 2)
	announce_label.add_theme_constant_override("shadow_offset_y", 2)
	announce_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_layer.add_child(announce_label)

	var m := _panel("LakeSong")
	menu_panel = m[0]
	_label(m[1], "A shared clearing for blind and visual players.")
	menu_buttons.append(_button(m[1], "New Game.", func() -> void: start_host()))
	menu_buttons.append(_button(m[1], "Join Game.", func() -> void: show_panel(join_panel)))
	menu_buttons.append(_button(m[1], "Options.", func() -> void: _open_options(menu_panel)))
	help_menu_button = _button(m[1], "Help (%s)." % _key_name(_bound_key("help")), func() -> void: _open_help(menu_panel))
	menu_buttons.append(help_menu_button)
	menu_buttons.append(_button(m[1], "Exit game.", func() -> void: _quit_clean(0)))
	_label(m[1], "Arrow keys move between buttons. Enter selects.", 17)

	var j := _panel("Join Game")
	join_panel = j[0]
	_label(j[1], "Host address.")
	ip_input = LineEdit.new()
	ip_input.text = "127.0.0.1"
	ip_input.custom_minimum_size = Vector2(380, 48)
	ip_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(ip_input, "Host address.")
	ip_input.text_submitted.connect(func(_t: String) -> void: _submit_join_address())
	j[1].add_child(ip_input)
	_label(j[1], "Port.")
	port_input = LineEdit.new()
	port_input.text = str(DEFAULT_PORT)
	port_input.custom_minimum_size = Vector2(380, 48)
	port_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(port_input, "Port.")
	port_input.text_submitted.connect(func(_t: String) -> void: _submit_join_address())
	j[1].add_child(port_input)
	join_status_label = _label(j[1], "Enter the host LAN PIN, then choose Join with PIN. Cancel Join or Escape returns to the main menu.", 17)
	_label(j[1], "LAN PIN.")
	pin_input = LineEdit.new()
	pin_input.placeholder_text = "6-digit PIN"
	pin_input.max_length = 6
	pin_input.custom_minimum_size = Vector2(380, 48)
	pin_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(pin_input, "LAN PIN.")
	pin_input.text_submitted.connect(func(_t: String) -> void: _submit_join_pin())
	j[1].add_child(pin_input)
	join_pin_button = _button(j[1], "Join with PIN.", func() -> void:
		start_pin_search(pin_input.text.strip_edges()))
	_label(j[1], "Manual fallback if discovery is blocked: host address and port, with the same PIN.", 17)
	join_button = _button(j[1], "Join by Address.", func() -> void:
		start_join(ip_input.text.strip_edges(), int(port_input.text), pin_input.text.strip_edges()))
	join_cancel_button = _button(j[1], "Cancel Join (Escape).", func() -> void: cancel_join())

	var o := _panel("Options")
	options_panel = o[0]
	_slider(o[1], "Speech rate.", 0.5, 2.0, speech_rate, 0.1, func(v: float) -> void:
		speech_rate = v
		_apply_settings())
	_slider(o[1], "Speech volume.", 0, 100, speech_volume, 5, func(v: float) -> void:
		speech_volume = v
		_apply_settings())
	_slider(o[1], "Sound volume.", 0.0, 1.0, sound_volume, 0.05, func(v: float) -> void:
		sound_volume = v
		_apply_settings())
	_button(o[1], "Announcement amount.", func() -> void:
		announce_amount = (announce_amount + 1) % 3
		_apply_settings()
		speak("Announcement amount: %s." % ["minimal", "normal", "verbose"][announce_amount]))
	_slider(o[1], "Brightness.", 0.7, 1.3, brightness, 0.05, func(v: float) -> void:
		brightness = v
		_apply_settings())
	_slider(o[1], "Saturation.", 0.5, 1.3, saturation, 0.05, func(v: float) -> void:
		saturation = v
		_apply_settings())
	_slider(o[1], "Field of view.", 55, 90, fov, 1, func(v: float) -> void:
		fov = v
		_apply_settings())
	_button(o[1], "Camera motion.", func() -> void:
		camera_motion = not camera_motion
		_apply_settings()
		speak("Camera motion %s." % ("on" if camera_motion else "off")))
	_button(o[1], "Speech voice.", func() -> void: _cycle_voice())
	speech_toggle_button = _button(o[1], speech_toggle_label(), func() -> void:
		set_speech_enabled(not speech_enabled))
	_button(o[1], "Test speech.", func() -> void:
		speak("LakeSong speech test. The clearing is ready."))
	stop_speech_button = _button(o[1], "Stop current speech (%s)." % _key_name(_bound_key("stop_speech")), func() -> void: stop_current_speech())
	_button(o[1], "Keybind settings.", func() -> void: _open_keybinds())
	_button(o[1], "Reset saved game.", func() -> void:
		if FileAccess.file_exists(SAVE_PATH):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		speak("Saved game reset."))
	options_back_button = _button(o[1], "Back to main menu (Escape).", func() -> void: _close_options())

	keybind_panel = KeybindSettingsPanelScene.instantiate()
	add_child(keybind_panel)
	keybind_box = keybind_panel.box
	all_boxes.append(keybind_box)
	keybind_panel.setup(keybind_settings, {
		"make_button": func(parent: Container, text: String, callable: Callable) -> Button: return _button(parent, text, callable),
		"make_label": func(parent: Container, text: String, size: int = 20) -> Label: return _label(parent, text, size),
		"clear_box": func(box: VBoxContainer) -> void: _clear_box(box),
		"restore_focus": func(box: VBoxContainer, panel: Control, wanted: String, wanted_index: int) -> void: _restore_focus(box, panel, wanted, wanted_index),
		"focused_text": func(box: VBoxContainer) -> String: return _focused_text(box),
		"focused_index": func(panel: Control) -> int: return _focused_entry_index(panel),
		"tag_line_edit": func(le: LineEdit, label: String) -> void: _tag_line_edit(le, label),
		"speak": func(text: String) -> void: speak(text),
		"play_error": func() -> void: audio.play("error"),
	})
	keybind_panel.close_requested.connect(_close_keybinds)
	keybind_panel.bindings_changed.connect(_refresh_keybind_labels)

	var p := _panel("Paused")
	pause_panel = p[0]
	_button(p[1], "Resume (Escape).", func() -> void: hide_panels())
	_button(p[1], "Options.", func() -> void: _open_options(pause_panel))
	_button(p[1], "Save game.", func() -> void: save_game_only())
	_button(p[1], "Save and exit to menu.", func() -> void: exit_to_menu())

	var f := _panel("Campfire")
	fire_panel = f[0]
	fire_box = f[1]

	var iv := _panel("Shared Inventory")
	inv_panel = iv[0]
	inv_box = iv[1]

	var c := _panel("Chat")
	chat_panel = c[0]
	chat_log = RichTextLabel.new()
	chat_log.custom_minimum_size = Vector2(420, 220)
	chat_log.add_theme_font_size_override("normal_font_size", 20)
	chat_log.scroll_following = true
	c[1].add_child(chat_log)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Type a message, then Enter."
	chat_input.custom_minimum_size = Vector2(420, 48)
	chat_input.add_theme_font_size_override("font_size", 22)
	_tag_line_edit(chat_input, "Chat message.")
	chat_input.text_submitted.connect(_on_chat_submitted)
	c[1].add_child(chat_input)
	_button(c[1], "Close chat (Escape).", func() -> void: hide_panels())

	var h := _panel("Help")
	help_panel = h[0]
	help_box = h[1]
	_build_help()

	var g := _panel("GPS")
	gps_panel = g[0]
	gps_box = g[1]
	_build_gps()

	var lg := _panel("Announcement Log")
	log_panel = lg[0]
	log_box = lg[1]


func _fit_all_panels() -> void:
	for box in all_boxes:
		_fit_panel(box)


func all_panels() -> Array:
	return [menu_panel, join_panel, options_panel, keybind_panel, pause_panel, fire_panel, inv_panel, chat_panel, help_panel, gps_panel, log_panel]


func hide_panels() -> void:
	for p in all_panels():
		if p:
			p.visible = false
	if in_game:
		get_viewport().gui_release_focus()


func show_panel(panel: Control) -> void:
	var suppress := suppress_next_button_speech
	suppress_next_button_speech = false
	hide_panels()
	last_button_spoken = null
	panel.visible = true
	# First live button (chat: the message field). Dying buttons from a
	# just-rebuilt panel are excluded, so focus can never land on a
	# control that is about to be freed.
	_focus_entry(panel, _default_entry(panel), suppress)
	_focus_guard()


func _open_options(from_panel: Control) -> void:
	options_return = from_panel
	options_return_text = ""
	options_return_index = -1
	if from_panel != null:
		var owner := get_viewport().gui_get_focus_owner()
		if owner != null and _focus_owner_valid(from_panel):
			options_return_text = _entry_text(owner)
			options_return_index = _panel_entries(from_panel).find(owner)
	if options_back_button:
		options_back_button.text = "Back to pause menu (Escape)." if from_panel == pause_panel else "Back to main menu (Escape)."
	show_panel(options_panel)


func _close_options() -> void:
	var back := options_return if options_return else menu_panel
	var wanted_text := options_return_text
	var wanted_index := options_return_index
	options_return = null
	options_return_text = ""
	options_return_index = -1
	if back == menu_panel and not in_game:
		show_panel(menu_panel)
	else:
		show_panel(back)
	var entry := _choose_entry(back, wanted_text, wanted_index)
	if entry != null:
		_focus_entry(back, entry, true)


func _open_help(from_panel: Control) -> void:
	# H has exactly one job: help. Opening help remembers the panel
	# and entry to return to; closing help returns there.
	if help_panel.visible:
		return
	help_return = from_panel
	help_return_text = ""
	help_return_index = -1
	if from_panel != null:
		var owner := get_viewport().gui_get_focus_owner()
		if owner != null and _focus_owner_valid(from_panel):
			help_return_text = _entry_text(owner)
			help_return_index = _panel_entries(from_panel).find(owner)
	show_panel(help_panel)


func close_help() -> void:
	if help_return and is_instance_valid(help_return):
		var back := help_return
		var wanted_text := help_return_text
		var wanted_index := help_return_index
		help_return = null
		help_return_text = ""
		help_return_index = -1
		show_panel(back)
		var entry := _choose_entry(back, wanted_text, wanted_index)
		if entry != null:
			_focus_entry(back, entry, true)
	else:
		help_return = null
		help_return_text = ""
		help_return_index = -1
		hide_panels()


func _toggle_help(from_panel: Control) -> void:
	if help_panel.visible:
		close_help()
	else:
		_open_help(from_panel)


func _submit_join_pin() -> void:
	var now := Time.get_ticks_msec()
	if now < activation_lock_until_msec:
		return
	last_activation_msec = now
	last_activation_text = "Join with PIN."
	activation_lock_until_msec = now + ACTIVATION_LOCK_MSEC
	start_pin_search(pin_input.text.strip_edges())


func _submit_join_address() -> void:
	var now := Time.get_ticks_msec()
	if now < activation_lock_until_msec:
		return
	last_activation_msec = now
	last_activation_text = "Join by Address."
	activation_lock_until_msec = now + ACTIVATION_LOCK_MSEC
	start_join(ip_input.text.strip_edges(), int(port_input.text), pin_input.text.strip_edges())


func show_menu() -> void:
	in_game = false
	help_return = null
	help_return_text = ""
	help_return_index = -1
	_sync_cooking_sound()
	suppress_next_button_speech = true
	show_panel(menu_panel)
	# Initial/return menu focus is guaranteed, never left null.
	if menu_buttons.size() > 0 and not menu_buttons[0].has_focus():
		_focus_entry(menu_panel, menu_buttons[0], true)
	speak("LakeSong main menu. New Game. Press %s for help." % _key_name(_bound_key("help")))


func return_to_menu(message: String, focus_index: int = 1) -> void:
	# Return from join cancel/failure/timeout: main menu visible, focus on
	# the requested button (Join Game by default), only the outcome spoken.
	in_game = false
	_sync_cooking_sound()
	hide_panels()
	last_button_spoken = null
	menu_panel.visible = true
	if menu_buttons.size() > focus_index:
		_focus_entry(menu_panel, menu_buttons[focus_index], true)
	_focus_guard()
	speak(message)


func any_panel_open() -> bool:
	for p in all_panels():
		if p and p.visible:
			return true
	return false


func _cycle_voice() -> void:
	var voices: Array = []
	if DisplayServer.get_name() != "headless":
		for v in DisplayServer.tts_get_voices():
			if str(v.get("language", "")).begins_with("en"):
				voices.append(v)
	if voices.is_empty():
		speak("No text-to-speech voices available on this system.")
		return
	var idx := -1
	for i in voices.size():
		if str(voices[i].get("id", "")) == speech_voice_id:
			idx = i
	var next: Dictionary = voices[(idx + 1) % voices.size()]
	speech_voice_id = str(next.get("id", ""))
	_apply_settings()
	speak("Speech voice: %s." % str(next.get("name", "system voice")))


func _build_help() -> void:
	var wanted := _focused_text(help_box)
	var wanted_index := _focused_entry_index(help_panel)
	_clear_box(help_box)
	var k := func(action: String) -> String: return _key_name(_bound_key(action))
	var entries := [
		"Movement: %s, %s, %s, %s keys." % [k.call("move_forward"), k.call("strafe_left"), k.call("move_back"), k.call("strafe_right")],
		"Turn: %s and %s keys, or Left and Right arrow keys. Look: %s and %s keys." % [k.call("turn_left"), k.call("turn_right"), k.call("look_up"), k.call("look_down")],
		"Jump: %s key." % k.call("jump"),
		"Interact and gather: %s key." % k.call("interact"),
		"Sonar scan: %s key or Tab key. The partner is always named first." % k.call("sonar"),
		"GPS: %s key. Choose camp, lake shore, forest edge, stone outcrop, or partner." % k.call("gps"),
		"Spoken map: %s key." % k.call("spoken_map"),
		"Announcement log: %s key. Entries are selectable one at a time." % k.call("announcement_log"),
		"Repeat last announcement: %s key. Stop current speech: %s key (temporary, next announcement still speaks). Speech on or off permanently: Options, Speech: On or Speech: Off." % [k.call("repeat_announcement"), k.call("stop_speech")],
		"Inventory and crafting: %s key. Crafting is done in the inventory screen." % k.call("inventory"),
		"Status readout: %s key. Camp direction: %s key. Partner direction: %s key." % [k.call("status"), k.call("camp_direction"), k.call("partner_direction")],
		"Partner beacon on or off: %s key." % k.call("partner_beacon"),
		"Place block: %s key. Remove placed block: %s key. Change selected block: %s key." % [k.call("place_block"), k.call("remove_block"), k.call("change_block")],
		"Chat: %s key opens chat in game. Enter key activates the selected menu item and submits text fields. Escape key only closes the open menu one level; in game with no menu open, Escape opens the pause menu with Save game and Save and exit to menu; at the main menu, Escape does nothing." % k.call("chat"),
		"Help: %s key only opens help, or closes help when help is open. In text fields, that key types its letter and does nothing else." % k.call("help"),
		"Keybind settings: Options, Keybind settings. Select an action, then press the new key; Escape cancels capture. Escape, Enter, Space, and Tab are reserved menu keys and cannot be assigned to another action. If a key is already used, the two actions swap keys so no action is unbound. Save keybind settings saves named profiles on this device; profiles can be loaded, overwritten, and deleted in Keybind settings. Reset keybinds to defaults does not delete saved profiles.",
		"Menus: Up and Down arrow keys and Tab move selection one step at a time. Left and Right arrow keys adjust a focused slider; in game they turn. Enter or Space activates the selected item. Only the selected item is spoken. If menu focus is ever lost, the next key first restores selection, then does only that key's stated job; Enter or Space used for recovery does not also activate. No mouse is needed.",
		"Join Game: Cancel Join (Escape) button or Escape key closes the join menu, cancelling joining or connecting, and returns to the main menu.",
		"LAN play: one instance per computer on the same network. Host chooses New Game and hears the LAN address, port, and 6-digit LAN PIN. Partner chooses Join Game, enters the PIN, and chooses Join with PIN. Status key %s repeats the host address and PIN." % k.call("status"),
		"Firewall: allow LakeSong on private networks. Discovery uses UDP port 47771 and the game uses TCP port 47770. If discovery is blocked, Join by Address uses the host LAN address, port, and PIN.",
		"Cooking sound: while soup cooks, boiling water at the campfire bubbles slowly at first and gradually faster as the soup nears done, then stops when cooking completes or is cancelled. Sound volume controls it; Speech Off and Stop current speech do not silence it.",
		"Water: fill the jug or the pot at the lake shore with %s. A full jug can add water to a pot already on the campfire. The pot can be emptied or removed from the campfire menu." % k.call("interact"),
		"Rocks and trees are solid. The player steps up onto low rocks and placed blocks, slides along trunks, bushes, and the campfire, and is moved clear automatically if a save or a placed block ever overlaps the player. No key is needed for recovery.",
		"Crash log: recent action names only, with no chat text, PIN, or addresses, are kept in the LakeSong user folder as lakesong_crash_log.txt. If the game closes unexpectedly, that file holds the last actions before the close.",
	]
	for entry in entries:
		_button(help_box, entry, func(e: String = entry) -> void: speak(e))
	_button(help_box, "Close help (%s or Escape)." % k.call("help"), func() -> void: close_help())
	_restore_focus(help_box, help_panel, wanted, wanted_index)


func _build_gps() -> void:
	_button(gps_box, "GPS: Camp.", func() -> void: speak(describe_target("Camp", CAMP)))
	_button(gps_box, "GPS: Lake Shore.", func() -> void: speak(describe_target("Lake Shore", Vector3(7, 0, 7))))
	_button(gps_box, "GPS: Forest Edge.", func() -> void: speak(describe_target("Forest Edge", Vector3(-11, 0, -8))))
	_button(gps_box, "GPS: Stone Outcrop.", func() -> void: speak(describe_target("Stone Outcrop", Vector3(11, 0, -11))))
	_button(gps_box, "GPS: Partner.", func() -> void:
		speak(describe_target("Partner", partner_pos) if partner_known else "Partner not connected."))
	_button(gps_box, "Close GPS (Escape).", func() -> void: hide_panels())


func spoken_map() -> String:
	var partner_part := describe_target("Partner", partner_pos) if partner_known else "Partner not connected."
	return "Map. %s %s %s %s %s" % [
		describe_target("Camp", CAMP),
		describe_target("Lake Shore", Vector3(7, 0, 7)),
		describe_target("Forest Edge", Vector3(-11, 0, -8)),
		describe_target("Stone Outcrop", Vector3(11, 0, -11)),
		partner_part]


func _refresh_log_panel() -> void:
	var wanted := _focused_text(log_box)
	var wanted_index := _focused_entry_index(log_panel)
	_clear_box(log_box)
	if announcement_log.is_empty():
		_label(log_box, "The announcement log is empty.")
	for i in range(announcement_log.size() - 1, -1, -1):
		var entry := announcement_log[i]
		_button(log_box, entry, func(e: String = entry) -> void: speak(e, true, false), false)
	_button(log_box, "Clear log.", func() -> void:
		announcement_log.clear()
		_refresh_log_panel()
		speak("Announcement log cleared."))
	_button(log_box, "Close announcement log (Escape).", func() -> void: hide_panels())
	_restore_focus(log_box, log_panel, wanted, wanted_index)


# ---------------------------------------------------------------- game flow
func generate_pin() -> String:
	var env_pin := OS.get_environment("LAKESONG_MP_PIN")
	if env_pin.length() == 6 and env_pin.is_valid_int():
		return env_pin
	return "%06d" % randi_range(0, 999999)


func spoken_pin(pin: String) -> String:
	var digits: Array[String] = []
	for ch in pin:
		digits.append(ch)
	return " ".join(digits)


func host_lan_address() -> String:
	for addr in IP.get_local_addresses():
		var a := str(addr)
		if a.count(".") != 3:
			continue
		if a.begins_with("192.168.") or a.begins_with("10."):
			return a
		if a.begins_with("172."):
			var second := int(a.split(".")[1])
			if second >= 16 and second <= 31:
				return a
	return ""


func discovery_packet(pin: String, port: int) -> PackedByteArray:
	return ("LAKESONG1|%s|%d" % [pin, port]).to_utf8_buffer()


func decode_discovery_packet(data: PackedByteArray) -> Dictionary:
	var parts := data.get_string_from_utf8().split("|")
	if parts.size() != 3 or parts[0] != "LAKESONG1":
		return {}
	if parts[1].length() != 6 or not parts[1].is_valid_int():
		return {}
	var port := int(parts[2])
	if port <= 0 or port > 65535:
		return {}
	return {"pin": parts[1], "port": port}


func validate_pin(presented: String) -> bool:
	return host_pin != "" and presented == host_pin


func start_discovery_broadcast() -> void:
	stop_discovery()
	discovery_peer = PacketPeerUDP.new()
	discovery_peer.set_broadcast_enabled(true)
	discovery_peer.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	discovery_broadcasting = true
	discovery_timer = 0.0
	var err := discovery_peer.put_packet(discovery_packet(host_pin, DEFAULT_PORT))
	print("DISCOVERY broadcast first put_packet err=", err, " port=", DISCOVERY_PORT)


func stop_discovery() -> void:
	discovery_broadcasting = false
	searching = false
	if discovery_peer:
		discovery_peer.close()
		discovery_peer = null


func _tick_discovery(dt: float) -> void:
	if discovery_broadcasting and discovery_peer:
		discovery_timer += dt
		if discovery_timer >= 1.0:
			discovery_timer = 0.0
			discovery_peer.put_packet(discovery_packet(host_pin, DEFAULT_PORT))
	# Pending PIN auth deadlines on the host.
	for id in pending_auth.keys():
		pending_auth[id] = float(pending_auth[id]) - dt
		if float(pending_auth[id]) <= 0.0:
			pending_auth.erase(id)
			multiplayer.disconnect_peer(int(id))
	if searching and discovery_peer:
		while discovery_peer.get_available_packet_count() > 0:
			var data := discovery_peer.get_packet()
			var host_ip := discovery_peer.get_packet_ip()
			var found := decode_discovery_packet(data)
			if found.is_empty():
				continue
			if str(found["pin"]) == join_pin:
				var port := int(found["port"])
				stop_discovery()
				speak("Host found on the local network. Connecting.")
				start_join(host_ip, port, join_pin)
				return
			saw_wrong_pin_host = true


func start_host(offline_only: bool = false) -> void:
	is_host = true
	my_id = 1
	host_pin = generate_pin()
	_load_save()
	if not offline_only:
		# WebSocket (TCP) transport bound to all interfaces so a partner
		# on the same LAN can join from a second computer. One instance
		# per computer; no second local instance is needed.
		var peer := WebSocketMultiplayerPeer.new()
		var err := peer.create_server(DEFAULT_PORT, HOST_BIND_ADDRESS)
		print("HOST create_server err=", err, " bind=", HOST_BIND_ADDRESS)
		if err == OK:
			multiplayer.multiplayer_peer = peer
			if not multiplayer.peer_connected.is_connected(_on_peer_connected):
				multiplayer.peer_connected.connect(_on_peer_connected)
				multiplayer.peer_disconnected.connect(_on_peer_disconnected)
			start_discovery_broadcast()
			var lan := host_lan_address()
			var where := ("LAN address %s port %d." % [lan, DEFAULT_PORT]) if lan != "" else ("Port %d. LAN address not found; check network connection." % DEFAULT_PORT)
			announce("Hosting on the local network. %s LAN PIN %s. Partner chooses Join Game and enters the PIN. Press T for status to hear the PIN again." % [where, spoken_pin(host_pin)], 0)
		else:
			announce("Could not open port %d. Playing offline." % DEFAULT_PORT, 0)
	_enter_game()


func _set_join_controls_enabled(enabled: bool) -> void:
	if join_button:
		join_button.disabled = not enabled
	if join_pin_button:
		join_pin_button.disabled = not enabled
	if pin_input:
		pin_input.editable = enabled
	if ip_input:
		ip_input.editable = enabled
	if port_input:
		port_input.editable = enabled
	# Cancel Join is never disabled: it is the way out in every state.


func _abort_join_peer() -> void:
	connecting = false
	searching = false
	join_time_left = 0.0
	if discovery_peer and not discovery_broadcasting:
		discovery_peer.close()
		discovery_peer = null
	if join_peer:
		join_peer.close()
		join_peer = null
	if multiplayer.multiplayer_peer and not is_host:
		multiplayer.multiplayer_peer = null
	_set_join_controls_enabled(true)


func cancel_join() -> void:
	_abort_join_peer()
	if join_status_label:
		join_status_label.text = "Enter the host LAN PIN, then choose Join with PIN. Cancel Join or Escape returns to the main menu."
	return_to_menu("Join cancelled.")


func start_pin_search(pin: String) -> void:
	is_host = false
	if pin.length() != 6 or not pin.is_valid_int():
		speak("Enter the 6-digit LAN PIN from the host. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	_abort_join_peer()
	join_pin = pin
	saw_wrong_pin_host = false
	discovery_peer = PacketPeerUDP.new()
	var err := discovery_peer.bind(DISCOVERY_PORT)
	print("DISCOVERY bind err=", err, " port=", DISCOVERY_PORT)
	if err != OK:
		discovery_peer = null
		speak("Could not search the local network. Check firewall permission, or use Join by Address with the host LAN address, port, and PIN. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	searching = true
	connecting = true
	join_time_left = JOIN_TIMEOUT_SECONDS
	hide_panels()
	join_panel.visible = true
	_set_join_controls_enabled(false)
	if join_status_label:
		join_status_label.text = "Searching the local network for the host. Choose Cancel Join or press Escape to cancel."
	if join_cancel_button:
		_focus_entry(join_panel, join_cancel_button, true)
	speak("Searching the local network for the host. Cancel Join or Escape cancels.")


func start_join(ip: String, port: int, pin: String = "") -> void:
	is_host = false
	join_pin = pin if pin != "" else join_pin
	if ip == "" or port <= 0 or port > 65535:
		speak("Enter a host address and a port from 1 to 65535. Cancel Join or Escape returns to the main menu.")
		audio.play("error")
		return
	_abort_join_peer()
	var peer := WebSocketMultiplayerPeer.new()
	var err := peer.create_client("ws://%s:%d" % [ip, port])
	print("CLIENT create_client err=", err, " status=", peer.get_connection_status())
	if err != OK:
		speak("Could not start connection to %s port %d. Cancel Join or Escape returns to the main menu." % [ip, port])
		audio.play("error")
		return
	join_peer = peer
	connecting = true
	join_time_left = JOIN_TIMEOUT_SECONDS
	multiplayer.multiplayer_peer = peer
	if not multiplayer.connected_to_server.is_connected(_on_connected):
		multiplayer.connected_to_server.connect(_on_connected)
		multiplayer.connection_failed.connect(_on_connection_failed)
		multiplayer.server_disconnected.connect(_on_server_disconnected)
	# Stay on the join screen while connecting, with Cancel Join focused,
	# so keyboard, mouse, and Escape all have a visible way out.
	hide_panels()
	join_panel.visible = true
	_set_join_controls_enabled(false)
	if join_status_label:
		join_status_label.text = "Connecting to %s port %d. Choose Cancel Join or press Escape to cancel." % [ip, port]
	if join_cancel_button:
		_focus_entry(join_panel, join_cancel_button, true)
	speak("Connecting to %s port %d. Cancel Join or Escape cancels." % [ip, port])


func _tick_join_timeout(dt: float) -> void:
	if not connecting:
		return
	join_time_left -= dt
	if join_time_left <= 0.0:
		var was_searching := searching
		var wrong_pin := saw_wrong_pin_host
		_abort_join_peer()
		audio.play("error")
		if was_searching and wrong_pin:
			return_to_menu("A LakeSong host was found, but the PIN did not match. Check the PIN on the host and try again.")
		elif was_searching:
			return_to_menu("No LakeSong host found on the local network. Check the host is running, both computers share the same network, and firewall permission allows LakeSong. Manual Join by Address remains available.")
		else:
			return_to_menu("Connection timed out. Check address, port, firewall permission, or VPN.")


func _on_connected() -> void:
	if not connecting and mp_test_mode != "client":
		return
	my_id = multiplayer.get_unique_id()
	# Host-side PIN validation: discovery matching alone is not auth.
	var pin := join_pin
	if pin == "":
		pin = OS.get_environment("LAKESONG_MP_PIN")
	speak("Connected. Checking PIN. Cancel Join or Escape cancels.")
	present_pin.rpc_id(1, pin)


@rpc("any_peer", "reliable")
func present_pin(pin: String) -> void:
	if not is_host:
		return
	var sender := multiplayer.get_remote_sender_id()
	print("HOST present_pin from=", sender, " ok=", validate_pin(pin))
	if validate_pin(pin):
		pending_auth.erase(sender)
		stop_discovery()
		announce("Partner connected.", 0)
		audio.play("success")
		auth_result.rpc_id(sender, true)
		broadcast_state()
	else:
		pending_auth.erase(sender)
		auth_result.rpc_id(sender, false)
		multiplayer.disconnect_peer(sender)


@rpc("authority", "reliable")
func auth_result(ok: bool) -> void:
	if ok:
		connecting = false
		join_time_left = 0.0
		_set_join_controls_enabled(true)
		_enter_game()
		request_state.rpc_id(1)
		announce("Connected to host.", 0)
		_mp_client_actions()
	else:
		_abort_join_peer()
		audio.play("error")
		return_to_menu("PIN did not match the host. Check the PIN and try again.")


func _mp_client_actions() -> void:
	if mp_test_mode == "client":
		await get_tree().create_timer(0.6).timeout
		send_chat("MPTEST hello from client")
		for it in interactables:
			if it["kind"] == "dry_grass":
				request_action("gather", {"id": it["id"]})
				break


func _on_connection_failed() -> void:
	if not connecting:
		return  # stale callback after a cancel; menu already restored
	_abort_join_peer()
	audio.play("error")
	return_to_menu("Connection failed. Check address, port, port forwarding, or VPN.")


func _on_server_disconnected() -> void:
	var was_connecting := connecting
	_abort_join_peer()
	partner_known = false
	partner_marker.visible = false
	if was_connecting:
		audio.play("error")
		return_to_menu("Connection failed. The host disconnected before joining finished.")
	else:
		return_to_menu("Disconnected from host.")


func _on_peer_connected(id: int) -> void:
	# Wait for PIN presentation; _tick_discovery enforces the deadline.
	pending_auth[id] = 5.0


func _on_peer_disconnected(id: int) -> void:
	pending_auth.erase(id)
	announce("Partner disconnected. The clearing continues.", 0)
	partner_known = false
	partner_marker.visible = false


func _enter_game() -> void:
	in_game = true
	hide_panels()
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if is_host and has_saved_player_pos:
		player_pos = saved_player_pos
	else:
		player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
	yaw = 0.6
	vel_y = 0.0
	_depenetrate()
	_sync_cooking_sound()
	announce("LakeSong. Clearing, camp nearby, lake to the southeast, forest to the west. Press %s for help. %s or Tab scans surroundings." % [_key_name(_bound_key("help")), _key_name(_bound_key("sonar"))], 0)


func save_game_only() -> void:
	if is_host:
		_save_game()
		speak("Game saved.")
	else:
		speak("Only the host can save the game.")


func exit_to_menu() -> void:
	audio.stop_boiling()
	if is_host:
		_save_game()
		speak("Game saved.")
	_abort_join_peer()
	stop_discovery()
	pending_auth.clear()
	multiplayer.multiplayer_peer = null
	partner_known = false
	partner_marker.visible = false
	show_menu()


# ---------------------------------------------------------------- shared actions
func request_action(action: String, args: Dictionary = {}) -> void:
	if is_host:
		apply_action(action, args, my_id)
	else:
		action_rpc.rpc_id(1, action, args)


@rpc("any_peer", "reliable")
func action_rpc(action: String, args: Dictionary) -> void:
	if is_host:
		apply_action(action, args, multiplayer.get_remote_sender_id())


@rpc("any_peer", "reliable")
func request_state() -> void:
	if is_host:
		broadcast_state()


func _block_cell_occupied(key: String) -> String:
	# A placed block may not be created inside a rock, trunk, bush,
	# campfire, or steep terrain cell. Returns the occupier label.
	var parts := key.split(",")
	if parts.size() != 3:
		return "invalid space"
	var cell := Vector3(int(parts[0]), int(parts[1]), int(parts[2]))
	if not cell.is_finite() or absf(cell.x) > HALF or absf(cell.z) > HALF or cell.y < -2.0 or cell.y > 12.0:
		return "invalid space"
	for solid in _solids_near(cell):
		if str(solid["label"]) == "placed block":
			continue
		if cell.y + 0.5 <= float(solid["bottom"]) + 0.02 or cell.y - 0.5 >= float(solid["top"]) - 0.02:
			continue
		if _point_in_obb(Vector2(cell.x, cell.z), solid["center"], solid["half"], float(solid["rot"]), 0.25):
			return str(solid["label"])
	return ""


func apply_action(action: String, args: Dictionary, actor: int) -> void:
	_crash_log("action %s actor=%d" % [action, actor], action == "gather")
	var msg := ""
	var ok := true
	match action:
		"gather":
			msg = _do_gather(str(args.get("id", "")))
		"build_fire":
			msg = fire.build(inv)
		"light_fire":
			msg = fire.light(inv, str(args.get("method", "firestarter")))
		"place_pot":
			msg = fire.place_pot(inv)
		"add_puffball":
			msg = fire.add_puffball(inv)
		"add_water":
			msg = fire.add_water(inv)
		"remove_pot":
			msg = fire.remove_pot(inv)
		"empty_pot":
			msg = fire.empty_pot(inv)
		"start_cooking":
			msg = fire.start_cooking()
		"eat_soup":
			msg = fire.eat()
			if msg.begins_with("Ate"):
				if actor == my_id:
					hunger = minf(100.0, hunger + 45.0)
				else:
					hunger_rpc.rpc_id(actor, 45.0)
		"eat_berries":
			if inv.take("berries"):
				msg = "Ate berries."
				if actor == my_id:
					hunger = minf(100.0, hunger + 12.0)
				else:
					hunger_rpc.rpc_id(actor, 12.0)
			else:
				msg = "No berries in the shared inventory."
		"craft_firestarter":
			if inv.has("stone") and inv.has("dry_grass"):
				inv.take("stone")
				inv.take("dry_grass")
				inv.add("firestarter")
				msg = "Crafted one firestarter."
			else:
				msg = "Cannot craft firestarter. Missing: stone 1, have %d; dry grass 1, have %d." % [inv.count("stone"), inv.count("dry_grass")]
		"craft_torch":
			if inv.has("firewood") and inv.has("dry_grass"):
				inv.take("firewood")
				inv.take("dry_grass")
				inv.add("torch")
				msg = "Crafted one torch."
			else:
				msg = "Cannot craft torch. Missing: firewood 1, have %d; dry grass 1, have %d." % [inv.count("firewood"), inv.count("dry_grass")]
		"craft_jug":
			if inv.has("stone", 2):
				inv.take("stone", 2)
				inv.add("jug")
				msg = "Crafted one empty jug."
			else:
				msg = "Cannot craft jug. Missing: stone 2, have %d." % inv.count("stone")
		"craft_planks":
			if inv.take("firewood"):
				inv.add("plank_block", 2)
				msg = "Crafted two wooden blocks from firewood."
			else:
				msg = "Crafting wooden blocks needs firewood."
		"craft_stone_block":
			if inv.take("stone"):
				inv.add("stone_block")
				msg = "Crafted one stone block."
			else:
				msg = "Crafting a stone block needs stone."
		"place_block":
			var key := str(args.get("key", ""))
			var kind := str(args.get("kind", "plank_block"))
			if placed.has(key):
				msg = "That space already has a block."
			elif _block_cell_occupied(key) != "":
				msg = "That space is occupied by the %s." % _block_cell_occupied(key)
			elif inv.take(kind):
				placed[key] = kind
				msg = "Placed %s." % Core.ITEM_NAMES.get(kind, kind)
			else:
				msg = "No %s in the shared inventory." % Core.ITEM_NAMES.get(kind, kind)
		"remove_block":
			var key2 := str(args.get("key", ""))
			if placed.has(key2):
				inv.add(placed[key2])
				placed.erase(key2)
				msg = "Block removed and returned to shared inventory."
			else:
				msg = "No placed block there."
		_:
			msg = "Unknown action."
	ok = not (msg.begins_with("No ") or msg.begins_with("Cannot") or msg.contains("needs") or msg.contains("already") or msg.contains("only"))
	if actor == my_id:
		announce(msg, 0)
		audio.play("success" if ok else "error")
	else:
		feedback_rpc.rpc_id(actor, msg, ok)
		announce(msg, 2)
	_after_state_change()


@rpc("authority", "reliable")
func feedback_rpc(msg: String, ok: bool) -> void:
	announce(msg, 0)
	audio.play("success" if ok else "error")


@rpc("authority", "reliable")
func hunger_rpc(amount: float) -> void:
	hunger = minf(100.0, hunger + amount)


func _do_gather(id: String) -> String:
	if removed_ids.has(id):
		return "That has already been gathered."
	for it in interactables:
		if it["id"] != id:
			continue
		match it["kind"]:
			"tree":
				inv.add("firewood", 2)
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
					return "Gathered firewood. The tree is used up."
				return "Gathered two firewood from the tree."
			"stone":
				inv.add("stone")
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
				return "Gathered stone."
			"dry_grass":
				inv.add("dry_grass")
				removed_ids[id] = true
				return "Gathered dry grass."
			"puffball":
				inv.add("puffball")
				removed_ids[id] = true
				return "Gathered a puffball mushroom."
			"berries":
				inv.add("berries")
				it["amount"] -= 1
				if it["amount"] <= 0:
					removed_ids[id] = true
				return "Gathered berries. Berries can be eaten raw."
			"pot", "jug", "firestarter", "torch":
				inv.add(it["kind"])
				removed_ids[id] = true
				return "Picked up the %s." % it["label"]
			"lake":
				if inv.take("jug"):
					inv.add("jug_water")
					return "Filled the jug at the lake. The jug is full of water."
				if inv.take("pot"):
					inv.add("pot_water")
					return "Filled the cooking pot directly at the lake."
				if inv.has("jug_water") and inv.has("pot_water"):
					return "Jug and pot are already full of water."
				if inv.has("jug_water"):
					return "The jug is already full of water."
				if inv.has("pot_water"):
					return "The pot is already full of water."
				if inv.has("water"):
					return "Water already carried."
				inv.add("water")
				return "Filled up with lake water. A jug or pot can carry more."
	return "Nothing to gather there."


func state_dict() -> Dictionary:
	return {
		"inv": inv.to_dict(), "fire": fire.to_dict(),
		"removed": removed_ids.keys(), "placed": placed.duplicate(),
		"amounts": _amounts_dict(),
	}


func _amounts_dict() -> Dictionary:
	var d := {}
	for it in interactables:
		d[it["id"]] = it["amount"]
	return d


func apply_state(d: Dictionary) -> void:
	var prev_fire_state := fire.state
	inv.from_dict(d.get("inv", {}))
	fire.from_dict(d.get("fire", {}))
	if not is_host and prev_fire_state == "cooking" and fire.state == "done":
		announce("The puffball mushroom soup is ready. %d servings." % fire.servings, 0)
		audio.play("cook_done")
	if fire.state != "cooking":
		cook_half_announced = false
	removed_ids.clear()
	for id in d.get("removed", []):
		removed_ids[id] = true
	placed = d.get("placed", {}).duplicate()
	var amounts: Dictionary = d.get("amounts", {})
	for it in interactables:
		if amounts.has(it["id"]):
			it["amount"] = int(amounts[it["id"]])
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if fire_panel.visible:
		_refresh_fire_panel()
	if inv_panel.visible:
		_refresh_inv_panel()
	_sync_cooking_sound()
	if in_game:
		_depenetrate()


func broadcast_state() -> void:
	if is_host and multiplayer.multiplayer_peer:
		state_rpc.rpc(state_dict())


@rpc("authority", "reliable")
func state_rpc(d: Dictionary) -> void:
	apply_state(d)
	if mp_test_mode == "client" and inv.count("dry_grass") > 0 and not mp_test_done:
		mp_test_done = true
		print("MPTEST CLIENT PASS inventory synced dry_grass=%d" % inv.count("dry_grass"))
		_quit_clean(0)


func _after_state_change() -> void:
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	_build_campfire_visual()
	if fire_panel.visible:
		_refresh_fire_panel()
	if inv_panel.visible:
		_refresh_inv_panel()
	_sync_cooking_sound()
	if in_game:
		_depenetrate()
	broadcast_state()
	if is_host:
		_save_game()


# ---------------------------------------------------------------- cooking sound
func cooking_progress() -> float:
	if fire.state != "cooking":
		return 0.0
	return clampf(1.0 - fire.cook_left / Core.COOK_SECONDS, 0.0, 1.0)


func _sync_cooking_sound() -> void:
	# Single idempotent gate for the boiling progress loop. Called on
	# every frame and every state refresh/sync; the audio layer only
	# starts/stops on a real transition, so refreshes and multiplayer
	# state broadcasts cannot stack duplicate loops. Speech Off and
	# Stop current speech (K) deliberately do not touch this: it is a
	# sound-volume effect, not narration.
	if audio == null:
		return
	audio.set_boiling(in_game and fire.state == "cooking", cooking_progress(), CAMP + Vector3(0.0, 0.7, 0.0))


func _exit_tree() -> void:
	_crash_log("clean_exit")
	var f := FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
	if f:
		f.store_string("LakeSong last-actions log. Action names only; no chat text, no PIN, no addresses.\n")
		f.store_string("clean_exit=true\n")
		for line in crash_log_lines:
			f.store_string(line + "\n")
		f.flush()
	if audio:
		audio.stop_boiling()


# ---------------------------------------------------------------- chat
func send_chat(text: String) -> void:
	if text.strip_edges() == "":
		return
	if multiplayer.multiplayer_peer:
		chat_rpc.rpc(text, my_id)
	else:
		chat_rpc(text, my_id)


@rpc("any_peer", "call_local", "reliable")
func chat_rpc(text: String, sender: int) -> void:
	print("CHAT rpc received sender=", sender, " text=", text)
	var who := "Host" if sender == 1 else "Partner"
	chat_lines.append("[b]%s:[/b] %s" % [who, text])
	while chat_lines.size() > 100:
		chat_lines.pop_front()
	chat_log.text = "\n".join(chat_lines) + "\n"
	announce("Chat from %s: %s" % [who, text], 0)
	audio.play("chat")
	if mp_test_mode == "host" and text.begins_with("MPTEST"):
		# Wait briefly for the gather request, then verify shared inventory.
		await get_tree().create_timer(1.5).timeout
		if inv.count("dry_grass") > 0:
			print("MPTEST HOST PASS chat and gather received dry_grass=%d" % inv.count("dry_grass"))
			_quit_clean(0)
		else:
			print("MPTEST HOST FAIL gather not received")
			_quit_clean(1)


func _on_chat_submitted(text: String) -> void:
	send_chat(text)
	chat_input.text = ""
	last_activation_msec = Time.get_ticks_msec()
	hide_panels()


# ---------------------------------------------------------------- save/load
func _save_game() -> void:
	var d := state_dict()
	d["player"] = [player_pos.x, player_pos.y, player_pos.z]
	d["hunger"] = hunger
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))
		f.flush()
	_crash_log("autosave")


func _load_save() -> void:
	inv = Core.Inventory.new()
	fire = Core.Campfire.new()
	removed_ids.clear()
	placed.clear()
	hunger = 100.0
	_build_world_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		apply_state(parsed)
		hunger = float(parsed.get("hunger", 100.0))
		has_saved_player_pos = false
		var saved_pos = parsed.get("player", null)
		if saved_pos is Array and saved_pos.size() == 3:
			var candidate := Vector3(float(saved_pos[0]), float(saved_pos[1]), float(saved_pos[2]))
			if candidate.is_finite():
				candidate.x = clampf(candidate.x, -HALF + 1.0, HALF - 1.0)
				candidate.z = clampf(candidate.z, -HALF + 1.0, HALF - 1.0)
				candidate.y = clampf(candidate.y, -0.5, 8.0)
				saved_player_pos = candidate
				has_saved_player_pos = true
				_crash_log("save_loaded player_pos_restored=true")


func _mp_timeout(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if not mp_test_done:
		print("MPTEST %s FAIL timeout" % mp_test_mode.to_upper())
		_quit_clean(1)


# ---------------------------------------------------------------- navigation speech
func compass_name(dir: Vector3) -> String:
	var names := ["north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"]
	var ang := atan2(dir.x, -dir.z)  # 0 = north (-z)
	var idx := int(round(ang / (PI / 4.0))) % 8
	return names[(idx + 8) % 8]


func relative_name(target: Vector3) -> String:
	var to := target - player_pos
	to.y = 0
	if to.length() < 0.5:
		return "right here"
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var f := to.normalized().dot(forward)
	var r := to.normalized().dot(right)
	if f > 0.7:
		return "ahead"
	if f < -0.7:
		return "behind"
	if r > 0.7:
		return "to the right"
	if r < -0.7:
		return "to the left"
	if f > 0:
		return "ahead right" if r > 0 else "ahead left"
	return "behind right" if r > 0 else "behind left"


func describe_target(label: String, target: Vector3) -> String:
	var dist := Vector2(target.x - player_pos.x, target.z - player_pos.z).length()
	return "%s: %s, %.0f meters, %s." % [label, relative_name(target), dist, compass_name(target - player_pos)]


func nearest_interactable(max_dist: float = 3.4) -> Dictionary:
	var best := {}
	var best_d := max_dist
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var d := Vector2(it["pos"].x - player_pos.x, it["pos"].z - player_pos.z).length()
		if d < best_d:
			best_d = d
			best = it
	return best


func faced_interactable() -> Dictionary:
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var best := {}
	var best_score := 0.55
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var to: Vector3 = it["pos"] - player_pos
		to.y = 0
		var d := to.length()
		if d > 5.0 or d < 0.01:
			continue
		var score := to.normalized().dot(forward) - d * 0.04
		if score > best_score:
			best_score = score
			best = it
	return best


func scan_surroundings() -> void:
	audio.play("scan")
	speak(scan_text())


func scan_text() -> String:
	var found: Array = []
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var d := Vector2(it["pos"].x - player_pos.x, it["pos"].z - player_pos.z).length()
		if d < 14.0:
			found.append([d, it])
	found.sort_custom(func(a, b): return a[0] < b[0])
	# One entry per kind, nearest first, up to six.
	var seen := {}
	var parts: Array[String] = []
	for entry in found:
		var it: Dictionary = entry[1]
		if seen.has(it["kind"]):
			continue
		seen[it["kind"]] = true
		parts.append(describe_target(it["label"], it["pos"]))
		if parts.size() >= 6:
			break
	var surface := surface_at(floori(player_pos.x), floori(player_pos.z))
	var head := "Scan. Standing on %s, facing %s. " % [surface, compass_name(Vector3(-sin(yaw), 0, -cos(yaw)))]
	var partner_part := describe_target("Partner", partner_pos) if partner_known else "Partner not connected."
	return head + partner_part + " " + (" ".join(parts) if parts.size() > 0 else "Nothing notable nearby.")


func status_readout() -> void:
	var surface := surface_at(floori(player_pos.x), floori(player_pos.z))
	var jug_state := "Jug: full of water." if inv.has("jug_water") else ("Jug: empty." if inv.has("jug") else "Jug: none carried; one is at camp or can be crafted in inventory.")
	var host_part := ""
	if is_host and host_pin != "":
		var lan := host_lan_address()
		host_part = " Hosting on the local network. LAN address %s port %d. LAN PIN %s." % [lan if lan != "" else "not found", DEFAULT_PORT, spoken_pin(host_pin)]
	speak("Status. Hunger %d of 100. Standing on %s. Facing %s. %s %s %s%s" % [
		int(hunger), surface, compass_name(Vector3(-sin(yaw), 0, -cos(yaw))),
		describe_target("Camp", CAMP),
		describe_target("Partner", partner_pos) if partner_known else "Partner not connected.", jug_state, host_part])


# ---------------------------------------------------------------- panels content
func _focused_text(box: VBoxContainer) -> String:
	for child in box.get_children():
		if child is Control and not _is_dying(child) and (child as Control).has_focus():
			return _entry_text(child)
	return ""


func _focused_entry_index(panel: Control) -> int:
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or _is_dying(owner):
		return focus_intended_index if focus_intended_panel == panel else -1
	return _panel_entries(panel).find(owner)


func _restore_focus(box: VBoxContainer, panel: Control, wanted: String, wanted_index: int = -1) -> void:
	# Synchronous restore to the live replacement entry. The old
	# deferred version could grab the queued-for-deletion button with
	# the same text; when it freed a frame later, focus became null
	# and keyboard access to the menu was lost until a mouse click.
	_fit_panel(box)
	if not panel.visible:
		return
	if wanted == "" and focus_intended_panel == panel:
		wanted = focus_intended_text
		wanted_index = focus_intended_index
	var entry := _choose_entry(panel, wanted, wanted_index)
	# Suppress entry speech here: the action feedback speaks instead.
	# Guard recovery (focus actually lost) speaks the entry once.
	_focus_entry(panel, entry, true)


func _clear_box(box: VBoxContainer, keep_title: bool = true) -> void:
	var children := box.get_children()
	for i in range(children.size() - 1, -1, -1):
		if keep_title and i == 0:
			continue
		var child := children[i]
		if child is Control:
			# Dying controls can never take or keep focus, be activated
			# by a rapid second Enter, or be chosen by focus restore.
			child.set_meta("dying", true)
			child.focus_mode = Control.FOCUS_NONE
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if child is Button:
				(child as Button).disabled = true
		child.queue_free()


func _refresh_fire_panel() -> void:
	var wanted := _focused_text(fire_box)
	var wanted_index := _focused_entry_index(fire_panel)
	_clear_box(fire_box)
	_label(fire_box, fire.describe())
	match fire.state:
		"none":
			_button(fire_box, "Build campfire. Needs dry grass and two firewood.", func() -> void:
				request_action("build_fire"))
		"built":
			_button(fire_box, "Light with firestarter.", func() -> void:
				request_action("light_fire", {"method": "firestarter"}))
			_button(fire_box, "Light with torch.", func() -> void:
				request_action("light_fire", {"method": "torch"}))
		"lit":
			_button(fire_box, "Place pot on campfire.", func() -> void:
				request_action("place_pot"))
		"pot":
			_button(fire_box, "Add puffball mushroom.", func() -> void:
				request_action("add_puffball"))
			_button(fire_box, "Add water. Needs water carried from the lake.", func() -> void:
				request_action("add_water"))
			_button(fire_box, "Start cooking puffball soup.", func() -> void:
				request_action("start_cooking"))
			_button(fire_box, "Empty pot.", func() -> void:
				request_action("empty_pot"))
			_button(fire_box, "Remove pot from campfire.", func() -> void:
				request_action("remove_pot"))
		"cooking":
			_label(fire_box, "Soup is cooking. Boiling bubbles speed up as it nears done.")
			_button(fire_box, "Empty pot and cancel cooking.", func() -> void:
				request_action("empty_pot"))
			_button(fire_box, "Remove pot from campfire.", func() -> void:
				request_action("remove_pot"))
		"done":
			_button(fire_box, "Eat a serving of soup.", func() -> void:
				request_action("eat_soup"))
			_button(fire_box, "Empty pot.", func() -> void:
				request_action("empty_pot"))
			_button(fire_box, "Remove pot from campfire.", func() -> void:
				request_action("remove_pot"))
	_button(fire_box, "Close campfire menu (Escape).", func() -> void: hide_panels())
	_restore_focus(fire_box, fire_panel, wanted, wanted_index)


func _refresh_inv_panel() -> void:
	var wanted := _focused_text(inv_box)
	var wanted_index := _focused_entry_index(inv_panel)
	_clear_box(inv_box)
	_label(inv_box, inv.describe())
	_button(inv_box, "Eat berries.", func() -> void: request_action("eat_berries"))
	_button(inv_box, "Craft firestarter. Needs stone 1, have %d; dry grass 1, have %d." % [inv.count("stone"), inv.count("dry_grass")], func() -> void:
		request_action("craft_firestarter"))
	_button(inv_box, "Craft torch. Needs firewood 1, have %d; dry grass 1, have %d." % [inv.count("firewood"), inv.count("dry_grass")], func() -> void:
		request_action("craft_torch"))
	_button(inv_box, "Craft jug. Needs stone 2, have %d." % inv.count("stone"), func() -> void:
		request_action("craft_jug"))
	_button(inv_box, "Craft two wooden blocks. Needs firewood 1, have %d." % inv.count("firewood"), func() -> void:
		request_action("craft_planks"))
	_button(inv_box, "Craft stone block. Needs stone 1, have %d." % inv.count("stone"), func() -> void:
		request_action("craft_stone_block"))
	_button(inv_box, "Selected block for placing.", func() -> void:
		selected_block = "stone_block" if selected_block == "plank_block" else "plank_block"
		speak("Selected block: %s." % Core.ITEM_NAMES[selected_block]))
	_button(inv_box, "Close inventory (Escape).", func() -> void: hide_panels())
	_restore_focus(inv_box, inv_panel, wanted, wanted_index)


# ---------------------------------------------------------------- input and movement
func _input(event: InputEvent) -> void:
	# Keyboard-access softlock guard: _input runs before GUI handling.
	# ANY key press while a menu/panel is open first recovers focus
	# immediately if it is null/invalid/outside the panel, so arrows,
	# Tab, Enter, Escape, help key, or any other key can never leave
	# the player stranded needing a mouse click.
	if event is InputEventKey and event.pressed:
		var k := _event_key_code(event)
		if keybind_panel and keybind_panel.capture_action != "":
			if not event.echo:
				keybind_panel.handle_capture_key(k)
			get_viewport().set_input_as_handled()
			return
		var panel := _visible_panel()
		if panel != null:
			if not _focus_owner_valid(panel):
				_focus_guard()
				var owner := get_viewport().gui_get_focus_owner()
				if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and not (owner is LineEdit):
					# Recovery press only; do not also activate.
					get_viewport().set_input_as_handled()
					return
			if k == _bound_key("help") and not event.echo:
				# Help key only toggles help. In a text field it types.
				if get_viewport().gui_get_focus_owner() is LineEdit:
					return
				_toggle_help(panel)
				get_viewport().set_input_as_handled()
				return
			if k == KEY_ESCAPE and not event.echo:
				# Escape only closes the open menu one level, including
				# from text fields. At the main menu it is a no-op.
				if connecting or panel == join_panel:
					cancel_join()
				elif panel == keybind_panel:
					_close_keybinds()
				elif panel == options_panel:
					_close_options()
				elif panel == help_panel:
					close_help()
				elif panel == menu_panel:
					pass  # Main menu: Escape does nothing; focus remains.
				elif in_game:
					last_activation_msec = Time.get_ticks_msec()
					hide_panels()
				get_viewport().set_input_as_handled()
				return
		elif not in_game and not shot_mode and mp_test_mode == "":
			# No panel at menu level: restore the main menu at once.
			show_menu()
			if k == _bound_key("help") and not event.echo:
				_open_help(menu_panel)
			if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE]:
				get_viewport().set_input_as_handled()
				return
		if k == _bound_key("stop_speech") and not event.echo:
			# Temporary stop-current-speech, anywhere except text entry
			# (chat, address, port, PIN, profile fields keep the letter).
			if not (get_viewport().gui_get_focus_owner() is LineEdit):
				stop_current_speech()
				get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not in_game:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := _event_key_code(event)
		if any_panel_open():
			if k == KEY_ESCAPE:
				last_activation_msec = Time.get_ticks_msec()
				hide_panels()
			return
		# Rapid chat/Escape right after a panel transition (Resume,
		# Close, chat submit) must not immediately open chat/pause.
		if k in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, _bound_key("chat")] and Time.get_ticks_msec() - last_activation_msec < ACTIVATION_LOCK_MSEC:
			return
		if k == KEY_ESCAPE:
			show_panel(pause_panel)
			return
		if k == KEY_TAB:
			scan_surroundings()
			return
		if k == KEY_KP_ENTER and _bound_key("chat") == KEY_ENTER:
			k = KEY_ENTER
		match _action_for_key(k):
			"sonar":
				scan_surroundings()
			"gps":
				show_panel(gps_panel)
			"spoken_map":
				speak(spoken_map())
			"announcement_log":
				_refresh_log_panel()
				show_panel(log_panel)
			"repeat_announcement":
				if last_spoken != "":
					speak(last_spoken, true, false)
			"stop_speech":
				stop_current_speech()  # also handled in _input; harmless repeat
			"interact":
				interact()
			"place_block":
				place_block()
			"remove_block":
				remove_block()
			"inventory":
				_refresh_inv_panel()
				suppress_next_button_speech = true
				show_panel(inv_panel)
				speak(inv.describe())
			"status":
				status_readout()
			"camp_direction":
				speak(describe_target("Camp", CAMP))
			"partner_direction":
				speak(describe_target("Partner", partner_pos) if partner_known else "Partner not connected.")
			"partner_beacon":
				beacon_on = not beacon_on
				speak("Partner beacon %s." % ("on" if beacon_on else "off"))
			"change_block":
				selected_block = "stone_block" if selected_block == "plank_block" else "plank_block"
				speak("Selected block: %s." % Core.ITEM_NAMES[selected_block])
			"chat":
				last_activation_msec = Time.get_ticks_msec()
				show_panel(chat_panel)
			"help":
				_open_help(null)
			"jump":
				if on_ground:
					vel_y = 4.6
					on_ground = false


func interact() -> void:
	var it := nearest_interactable()
	_crash_log("interact kind=%s id=%s" % [str(it.get("kind", "none")), str(it.get("id", "none"))], true)
	if it.is_empty():
		announce("Nothing within reach. %s or Tab scans surroundings." % _key_name(_bound_key("sonar")), 0)
		audio.play("error")
		return
	if it["kind"] == "campfire":
		_refresh_fire_panel()
		suppress_next_button_speech = true
		show_panel(fire_panel)
		speak(fire.describe())
		return
	audio.play("gather")
	request_action("gather", {"id": it["id"]})
	# The gathered node may have been removed; never keep a stale
	# faced target pointing at a freed/removed node.
	faced_id = ""
	faced_announced_id = ""
	faced_label = ""


func faced_cell() -> Vector3:
	# Cell in front of the player at feet level, for placing.
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var target := player_pos + forward * 1.6
	return Vector3(floori(target.x), floori(player_pos.y + 0.1), floori(target.z))


func place_block() -> void:
	var cell := faced_cell()
	var key := "%d,%d,%d" % [int(cell.x), int(cell.y), int(cell.z)]
	audio.play("place")
	request_action("place_block", {"key": key, "kind": selected_block})


func remove_block() -> void:
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	for dist in [1.2, 1.8, 2.4, 3.0]:
		var target: Vector3 = player_pos + forward * float(dist)
		for y_off in [0.0, 1.0, -1.0]:
			var cell := Vector3(floori(target.x), floori(player_pos.y + y_off), floori(target.z))
			var key := "%d,%d,%d" % [int(cell.x), int(cell.y), int(cell.z)]
			if placed.has(key):
				audio.play("remove")
				request_action("remove_block", {"key": key})
				return
	announce("No placed block in front.", 0)
	audio.play("error")


func _process(dt: float) -> void:
	if shot_mode:
		return
	_focus_guard()
	if multiplayer.multiplayer_peer:
		multiplayer.poll()
	_tick_join_timeout(dt)
	_tick_discovery(dt)
	if not in_game:
		_sync_cooking_sound()
		# Slow menu backdrop view of the clearing.
		var t := Time.get_ticks_msec() / 1000.0
		camera.position = Vector3(-13, 6.5, 13)
		camera.look_at(Vector3(2, 0.5, -2), Vector3.UP)
		return
	# Campfire timers are authoritative on host; clients count down
	# locally only to drive the boiling rate/visual timer between the
	# host's state broadcasts (completion/cancel still come from host).
	if is_host:
		var event := fire.tick(dt, inv)
		if event != "":
			announce(event, 0)
			if event.contains("ready"):
				audio.play("cook_done")
			_after_state_change()
	elif fire.state == "cooking":
		fire.cook_left = maxf(0.0, fire.cook_left - dt)
	if fire.state != "cooking":
		cook_half_announced = false
	else:
		# Sparse progress: one halfway note, queued after current
		# speech instead of interrupting it. Start and ready are
		# announced as events; the boiling loop carries the rest.
		if not cook_half_announced and fire.cook_left <= Core.COOK_SECONDS * 0.5:
			cook_half_announced = true
			announce("Soup cooking. About %d seconds left." % int(ceil(fire.cook_left)), 1, false)
	_sync_cooking_sound()
	timers["hunger"] += dt
	if timers["hunger"] > 20.0:
		timers["hunger"] = 0.0
		hunger = maxf(0.0, hunger - 1.0)
		if hunger == 25.0:
			announce("Hunger is low. Berries or soup would help.", 0)

	_depenetrate()
	if not any_panel_open():
		_move(dt)
	_update_camera(dt)
	_update_faced()
	_update_hud()
	# Partner beacon and transform sync.
	timers["beacon"] += dt
	if beacon_on and partner_known and timers["beacon"] > 1.4:
		timers["beacon"] = 0.0
		var d := player_pos.distance_to(partner_pos)
		audio.play("beacon", clampf(1.1 - d / 30.0, 0.1, 1.0), clampf(1.3 - d / 40.0, 0.7, 1.3))
	timers["sync"] += dt
	if timers["sync"] > 0.12 and multiplayer.multiplayer_peer:
		timers["sync"] = 0.0
		transform_rpc.rpc(player_pos, yaw)


@rpc("any_peer", "unreliable")
func transform_rpc(pos: Vector3, remote_yaw: float) -> void:
	partner_pos = pos
	partner_known = true
	partner_marker.visible = true
	partner_marker.position = pos - Vector3(0, 0.5, 0)
	partner_marker.rotation.y = remote_yaw + PI


func _move(dt: float) -> void:
	var turn := 0.0
	if _bound_pressed("turn_left") or Input.is_key_pressed(KEY_LEFT):
		turn += 1.0
	if _bound_pressed("turn_right") or Input.is_key_pressed(KEY_RIGHT):
		turn -= 1.0
	yaw += turn * 1.9 * dt
	if _bound_pressed("look_up"):
		pitch = clampf(pitch + 1.2 * dt, -0.9, 0.9)
	if _bound_pressed("look_down"):
		pitch = clampf(pitch - 1.2 * dt, -0.9, 0.9)
	var forward := Vector3(-sin(yaw), 0, -cos(yaw))
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var wish := Vector3.ZERO
	if _bound_pressed("move_forward"):
		wish += forward
	if _bound_pressed("move_back"):
		wish -= forward
	if _bound_pressed("strafe_right"):
		wish += right
	if _bound_pressed("strafe_left"):
		wish -= right
	var in_water := surface_at(_cell_coord(player_pos.x), _cell_coord(player_pos.z)) == "water"
	var speed := 2.2 if in_water else 4.2
	if wish.length() > 0.01:
		wish = wish.normalized() * speed * dt
		var before := player_pos
		if _try_move(wish):
			audio.play("collision", 0.7)
			announce("Blocked.", 2)
		step_accum += Vector2(player_pos.x - before.x, player_pos.z - before.z).length()
		if step_accum > 2.0 and on_ground:
			step_accum = 0.0
			var surface := surface_at(_cell_coord(player_pos.x), _cell_coord(player_pos.z))
			audio.play("splash" if surface == "water" else "step_" + surface, 0.8)
	# Gravity and ground.
	var top := ground_top(player_pos.x, player_pos.z)
	if player_pos.y > top + 0.01 or vel_y > 0.0:
		vel_y = maxf(vel_y - 14.0 * dt, -18.0)
		player_pos.y += vel_y * dt
		if player_pos.y <= top:
			player_pos.y = top
			vel_y = 0.0
			on_ground = true
	else:
		player_pos.y = top
		on_ground = true
		vel_y = 0.0


func _blocked(next: Vector3) -> bool:
	# Player cylinder against every solid footprint, at current feet
	# height and at stepped-up height (head clearance after a step).
	if absf(next.x) > HALF - 1.0 or absf(next.z) > HALF - 1.0:
		return true
	var p := Vector2(next.x, next.z)
	var support := ground_top(next.x, next.z)
	var feet_levels := [next.y]
	if support > next.y and support - next.y <= STEP_UP:
		feet_levels.append(support)
	for solid in _solids_near(next):
		for feet in feet_levels:
			if _solid_blocks(solid, p, feet):
				return true
	return false


func _try_move(delta: Vector3) -> bool:
	# Substepped movement with axis sliding: no approach angle, speed,
	# or frame rate can tunnel into a solid, and a blocked diagonal
	# still slides along the obstacle instead of wedging. Returns
	# true when any part of the move was refused by collision.
	var collided := false
	var steps := clampi(int(ceil(delta.length() / 0.05)), 1, 64)
	var step := delta / float(steps)
	for i in steps:
		var next := player_pos + step
		next.x = clampf(next.x, -HALF + 1.0, HALF - 1.0)
		next.z = clampf(next.z, -HALF + 1.0, HALF - 1.0)
		# A move that reduces existing penetration is always allowed:
		# refusing it is what wedged the player inside the rocks.
		var current_depth := _penetration_depth(player_pos)
		if not _blocked(next) or _penetration_depth(next) < current_depth - 0.001:
			player_pos = next
			continue
		collided = true
		var slide_x := Vector3(next.x, player_pos.y, player_pos.z)
		var slide_z := Vector3(player_pos.x, player_pos.y, next.z)
		if absf(step.x) > 0.0001 and (not _blocked(slide_x) or _penetration_depth(slide_x) < current_depth - 0.001):
			player_pos = slide_x
		elif absf(step.z) > 0.0001 and (not _blocked(slide_z) or _penetration_depth(slide_z) < current_depth - 0.001):
			player_pos = slide_z
		else:
			break
	return collided


func _update_camera(dt: float) -> void:
	bob_t += dt * 7.0
	var bob := sin(bob_t) * 0.045 if camera_motion and on_ground else 0.0
	camera.position = player_pos + Vector3(0, 1.62 + bob, 0)
	camera.rotation = Vector3(pitch, yaw, 0)


func _update_faced() -> void:
	# Announce only when the faced target identity changes (movement,
	# turn, or interaction). The label must stay stable: embedding
	# fire.describe() here made the cooking countdown change the label
	# every second, looping "Facing campfire..." and truncating speech.
	var it := faced_interactable()
	var id := str(it.get("id", ""))
	var label := ""
	if not it.is_empty():
		label = "campfire" if it["kind"] == "campfire" else str(it["label"])
	faced_label = label
	if id == faced_id:
		return
	faced_id = id
	if label == "":
		faced_announced_id = ""
		return
	if id == faced_announced_id:
		return
	faced_announced_id = id
	if any_panel_open():
		return  # No facing speech while a menu/panel owns focus.
	announce("Facing %s." % label, 1)


func _update_hud() -> void:
	var surface := surface_at(floori(player_pos.x), floori(player_pos.z))
	var facing := compass_name(Vector3(-sin(yaw), 0, -cos(yaw)))
	var text := "LakeSong  Hunger %d  %s  Facing %s%s" % [
		int(hunger), surface, facing,
		"  Facing: " + faced_label if faced_label != "" else ""]
	if hud_label.text != text:
		hud_label.text = text


# ---------------------------------------------------------------- self-test
func _run_selftest() -> void:
	var counts := [0, 0]  # [passed, failed]; array so lambda captures by reference
	var check := func(name: String, cond: bool) -> void:
		if cond:
			counts[0] += 1
			print("PASS ", name)
		else:
			counts[1] += 1
			print("FAIL ", name)

	# Inventory logic.
	var inv2: Core.Inventory = Core.Inventory.new()
	inv2.add("dry_grass")
	inv2.add("firewood", 2)
	check.call("inventory counts", inv2.count("firewood") == 2)
	check.call("inventory take refuses shortage", not inv2.take("stone"))
	check.call("inventory describe", inv2.describe().contains("firewood: 2"))

	# Campfire state machine, full cooking route.
	var f: Core.Campfire = Core.Campfire.new()
	check.call("light before build refused", f.light(inv2, "firestarter").contains("no unlit"))
	check.call("build campfire", f.build(inv2).begins_with("Campfire built") and f.state == "built")
	check.call("build consumes materials", inv2.count("dry_grass") == 0 and inv2.count("firewood") == 0)
	inv2.add("firestarter")
	check.call("light with firestarter", f.light(inv2, "firestarter").contains("lit") and f.state == "lit")
	check.call("firestarter kept", inv2.count("firestarter") == 1)
	check.call("place pot needs pot", f.place_pot(inv2).contains("needs the cooking pot"))
	inv2.add("pot")
	check.call("place pot", f.place_pot(inv2).begins_with("Pot placed") and f.state == "pot")
	check.call("cook without ingredients refused", f.start_cooking().contains("needs water"))
	inv2.add("puffball", 2)
	inv2.add("water")
	check.call("add puffball 1", f.add_puffball(inv2).contains("1 of 2"))
	check.call("add puffball 2", f.add_puffball(inv2).contains("2 of 2"))
	check.call("add water", f.add_water(inv2).begins_with("Water added"))
	check.call("can cook", f.can_cook())
	check.call("start cooking", f.start_cooking().contains("cooking") and f.state == "cooking")
	check.call("eat before done refused", f.eat().contains("no finished soup"))
	var ev := f.tick(Core.COOK_SECONDS + 1.0)
	check.call("cooking completes on timer", ev.contains("ready") and f.state == "done" and f.servings == 4)
	check.call("eat serving", f.eat().begins_with("Ate") and f.servings == 3)

	# Softlock regression: pot placed before water was fetched. Ingredients
	# in any order, remove-pot and empty-pot recovery, burn-down pot return.
	var inv3: Core.Inventory = Core.Inventory.new()
	inv3.add("dry_grass")
	inv3.add("firewood", 2)
	inv3.add("firestarter")
	inv3.add("pot")
	var f2: Core.Campfire = Core.Campfire.new()
	f2.build(inv3)
	f2.light(inv3, "firestarter")
	check.call("pot placed with no water carried", f2.place_pot(inv3).begins_with("Pot placed") and f2.state == "pot" and not f2.water_in_pot)
	check.call("add water refused with none carried, no trap", f2.add_water(inv3).contains("Fill the jug or the pot at the lake") and f2.state == "pot")
	inv3.add("puffball", 2)
	f2.add_puffball(inv3)
	f2.add_puffball(inv3)
	check.call("cook refused pot-first no water", f2.start_cooking().contains("needs water") and f2.state == "pot")
	inv3.add("water")
	check.call("water added after pot and puffballs", f2.add_water(inv3).begins_with("Water added") and f2.can_cook())
	check.call("pot-first route cooks", f2.start_cooking().contains("cooking"))
	check.call("pot-first route finishes", f2.tick(Core.COOK_SECONDS + 1.0).contains("ready") and f2.state == "done")
	check.call("remove pot from done returns pot", f2.remove_pot(inv3).begins_with("Pot removed") and f2.state == "lit" and inv3.count("pot") == 1)
	f2.place_pot(inv3)
	inv3.add("puffball")
	f2.add_puffball(inv3)
	check.call("empty pot returns ingredients", f2.empty_pot(inv3).contains("returned") and inv3.count("puffball") == 1 and f2.state == "pot" and f2.puffballs_in_pot == 0)
	check.call("remove empty pot recovery", f2.remove_pot(inv3).begins_with("Pot removed") and f2.state == "lit" and inv3.count("pot") == 1)
	f2.place_pot(inv3)
	var burn_ev := f2.tick(Core.FIRE_SECONDS + 1.0, inv3)
	check.call("burn-down returns pot to inventory", burn_ev.contains("returned to the shared inventory") and f2.state == "none" and inv3.count("pot") == 1)
	# Campfire panel in pot state always offers recovery options and Close.
	fire = Core.Campfire.new()
	fire.state = "pot"
	_refresh_fire_panel()
	var fire_labels: Array[String] = []
	for b in fire_box.find_children("", "Button", true, false):
		fire_labels.append(b.text)
	check.call("pot panel offers add water", fire_labels.any(func(t: String) -> bool: return t.begins_with("Add water.")))
	check.call("pot panel offers empty and remove pot", fire_labels.has("Empty pot.") and fire_labels.has("Remove pot from campfire."))
	check.call("pot panel offers close", fire_labels.has("Close campfire menu (Escape)."))
	# Jug routes: direct pot fill at lake, jug fill then pour into dry pot
	# already on the fire, craftable replacement jug.
	inv = Core.Inventory.new()
	inv.add("pot")
	check.call("direct pot fill at lake", _do_gather("lake").contains("Filled the cooking pot") and inv.count("pot_water") == 1 and inv.count("pot") == 0)
	var f3: Core.Campfire = Core.Campfire.new()
	inv.add("dry_grass")
	inv.add("firewood", 2)
	inv.add("firestarter")
	f3.build(inv)
	f3.light(inv, "firestarter")
	check.call("filled pot placed with water", f3.place_pot(inv).contains("full of water") and f3.water_in_pot)
	inv = Core.Inventory.new()
	inv.add("jug")
	inv.add("pot")
	check.call("jug filled at lake first", _do_gather("lake").contains("Filled the jug") and inv.count("jug_water") == 1)
	check.call("inventory readout shows full jug", inv.describe().contains("full jug of water: 1"))
	var f4: Core.Campfire = Core.Campfire.new()
	inv.add("dry_grass")
	inv.add("firewood", 2)
	inv.add("firestarter")
	f4.build(inv)
	f4.light(inv, "firestarter")
	f4.place_pot(inv)
	check.call("dry pot on fire before jug pour", f4.state == "pot" and not f4.water_in_pot)
	check.call("jug pours into pot on campfire", f4.add_water(inv).contains("from the jug") and f4.water_in_pot and inv.count("jug") == 1 and inv.count("jug_water") == 0)
	inv = Core.Inventory.new()
	apply_action("craft_jug", {}, my_id)
	check.call("craft jug refused without stone", inv.count("jug") == 0 and last_spoken.begins_with("Cannot craft jug."))
	inv.add("stone", 2)
	apply_action("craft_jug", {}, my_id)
	check.call("craft jug in inventory action", inv.count("jug") == 1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

	# Save/load round-trip through the real save file functions.
	inv.add("puffball", 3)
	fire = f
	removed_ids["grass0"] = true
	placed["1,1,1"] = "plank_block"
	_save_game()
	var saved_inv_count := inv.count("puffball")
	inv = Core.Inventory.new()
	fire = Core.Campfire.new()
	removed_ids.clear()
	placed.clear()
	_load_save()
	check.call("save/load inventory", inv.count("puffball") == saved_inv_count)
	check.call("save/load campfire", fire.state == "done" and fire.servings == 3)
	check.call("save/load removed nodes", removed_ids.has("grass0"))
	check.call("save/load placed blocks", placed.get("1,1,1") == "plank_block")
	# Clean the self-test save so a first real game starts fresh.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

	# Menu buttons exist, labelled with terminal punctuation, signals wired.
	check.call("menu has five buttons", menu_buttons.size() == 5)
	var labels_ok := true
	var signals_ok := true
	for b in menu_buttons:
		if not b.text.ends_with("."):
			labels_ok = false
		if b.pressed.get_connections().size() == 0:
			signals_ok = false
	check.call("menu button labels end with period", labels_ok)
	check.call("menu button signals connected", signals_ok)

	# World data sanity.
	check.call("interactables generated", interactables.size() > 40)
	check.call("lake surface is water", surface_at(10, 10) == "water")
	check.call("camp surface is dirt", surface_at(-5, 1) == "dirt")
	check.call("compass north", compass_name(Vector3(0, 0, -1)) == "north")
	check.call("audio streams built", audio.streams.size() >= 18)
	# Exit-leak regression: shutdown stops players and drops every
	# stream reference, so no AudioStreamPlaybackWAV/AudioStreamWAV
	# pair survives to ObjectDB cleanup. Tested on a throwaway audio
	# node so the live one keeps working for later checks.
	var probe_audio = AudioScript.new()
	add_child(probe_audio)
	probe_audio.play("success")
	probe_audio.shutdown()
	var probe_clear: bool = probe_audio.streams.is_empty() and probe_audio.boiling_player.stream == null
	for pp in probe_audio.players:
		probe_clear = probe_clear and pp.stream == null and not pp.playing
	check.call("audio shutdown clears players and streams for clean exit", probe_clear)
	remove_child(probe_audio)
	probe_audio.free()

	# Announcement log: menu speech is not read-all; log dedupes and rotates.
	announcement_log.clear()
	show_menu()
	check.call("menu speaks title, focused item, and help key only", last_spoken == "LakeSong main menu. New Game. Press H for help.")
	check.call("help key phrase logged at startup", announcement_log.has("LakeSong main menu. New Game. Press H for help."))
	speak("Log entry A.")
	speak("Log entry A.")
	speak("Log entry B.")
	check.call("announcement log dedupes consecutive", announcement_log.count("Log entry A.") == 1)
	for i in 60:
		speak("Rotation entry %d." % i)
	check.call("announcement log rotates at cap", announcement_log.size() == LOG_MAX)
	check.call("sonar always names partner", scan_text().contains("Partner not connected."))
	check.call("spoken map names landmarks", spoken_map().contains("Lake Shore") and spoken_map().contains("Partner"))
	var help_buttons := help_box.find_children("", "Button", true, false).size()
	var gps_buttons := gps_box.find_children("", "Button", true, false).size()
	check.call("help entries selectable", help_buttons >= 16)
	check.call("gps targets selectable", gps_buttons == 6)
	# Crafting in inventory actions, with refusals.
	inv = Core.Inventory.new()
	apply_action("craft_firestarter", {}, my_id)
	check.call("craft firestarter refused without materials", inv.count("firestarter") == 0 and last_spoken.begins_with("Cannot craft firestarter."))
	inv.add("stone")
	inv.add("dry_grass", 2)
	inv.add("firewood")
	apply_action("craft_firestarter", {}, my_id)
	apply_action("craft_torch", {}, my_id)
	check.call("craft firestarter and torch", inv.count("firestarter") == 1 and inv.count("torch") == 1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	# Join cancel regression: Cancel Join always offered; cancel, timeout,
	# and failure all return to the main menu focused on Join Game.
	var join_labels: Array[String] = []
	for b in join_panel.find_children("", "Button", true, false):
		join_labels.append(b.text)
	check.call("join screen offers cancel join", join_labels.has("Cancel Join (Escape)."))
	check.call("join screen offers pin and manual join", join_labels.has("Join with PIN.") and join_labels.has("Join by Address."))
	show_panel(join_panel)
	cancel_join()
	check.call("cancel join returns to menu", menu_panel.visible and not join_panel.visible)
	check.call("cancel join focuses join game", get_viewport().gui_get_focus_owner() == menu_buttons[1])
	check.call("cancel join spoken and logged", last_spoken == "Join cancelled." and announcement_log.has("Join cancelled."))
	# Cancel while connecting (real peer to a dead local port).
	start_join("127.0.0.1", 1)
	check.call("connecting state keeps cancel focused", connecting and join_panel.visible and get_viewport().gui_get_focus_owner() == join_cancel_button)
	cancel_join()
	check.call("cancel while connecting aborts peer", not connecting and join_peer == null and multiplayer.multiplayer_peer == null)
	check.call("cancel while connecting returns focus", menu_panel.visible and get_viewport().gui_get_focus_owner() == menu_buttons[1])
	# Escape cancels from the join screen.
	show_panel(join_panel)
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	_input(esc)
	check.call("escape cancels join screen", menu_panel.visible and last_spoken == "Join cancelled.")
	# Timeout returns with spoken reason and menu focus.
	connecting = true
	join_time_left = 0.01
	_tick_join_timeout(0.02)
	check.call("join timeout returns to menu", not connecting and menu_panel.visible and get_viewport().gui_get_focus_owner() == menu_buttons[1])
	check.call("join timeout spoken and logged", last_spoken.begins_with("Connection timed out.") and announcement_log.has(last_spoken))
	# Connection failure returns with spoken reason and menu focus.
	connecting = true
	_on_connection_failed()
	check.call("join failure returns to menu", not connecting and menu_panel.visible and get_viewport().gui_get_focus_owner() == menu_buttons[1])
	check.call("join failure spoken and logged", last_spoken.begins_with("Connection failed.") and announcement_log.has(last_spoken))
	# LAN PIN discovery: format, packet codec, validation, cancel search.
	var pin := generate_pin()
	check.call("pin is six digits", pin.length() == 6 and pin.is_valid_int())
	check.call("spoken pin digit friendly", spoken_pin("123456") == "1 2 3 4 5 6")
	var decoded := decode_discovery_packet(discovery_packet("123456", DEFAULT_PORT))
	check.call("discovery packet round trip", decoded.get("pin", "") == "123456" and int(decoded.get("port", 0)) == DEFAULT_PORT)
	check.call("discovery packet rejects garbage", decode_discovery_packet("hello".to_utf8_buffer()).is_empty())
	check.call("discovery packet rejects bad pin", decode_discovery_packet("LAKESONG1|12|47770".to_utf8_buffer()).is_empty())
	host_pin = "123456"
	check.call("host validates correct pin", validate_pin("123456"))
	check.call("host rejects wrong pin", not validate_pin("654321"))
	check.call("host bind is LAN accessible", HOST_BIND_ADDRESS == "*")
	check.call("host lan address lookup returns string", host_lan_address() is String)
	start_pin_search("123456")
	check.call("pin search is cancellable state", searching and connecting and join_panel.visible and get_viewport().gui_get_focus_owner() == join_cancel_button)
	cancel_join()
	check.call("cancel during pin search cleans socket", not searching and not connecting and discovery_peer == null and menu_panel.visible and get_viewport().gui_get_focus_owner() == menu_buttons[1])
	start_pin_search("12")
	check.call("short pin refused without search", not searching and last_spoken.begins_with("Enter the 6-digit LAN PIN"))
	# Manual fallback still starts and cancels.
	start_join("127.0.0.1", 1, "123456")
	check.call("manual address join cancellable", connecting and join_panel.visible)
	cancel_join()
	check.call("manual join cancel returns focus", menu_panel.visible and get_viewport().gui_get_focus_owner() == menu_buttons[1])
	# Facing-loop regression: full cook facing the campfire, no movement.
	# Facing announced at most once; cooking progress bounded (halfway
	# note plus ready event), despite per-tick state/HUD refresh.
	fire = Core.Campfire.new()
	fire.state = "cooking"
	fire.cook_left = Core.COOK_SECONDS
	fire.fire_left = 600.0
	player_pos = Vector3(-5.0, 1.5, 4.0)
	yaw = 0.0
	pitch = 0.0
	faced_id = ""
	faced_announced_id = ""
	faced_label = ""
	cook_half_announced = false
	last_announce_text = ""
	last_announce_msec = -100000
	announcement_log.clear()
	in_game = true
	is_host = true
	hide_panels()
	for i in 140:
		_process(0.5)
		_refresh_fire_panel()
		_update_hud()
	var facing_count := 0
	var progress_count := 0
	var ready_count := 0
	for entry in announcement_log:
		if entry.begins_with("Facing campfire"):
			facing_count += 1
		if entry.begins_with("Soup cooking. About"):
			progress_count += 1
		if entry.contains("soup is ready"):
			ready_count += 1
	print("COOKSPEAK facing=%d progress=%d ready=%d state=%s log=%s" % [facing_count, progress_count, ready_count, fire.state, str(announcement_log)])
	check.call("no facing loop while cooking", facing_count == 1)
	check.call("cooking progress bounded", progress_count == 1 and ready_count == 1 and fire.state == "done")
	check.call("boiling stops on complete", not audio.boiling_active and not audio.boiling_player.playing)
	# Boiling progress sound: rate/pitch/volume monotonic, one reused
	# positional player, idempotent sync, independent of speech controls.
	var rate_start: float = audio.boiling_bubble_rate(0.0)
	var rate_mid: float = audio.boiling_bubble_rate(0.5)
	var rate_near: float = audio.boiling_bubble_rate(0.95)
	check.call("boiling rate monotonic", rate_start < rate_mid and rate_mid < rate_near)
	check.call("boiling pitch monotonic", audio.boiling_pitch(0.0) < audio.boiling_pitch(0.5) and audio.boiling_pitch(0.5) < audio.boiling_pitch(1.0))
	check.call("boiling volume monotonic", audio.boiling_volume_scale(0.0) < audio.boiling_volume_scale(0.5) and audio.boiling_volume_scale(0.5) < audio.boiling_volume_scale(1.0))
	check.call("boiling stream loops", audio.streams["boiling_loop"].loop_mode == AudioStreamWAV.LOOP_FORWARD)
	var help_texts: Array[String] = []
	for b in help_box.find_children("", "Button", true, false):
		help_texts.append(b.text)
	check.call("help describes boiling speedup", help_texts.any(func(e: String) -> bool: return e.contains("boiling water") and e.contains("gradually faster")))
	in_game = true
	is_host = true
	fire = Core.Campfire.new()
	fire.state = "cooking"
	fire.cook_left = Core.COOK_SECONDS
	fire.fire_left = 600.0
	var boil_starts: int = audio.boiling_start_count
	for i in 30:
		_sync_cooking_sound()
		_after_state_change()
		apply_state(state_dict())
	check.call("boiling starts once despite refresh sync", audio.boiling_active and audio.boiling_player.playing and audio.boiling_start_count == boil_starts + 1)
	check.call("boiling player at campfire", audio.boiling_player.global_position.distance_to(CAMP + Vector3(0.0, 0.7, 0.0)) < 0.01)
	var pitch_start: float = audio.boiling_player.pitch_scale
	fire.cook_left = Core.COOK_SECONDS * 0.5
	_sync_cooking_sound()
	var pitch_mid: float = audio.boiling_player.pitch_scale
	fire.cook_left = Core.COOK_SECONDS * 0.05
	_sync_cooking_sound()
	check.call("boiling pitch rises with progress", pitch_start < pitch_mid and pitch_mid < audio.boiling_player.pitch_scale)
	var prior_speech_for_boil := speech_enabled
	set_speech_enabled(false)
	stop_current_speech()
	check.call("speech off and K do not stop boiling", audio.boiling_active and audio.boiling_player.playing)
	set_speech_enabled(prior_speech_for_boil)
	# Cancel routes each stop the loop immediately.
	fire.empty_pot(inv)
	_sync_cooking_sound()
	check.call("boiling stops on empty pot", not audio.boiling_active and not audio.boiling_player.playing)
	fire.state = "cooking"
	fire.cook_left = 30.0
	_sync_cooking_sound()
	fire.remove_pot(inv)
	_sync_cooking_sound()
	check.call("boiling stops on remove pot", not audio.boiling_active and not audio.boiling_player.playing)
	fire.state = "cooking"
	fire.cook_left = 30.0
	fire.fire_left = 0.01
	_sync_cooking_sound()
	fire.tick(0.02, inv)
	_sync_cooking_sound()
	check.call("boiling stops when fire burns out", fire.state == "none" and not audio.boiling_active and not audio.boiling_player.playing)
	fire.state = "cooking"
	fire.cook_left = 30.0
	fire.fire_left = 600.0
	_sync_cooking_sound()
	show_menu()
	check.call("boiling stops on menu exit", not in_game and not audio.boiling_active and not audio.boiling_player.playing)
	in_game = true
	_sync_cooking_sound()
	return_to_menu("Disconnected from host.")
	check.call("boiling stops on disconnect return", not in_game and not audio.boiling_active and not audio.boiling_player.playing)
	print("BOIL rate_start=%.2f rate_mid=%.2f rate_near=%.2f pitch_start=%.2f pitch_mid=%.2f starts=%d stops=%d active=%s" % [rate_start, rate_mid, rate_near, pitch_start, pitch_mid, audio.boiling_start_count, audio.boiling_stop_count, str(audio.boiling_active)])
	# Identical periodic announcements are deduped inside cooldown.
	announcement_log.clear()
	last_announce_text = ""
	var prior_amount := announce_amount
	announce_amount = 2
	for i in 20:
		announce("Blocked.", 2)
	announce_amount = prior_amount
	check.call("identical announcements deduped", announcement_log.count("Blocked.") == 1)
	# No facing speech while a panel owns focus.
	faced_id = ""
	faced_announced_id = ""
	announcement_log.clear()
	show_panel(fire_panel)
	_update_faced()
	check.call("no facing speech with panel open", not announcement_log.any(func(e: String) -> bool: return e.begins_with("Facing")))
	hide_panels()
	in_game = false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	# Speech controls: persistent Speech: On/Off toggle vs temporary
	# Stop current speech (K). Off blocks every utterance (log/HUD still
	# record); K interrupts only, next announcement speaks if On.
	var prior_speech_enabled := speech_enabled
	set_speech_enabled(true)
	var option_labels: Array[String] = []
	for b in options_panel.find_children("", "Button", true, false):
		option_labels.append(b.text)
	check.call("options has speech on toggle", option_labels.has("Speech: On."))
	check.call("options has stop current speech K", option_labels.has("Stop current speech (K)."))
	check.call("options has no ambiguous stop speech", not option_labels.has("Stop speech."))
	var spoken_before := speech_spoken_count
	speak("LakeSong speech test. The clearing is ready.")
	check.call("test speech speaks when on", speech_spoken_count == spoken_before + 1)
	set_speech_enabled(false)
	check.call("speech off not spoken", speech_spoken_count == spoken_before + 1)
	check.call("speech off logged and shown", announcement_log.has("Speech off.") and announce_label.text == "Speech off.")
	check.call("speech toggle label off", speech_toggle_button.text == "Speech: Off.")
	spoken_before = speech_spoken_count
	speak("Menu item while off.")
	last_announce_text = ""
	announce("Event while off.", 0)
	speak("LakeSong speech test. The clearing is ready.")
	check.call("speech off blocks speak announce test", speech_spoken_count == spoken_before)
	check.call("speech off still logs visually", announcement_log.has("Menu item while off.") and announcement_log.has("Event while off."))
	# Persistence: saved Off reloads as Off.
	speech_enabled = true
	_load_settings()
	check.call("speech off persists reload", not speech_enabled and speech_toggle_button.text == "Speech: Off.")
	# K while Off: temporary stop only, setting stays Off, still silent.
	var k_event := InputEventKey.new()
	k_event.keycode = KEY_K
	k_event.pressed = true
	_input(k_event)
	check.call("K while off stays off", not speech_enabled and announce_label.text == "Current speech stopped.")
	spoken_before = speech_spoken_count
	speak("Still silent after K.")
	check.call("K while off does not re-enable", speech_spoken_count == spoken_before)
	# Turning On announces and restores speech.
	set_speech_enabled(true)
	check.call("speech on announced", last_spoken == "Speech on." and speech_toggle_button.text == "Speech: On.")
	# K while On: temporary only, next announcement speaks normally.
	_input(k_event)
	check.call("K while on keeps setting on", speech_enabled)
	spoken_before = speech_spoken_count
	speak("Next announcement after K.")
	check.call("next announcement speaks after K", speech_spoken_count == spoken_before + 1)
	print("SPEECHCTL spoken_count=%d enabled=%s log_tail=%s" % [speech_spoken_count, str(speech_enabled), str(announcement_log.slice(maxi(0, announcement_log.size() - 4)))])
	if speech_enabled != prior_speech_enabled:
		set_speech_enabled(prior_speech_enabled)
	else:
		_save_settings()
	# Voice setting persists.
	var prior_voice := speech_voice_id
	speech_voice_id = "selftest-voice"
	_save_settings()
	speech_voice_id = ""
	_load_settings()
	check.call("speech voice setting persists", speech_voice_id == "selftest-voice")
	speech_voice_id = prior_voice
	_save_settings()

	# Focus-loss regression: rapid Enter must never deselect a menu, and
	# null focus in any panel recovers by keyboard alone, no mouse.
	set_speech_enabled(true)
	var reset_lock := func() -> void:
		activation_lock_until_msec = 0
		last_activation_msec = Time.get_ticks_msec() - 1000
		last_activation_text = ""
	var burst := func() -> bool:
		# 20 rapid Enter activations on whatever entry has focus.
		for i in 20:
			var owner := get_viewport().gui_get_focus_owner()
			if owner is Button:
				(owner as Button).pressed.emit()
			elif _visible_panel() != null:
				return false
			else:
				break
			var p2 := _visible_panel()
			if p2 != null and not _focus_owner_valid(p2):
				return false
		return true
	var focus_text := func(panel: Control, text: String) -> bool:
		for e in _panel_entries(panel):
			if _entry_text(e).begins_with(text):
				return _focus_entry(panel, e, true)
		return false
	var owner_text := func() -> String:
		var owner := get_viewport().gui_get_focus_owner()
		return _entry_text(owner) if owner != null else ""
	var make_key := func(k: int) -> InputEventKey:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = true
		return e
	# Null-focus injection in every panel: any key recovers immediately
	# to the intended entry, and the per-frame guard recovers on its own.
	fire = Core.Campfire.new()
	_refresh_fire_panel()
	_refresh_inv_panel()
	announcement_log.assign(["Focus entry A.", "Focus entry B."])
	_refresh_log_panel()
	var null_panels := [
		[menu_panel, "Join Game."], [join_panel, "Cancel Join (Escape)."],
		[options_panel, "Speech rate."], [pause_panel, "Resume (Escape)."],
		[fire_panel, "Close campfire menu (Escape)."], [inv_panel, "Close inventory (Escape)."],
		[chat_panel, "Chat message."], [help_panel, "Close help (H or Escape)."],
		[gps_panel, "GPS: Camp."], [log_panel, "Close announcement log (Escape)."],
	]
	var null_key_ok := true
	var null_frame_ok := true
	for spec in null_panels:
		var panel: Control = spec[0]
		var wanted: String = spec[1]
		in_game = panel != menu_panel and panel != join_panel and panel != options_panel
		reset_lock.call()
		show_panel(panel)
		if not focus_text.call(panel, wanted):
			null_key_ok = false
			continue
		get_viewport().gui_release_focus()
		if get_viewport().gui_get_focus_owner() != null:
			null_key_ok = false
		_input(make_key.call(KEY_DOWN))
		if not _focus_owner_valid(panel) or owner_text.call() != wanted:
			null_key_ok = false
			print("FAILDETAIL null-key panel=", panel.name, " owner=", owner_text.call(), " wanted=", wanted)
		get_viewport().gui_release_focus()
		await get_tree().process_frame
		await get_tree().process_frame
		if not _focus_owner_valid(panel) or owner_text.call() != wanted:
			null_frame_ok = false
			print("FAILDETAIL null-frame panel=", panel.name, " owner=", owner_text.call(), " wanted=", wanted)
	check.call("null focus any-key recovery every panel", null_key_ok)
	check.call("null focus guard recovery every panel", null_frame_ok)
	# Initial menu focus guaranteed even from no panel + null focus.
	in_game = false
	hide_panels()
	get_viewport().gui_release_focus()
	_focus_guard()
	check.call("menu focus guaranteed from null", menu_panel.visible and owner_text.call() == "New Game.")
	# Enter recovery press does not also activate; next Enter works.
	reset_lock.call()
	focus_text.call(menu_panel, "Join Game.")
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_ENTER))
	check.call("enter recovers focus without activating", menu_panel.visible and owner_text.call() == "Join Game.")
	reset_lock.call()
	Input.parse_input_event(make_key.call(KEY_ENTER))
	var enter_release := InputEventKey.new()
	enter_release.keycode = KEY_ENTER
	enter_release.pressed = false
	Input.parse_input_event(enter_release)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("enter activates after recovery", join_panel.visible and owner_text.call() == "Join with PIN.")
	# H recovers/opens help from menu; Escape returns to menu focused.
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape returns from join focused", menu_panel.visible and owner_text.call() == "Join Game.")
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_H))
	check.call("H recovers and opens help", help_panel.visible and _focus_owner_valid(help_panel))
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape from help returns menu focused", menu_panel.visible and _focus_owner_valid(menu_panel))
	# Real arrow dispatch moves one step; arrow from null focus recovers.
	reset_lock.call()
	show_menu()
	Input.parse_input_event(make_key.call(KEY_DOWN))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("arrow moves menu focus one step", owner_text.call() == "Join Game.")
	get_viewport().gui_release_focus()
	Input.parse_input_event(make_key.call(KEY_DOWN))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("arrow from null focus recovers in menu", menu_panel.visible and _focus_owner_valid(menu_panel))
	# Rapid Enter bursts: menu transition, join cancel, options toggle.
	var amount_before := announce_amount
	reset_lock.call()
	show_menu()
	focus_text.call(menu_panel, "Options.")
	check.call("rapid enter menu to options focus kept", burst.call() and options_panel.visible and owner_text.call() == "Announcement amount." and announce_amount == amount_before)
	reset_lock.call()
	check.call("rapid enter options toggle once", burst.call() and options_panel.visible and announce_amount == (amount_before + 1) % 3 and _focus_owner_valid(options_panel))
	announce_amount = amount_before
	_apply_settings()
	reset_lock.call()
	show_panel(join_panel)
	focus_text.call(join_panel, "Cancel Join (Escape).")
	check.call("rapid enter join cancel focus kept", burst.call() and menu_panel.visible and owner_text.call() == "Join Game.")
	# Inventory crafting rebuild burst: exactly one craft, focus kept
	# on the replacement entry even after dying buttons are freed.
	in_game = true
	inv = Core.Inventory.new()
	inv.add("stone")
	inv.add("dry_grass")
	_refresh_inv_panel()
	reset_lock.call()
	show_panel(inv_panel)
	focus_text.call(inv_panel, "Craft firestarter.")
	check.call("rapid enter craft once focus kept", burst.call() and inv.count("firestarter") == 1 and owner_text.call().begins_with("Craft firestarter."))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("craft focus survives dying free", inv_panel.visible and _focus_owner_valid(inv_panel) and owner_text.call().begins_with("Craft firestarter."))
	# Campfire rebuild bursts: build does not chain into light, light
	# does not chain into place pot.
	inv = Core.Inventory.new()
	inv.add("dry_grass")
	inv.add("firewood", 2)
	inv.add("firestarter")
	fire = Core.Campfire.new()
	_refresh_fire_panel()
	reset_lock.call()
	show_panel(fire_panel)
	focus_text.call(fire_panel, "Build campfire.")
	check.call("rapid enter build once no chain light", burst.call() and fire.state == "built" and owner_text.call() == "Light with firestarter.")
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("build focus survives dying free", fire_panel.visible and _focus_owner_valid(fire_panel) and owner_text.call() == "Light with firestarter.")
	reset_lock.call()
	check.call("rapid enter light once no chain pot", burst.call() and fire.state == "lit" and owner_text.call() == "Place pot on campfire.")
	# Help/GPS/log bursts keep focus; clear log exactly once.
	reset_lock.call()
	show_panel(help_panel)
	focus_text.call(help_panel, "Movement:")
	check.call("rapid enter help focus kept", burst.call() and help_panel.visible and owner_text.call().begins_with("Movement:"))
	reset_lock.call()
	show_panel(gps_panel)
	focus_text.call(gps_panel, "GPS: Camp.")
	check.call("rapid enter gps focus kept", burst.call() and gps_panel.visible and owner_text.call() == "GPS: Camp.")
	announcement_log.assign(["Focus entry A.", "Focus entry B."])
	_refresh_log_panel()
	reset_lock.call()
	show_panel(log_panel)
	focus_text.call(log_panel, "Clear log.")
	check.call("rapid enter clear log once focus kept", burst.call() and announcement_log.count("Announcement log cleared.") == 1 and owner_text.call() == "Clear log.")
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("clear log focus survives dying free", log_panel.visible and _focus_owner_valid(log_panel) and owner_text.call() == "Clear log.")
	# Pause Resume burst closes once; rapid Enter/Escape do not reopen
	# chat/pause; deliberate Enter/Escape after the lock work.
	reset_lock.call()
	show_panel(pause_panel)
	focus_text.call(pause_panel, "Resume (Escape).")
	check.call("rapid enter resume closes once", burst.call() and not any_panel_open())
	_unhandled_input(make_key.call(KEY_ENTER))
	check.call("rapid enter after resume no chat", not chat_panel.visible)
	reset_lock.call()
	_unhandled_input(make_key.call(KEY_ENTER))
	check.call("enter opens chat focused", chat_panel.visible and owner_text.call() == "Chat message.")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes chat", not any_panel_open())
	_unhandled_input(make_key.call(KEY_ESCAPE))
	check.call("rapid escape after close no pause", not pause_panel.visible)
	reset_lock.call()
	_unhandled_input(make_key.call(KEY_ESCAPE))
	check.call("escape opens pause focused", pause_panel.visible and owner_text.call() == "Resume (Escape).")

	# Key-scope matrix: Escape only closes the open menu one level, or
	# opens the Save/Exit pause menu in game with no menu open. H only
	# toggles help (typing H in text fields). No other side effects.
	reset_lock.call()
	in_game = false
	show_menu()
	focus_text.call(menu_panel, "Join Game.")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape at main menu is no-op focus kept", menu_panel.visible and owner_text.call() == "Join Game.")
	_input(make_key.call(KEY_H))
	check.call("H opens help from main menu", help_panel.visible)
	_input(make_key.call(KEY_H))
	check.call("H closes help returns prior entry", menu_panel.visible and owner_text.call() == "Join Game.")
	# Options one level: menu -> options -> Escape -> menu entry.
	reset_lock.call()
	focus_text.call(menu_panel, "Options.")
	_open_options(menu_panel)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes options to menu entry", menu_panel.visible and owner_text.call() == "Options.")
	# Join: H opens help over join, Escape returns to join entry;
	# H in PIN field types instead of opening help; Escape cancels.
	reset_lock.call()
	show_panel(join_panel)
	focus_text.call(join_panel, "Cancel Join (Escape).")
	_input(make_key.call(KEY_H))
	check.call("H opens help from join", help_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes help back to join entry", join_panel.visible and owner_text.call() == "Cancel Join (Escape).")
	_focus_entry(join_panel, pin_input, true)
	_input(make_key.call(KEY_H))
	check.call("H in PIN field does not open help", join_panel.visible and not help_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape in PIN field cancels join", menu_panel.visible and owner_text.call() == "Join Game.")
	# In-game panels: Escape closes each; H opens help and returns.
	in_game = true
	_refresh_fire_panel()
	_refresh_inv_panel()
	announcement_log.assign(["Key entry."])
	_refresh_log_panel()
	var esc_panels := [
		[inv_panel, "Close inventory (Escape)."], [fire_panel, "Close campfire menu (Escape)."],
		[gps_panel, "Close GPS (Escape)."], [log_panel, "Close announcement log (Escape)."],
		[chat_panel, "Close chat (Escape)."], [pause_panel, "Resume (Escape)."],
	]
	var esc_close_ok := true
	var h_return_ok := true
	for spec in esc_panels:
		var panel2: Control = spec[0]
		var wanted2: String = spec[1]
		reset_lock.call()
		show_panel(panel2)
		focus_text.call(panel2, wanted2)
		if panel2 == chat_panel:
			_focus_entry(chat_panel, chat_input, true)
			_input(make_key.call(KEY_H))
			if help_panel.visible or not chat_panel.visible:
				h_return_ok = false
			focus_text.call(chat_panel, wanted2)
		else:
			_input(make_key.call(KEY_H))
			if not help_panel.visible:
				h_return_ok = false
			_input(make_key.call(KEY_H))
			if not panel2.visible or owner_text.call() != wanted2:
				h_return_ok = false
				print("FAILDETAIL H return panel=", panel2.name, " owner=", owner_text.call())
		_input(make_key.call(KEY_ESCAPE))
		if any_panel_open():
			esc_close_ok = false
			print("FAILDETAIL escape close panel=", panel2.name)
	check.call("escape closes every in-game panel one level", esc_close_ok)
	check.call("H toggles help returning to prior panel entry", h_return_ok)
	# Pause from pause-options: Escape returns to pause, not game/menu.
	reset_lock.call()
	show_panel(pause_panel)
	focus_text.call(pause_panel, "Options.")
	_open_options(pause_panel)
	check.call("options back label names pause destination", options_back_button.text == "Back to pause menu (Escape).")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes options back to pause entry", pause_panel.visible and owner_text.call() == "Options.")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes pause resumes game", not any_panel_open())
	# In game, no menu: Escape opens pause with Save and Exit entries.
	reset_lock.call()
	_unhandled_input(make_key.call(KEY_ESCAPE))
	var pause_labels: Array[String] = []
	for e in _panel_entries(pause_panel):
		pause_labels.append(_entry_text(e))
	check.call("escape in game opens save exit pause focused", pause_panel.visible and owner_text.call() == "Resume (Escape)." and pause_labels.has("Save game.") and pause_labels.has("Save and exit to menu."))
	_input(make_key.call(KEY_H))
	check.call("H opens help from pause", help_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes help back to pause", pause_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	# In game, no menu: H opens help only; Escape closes help to game.
	reset_lock.call()
	_unhandled_input(make_key.call(KEY_H))
	check.call("H opens help in game no panel", help_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape closes help to game no pause", not any_panel_open())
	# Focus-lost recovery adds no side effect beyond the key's purpose.
	in_game = false
	show_menu()
	focus_text.call(menu_panel, "Join Game.")
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape focus recovery main menu no-op", menu_panel.visible and _focus_owner_valid(menu_panel))
	in_game = true
	show_panel(inv_panel)
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_H))
	check.call("H focus recovery opens help only", help_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape after H recovery returns inventory", inv_panel.visible and _focus_owner_valid(inv_panel))
	_input(make_key.call(KEY_ESCAPE))
	# Keybind-labelled buttons state their key; ambiguous labels absent.
	var all_labels: Array[String] = []
	for panel3 in all_panels():
		for e in panel3.find_children("", "Button", true, false):
			if not _is_dying(e):
				all_labels.append(_entry_text(e))
	check.call("keybind buttons label their keys", all_labels.has("Help (H).") and all_labels.has("Cancel Join (Escape).") and all_labels.has("Resume (Escape).") and all_labels.has("Close help (H or Escape).") and all_labels.has("Stop current speech (K)."))
	check.call("ambiguous exit back close labels absent", not all_labels.has("Exit.") and not all_labels.has("Back.") and not all_labels.has("Close."))
	# Help list matches actual bindings: every bound key is named with
	# its one purpose; documented duplicate pairs are Q/Left, E/Right,
	# N/Tab sonar, Enter/Space activate.
	var help_all := " ".join(help_texts)
	var key_tokens := ["W, A, S, D", "Q and E", "Left and Right", "Up and Down", "Space key", "F key", "N key or Tab", "G key", "M key", "J key", "L key", "K key", "I key", "T key", "C key", "P key", "B key", "R key", "X key", "V key", "Enter key", "Escape key", "H key"]
	var help_keys_ok := true
	for token in key_tokens:
		if not help_all.contains(token):
			help_keys_ok = false
			print("FAILDETAIL help missing key token ", token)
	check.call("help list names every bound key", help_keys_ok)
	print("KEYSCOPE pause_labels=%s" % str(pause_labels))
	# ---- Collision: rocks and all solids, depenetration, gather stress.
	# Regression: player got stuck clipping in the rocks. Old code used
	# a point player with a 0.75 blocked radius and no escape once
	# inside that radius; every move staying inside was refused.
	removed_ids.clear()
	placed.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	_refresh_placed_visuals()
	in_game = true
	hide_panels()
	var stones: Array = []
	var trees: Array = []
	var bushes: Array = []
	for it in interactables:
		if it["kind"] == "stone":
			stones.append(it)
		elif it["kind"] == "tree":
			trees.append(it)
		elif it["kind"] == "berries":
			bushes.append(it)
	check.call("collision world has stones trees bushes", stones.size() == 8 and trees.size() > 10 and bushes.size() > 0)
	var approach_ok := 0
	var approach_total := 0
	for it in stones:
		var c: Vector3 = it["pos"]
		for ai in 8:
			for chunk in [0.07, 0.21, 0.7]:
				var dir := Vector2(cos(TAU * ai / 8.0), sin(TAU * ai / 8.0))
				player_pos = Vector3(c.x + dir.x * 2.4, 0.0, c.z + dir.y * 2.4)
				player_pos.y = ground_top(player_pos.x, player_pos.z)
				_depenetrate()
				var travelled := 0.0
				while travelled < 3.2:
					_try_move(Vector3(-dir.x, 0, -dir.y) * chunk)
					player_pos.y = ground_top(player_pos.x, player_pos.z)
					_depenetrate()  # as _process does every frame
					travelled += chunk
				approach_total += 1
				var free_now := _overlapping_solid(player_pos).is_empty()
				var before_escape := player_pos
				# Escape route must exist in some direction (turning is
				# always available); reverse alone may face a step down
				# taken on the way in.
				var escaped := false
				for ei in 8:
					player_pos = before_escape
					var edir := Vector2(cos(TAU * ei / 8.0), sin(TAU * ei / 8.0))
					_try_move(Vector3(edir.x, 0, edir.y) * 1.6)
					player_pos.y = ground_top(player_pos.x, player_pos.z)
					_depenetrate()
					if _overlapping_solid(player_pos).is_empty() and player_pos.distance_to(before_escape) > 0.5:
						escaped = true
						break
				if free_now and escaped:
					approach_ok += 1
				else:
					print("APPROACHFAIL id=%s angle=%d chunk=%.2f free=%s overlap=%s pos=%s" % [it["id"], ai, chunk, str(free_now), str(_overlapping_solid(before_escape).get("label", "")), str(before_escape)])
	check.call("rock approaches all angles speeds no clip escape", approach_ok == approach_total and approach_total == stones.size() * 24)
	print("COLLISION rock_approaches=%d/%d" % [approach_ok, approach_total])
	# Diagonal jump/land onto and beside every rock.
	var jump_ok := 0
	for it in stones:
		var c2: Vector3 = it["pos"]
		var dir2 := Vector2(0.7071, 0.7071)
		player_pos = Vector3(c2.x + dir2.x * 2.0, 0.0, c2.z + dir2.y * 2.0)
		player_pos.y = ground_top(player_pos.x, player_pos.z)
		_depenetrate()
		vel_y = 4.6
		for step_i in 90:
			_try_move(Vector3(-dir2.x, 0, -dir2.y) * 0.07)
			vel_y = maxf(vel_y - 14.0 * 0.016, -18.0)
			player_pos.y += vel_y * 0.016
			var support := ground_top(player_pos.x, player_pos.z)
			if player_pos.y <= support:
				player_pos.y = support
				vel_y = 0.0
		if _overlapping_solid(player_pos).is_empty():
			_try_move(Vector3(dir2.x, 0, dir2.y) * 1.6)
			player_pos.y = ground_top(player_pos.x, player_pos.z)
			if _overlapping_solid(player_pos).is_empty():
				jump_ok += 1
	check.call("jump land on near rocks no trap", jump_ok == stones.size())
	# Non-steppable solids: trunk, bush, campfire cannot be entered;
	# diagonal pressure slides instead of wedging.
	var solid_ok := 0
	var solid_targets: Array = []
	if trees.size() > 0:
		solid_targets.append(trees[0]["pos"])
	if bushes.size() > 0:
		solid_targets.append(bushes[0]["pos"])
	solid_targets.append(CAMP + Vector3(0, 0.6, 0))
	for target in solid_targets:
		player_pos = Vector3(target.x + 2.2, 0.0, target.z + 0.6)
		player_pos.y = ground_top(player_pos.x, player_pos.z)
		_depenetrate()
		for i in 40:
			_try_move(Vector3(-0.07, 0, -0.02))
			player_pos.y = ground_top(player_pos.x, player_pos.z)
		var dist_c := Vector2(player_pos.x - target.x, player_pos.z - target.z).length()
		if _overlapping_solid(player_pos).is_empty() and dist_c > 0.55:
			var slide_before := player_pos
			_try_move(Vector3(0, 0, 0.8))
			if player_pos.distance_to(slide_before) > 0.2:
				solid_ok += 1
	check.call("tree bush campfire solid with slide escape", solid_ok == solid_targets.size())
	# Forced overlap recovery for each solid type, spoken once.
	var depen_before := depenetration_count
	var rock0: Vector3 = stones[0]["pos"]
	player_pos = Vector3(rock0.x, ground_top(rock0.x, rock0.z) - 0.9, rock0.z)
	check.call("forced overlap inside rock detected", not _overlapping_solid(player_pos).is_empty())
	check.call("depenetrate from rock spoken", _depenetrate() and _overlapping_solid(player_pos).is_empty() and last_spoken.begins_with("Moved clear of the stone outcrop"))
	player_pos = Vector3(CAMP.x, 0.5, CAMP.z)
	check.call("depenetrate from campfire", _depenetrate() and _overlapping_solid(player_pos).is_empty())
	placed["0,1,0"] = "plank_block"
	_refresh_placed_visuals()
	player_pos = Vector3(0, 0.5, 0)
	check.call("depenetrate from placed block", _depenetrate() and _overlapping_solid(player_pos).is_empty() and player_pos.distance_to(Vector3(0, 0.5, 0)) < 4.0)
	placed.clear()
	_refresh_placed_visuals()
	check.call("depenetration count advanced", depenetration_count >= depen_before + 3)
	# Block placed onto the player by state sync recovers at once.
	player_pos = Vector3(0, 0.5, 0)
	var sync_state := state_dict()
	sync_state["placed"] = {"0,1,0": "stone_block"}
	apply_state(sync_state)
	check.call("sync placed block onto player depenetrates", _overlapping_solid(player_pos).is_empty())
	placed.clear()
	_refresh_placed_visuals()
	# Placing a block inside a rock is refused, inventory kept.
	inv = Core.Inventory.new()
	inv.add("plank_block")
	var rock_key := "%d,%d,%d" % [int(round(rock0.x)), int(round(rock0.y)), int(round(rock0.z))]
	apply_action("place_block", {"key": rock_key, "kind": "plank_block"}, my_id)
	check.call("place block inside rock refused kept", inv.count("plank_block") == 1 and last_spoken.contains("occupied"))
	# Save inside a rock, load, enter: recovered near the rock.
	player_pos = Vector3(rock0.x, ground_top(rock0.x, rock0.z) - 0.9, rock0.z)
	_save_game()
	player_pos = Vector3(-5.0, 0.5, 4.0)
	_load_save()
	_enter_game()
	check.call("save load inside rock recovers", _overlapping_solid(player_pos).is_empty() and Vector2(player_pos.x - rock0.x, player_pos.z - rock0.z).length() < 4.0)
	# Gather stress: every node repeatedly and rapidly, last node,
	# stuck-overlap then gather firewood, crash log evidence.
	removed_ids.clear()
	placed.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	inv = Core.Inventory.new()
	var gather_ids: Array = []
	for it in interactables:
		gather_ids.append(it["id"])
	for gid in gather_ids:
		for rep_i in 5:
			apply_action("gather", {"id": gid}, my_id)
	check.call("gather every node repeatedly bounded", inv.count("firewood") <= trees.size() * 6 and announcement_log.size() <= LOG_MAX and crash_log_lines.size() <= 40)
	var tree_id := str(trees[0]["id"])
	var wood_before := inv.count("firewood")
	apply_action("gather", {"id": tree_id}, my_id)
	check.call("gather used-up tree refused no dup", inv.count("firewood") == wood_before and last_spoken.contains("already been gathered"))
	removed_ids.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	for it in interactables:
		if it["id"] == tree_id:
			it["amount"] = 1
	inv = Core.Inventory.new()
	apply_action("gather", {"id": tree_id}, my_id)
	check.call("gather last tree node removes it", removed_ids.has(tree_id) and inv.count("firewood") == 2)
	var removed_node_null := true
	for it in interactables:
		if it["id"] == tree_id and it["node"] != null:
			removed_node_null = false
	check.call("gathered node visual cleared", removed_node_null)
	# Overlap in a rock, recover, then gather firewood by F interact.
	player_pos = Vector3(rock0.x, ground_top(rock0.x, rock0.z) - 0.9, rock0.z)
	_depenetrate()
	removed_ids.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	var tree_pos: Vector3 = trees[0]["pos"]
	for it in interactables:
		if it["id"] != tree_id:
			removed_ids[it["id"]] = true
	_refresh_interactable_visuals()
	player_pos = Vector3(tree_pos.x + 1.2, ground_top(tree_pos.x + 1.2, tree_pos.z), tree_pos.z)
	_depenetrate()
	inv = Core.Inventory.new()
	for rep_i in 30:
		interact()
	check.call("rapid F gather firewood bounded no crash", inv.count("firewood") == 6 and faced_id == "")
	removed_ids.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	var crash_text := ""
	if FileAccess.file_exists(CRASH_LOG_PATH):
		var cf := FileAccess.open(CRASH_LOG_PATH, FileAccess.READ)
		if cf:
			crash_text = cf.get_as_text()
	check.call("crash log flushed gather no pin chat", crash_text.contains("action gather") and crash_text.contains("clean_exit=false") and not crash_text.contains("LAN PIN"))
	# Soak: movement, gather, menu cycles; no overlap, capped logs.
	var rng_soak := RandomNumberGenerator.new()
	rng_soak.seed = 99
	player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
	for i in 2000:
		var a := rng_soak.randf_range(0.0, TAU)
		_try_move(Vector3(cos(a), 0, sin(a)) * rng_soak.randf_range(0.05, 0.8))
		player_pos.y = ground_top(player_pos.x, player_pos.z)
		_depenetrate()
		if i % 200 == 0:
			apply_action("gather", {"id": gather_ids[i % gather_ids.size()]}, my_id)
			show_panel(inv_panel)
			hide_panels()
	check.call("soak movement gather menu no overlap capped", _overlapping_solid(player_pos).is_empty() and announcement_log.size() <= LOG_MAX and crash_log_lines.size() <= 40)
	print("COLLISION depenetrations=%d soak_pos=%s orphans=%d" % [depenetration_count, str(player_pos), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))])

	# ---- Custom keybinds + profiles (separate nodes/scripts).
	# Snapshot device settings/profiles first; restore byte-for-byte
	# after, so self-test never destroys player settings or profiles.
	var kb_settings_snapshot := ""
	var kb_settings_existed := FileAccess.file_exists(SETTINGS_PATH)
	if kb_settings_existed:
		var sf := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if sf:
			kb_settings_snapshot = sf.get_as_text()
	var kb_profiles_snapshot := ""
	var kb_profiles_existed := FileAccess.file_exists(keybind_settings.PROFILES_PATH)
	if kb_profiles_existed:
		var pf := FileAccess.open(keybind_settings.PROFILES_PATH, FileAccess.READ)
		if pf:
			kb_profiles_snapshot = pf.get_as_text()
	keybind_settings.reset_to_defaults()
	_refresh_keybind_labels()
	check.call("keybind settings separate node script", has_node("KeybindSettings") and get_node("KeybindSettings").get_script().resource_path == "res://scripts/settings/keybind_settings.gd")
	check.call("keybind panel separate scene node script", keybind_panel.name == "KeybindSettingsPanel" and keybind_panel.get_script().resource_path == "res://scripts/menus/keybind_settings_panel.gd" and keybind_panel.scene_file_path == "res://scenes/menus/keybind_settings_panel.tscn")
	check.call("keybind defaults", _bound_key("move_forward") == KEY_W and _bound_key("help") == KEY_H and _bound_key("stop_speech") == KEY_K and _bound_key("chat") == KEY_ENTER and _bound_key("jump") == KEY_SPACE)
	var kb_option_labels: Array[String] = []
	for b in options_panel.find_children("", "Button", true, false):
		if not _is_dying(b):
			kb_option_labels.append(b.text)
	check.call("options has keybind settings", kb_option_labels.has("Keybind settings."))
	show_panel(options_panel)
	focus_text.call(options_panel, "Keybind settings.")
	reset_lock.call()
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("keybind panel opens focused first action", keybind_panel.visible and owner_text.call() == "Move forward: W.")
	var kb_labels: Array[String] = []
	for b in keybind_panel.find_children("", "Button", true, false):
		if not _is_dying(b):
			kb_labels.append(b.text)
	check.call("keybind panel lists actions save reset back", kb_labels.has("Interact and gather: F.") and kb_labels.has("Save keybind settings.") and kb_labels.has("Reset keybinds to defaults.") and kb_labels.has("Back to options (Escape)."))
	# Capture + assign unused key; focus stays on same entry.
	focus_text.call(keybind_panel, "Interact and gather: F.")
	reset_lock.call()
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("keybind capture prompt spoken", keybind_panel.capture_action == "interact" and last_spoken == "Press a key for Interact and gather. Escape cancels.")
	_input(make_key.call(KEY_U))
	check.call("keybind capture assigns and refocuses entry", _bound_key("interact") == KEY_U and keybind_panel.capture_action == "" and owner_text.call() == "Interact and gather: U." and last_spoken.contains("Interact and gather is now U"))
	# Actual dispatch uses new key, old key no longer interacts.
	in_game = true
	hide_panels()
	player_pos = Vector3(-16.0, ground_top(-16.0, 16.0), 16.0)
	last_spoken = ""
	_unhandled_input(make_key.call(KEY_F))
	check.call("old interact key no longer dispatches", last_spoken == "")
	_unhandled_input(make_key.call(KEY_U))
	check.call("new interact key dispatches", last_spoken.begins_with("Nothing within reach."))
	# Held-key polling mapping: bound key is the polled key.
	check.call("movement polling mapping uses binding", _action_for_key(_bound_key("move_forward")) == "move_forward" and _bound_key("move_forward") == KEY_W)
	# Conflict swaps, no action unbound.
	show_panel(keybind_panel)
	keybind_panel.refresh("Interact and gather: U.")
	focus_text.call(keybind_panel, "Interact and gather: U.")
	reset_lock.call()
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	_input(make_key.call(KEY_G))
	check.call("keybind conflict swaps bindings", _bound_key("interact") == KEY_G and _bound_key("gps") == KEY_U and last_spoken.contains("Bindings swapped"))
	# Reserved keys refused with reason; Escape cancels capture only.
	focus_text.call(keybind_panel, "Interact and gather: G.")
	reset_lock.call()
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	_input(make_key.call(KEY_TAB))
	check.call("reserved tab refused binding kept panel open", _bound_key("interact") == KEY_G and keybind_panel.visible and last_spoken.contains("Tab is reserved"))
	reset_lock.call()
	focus_text.call(keybind_panel, "Interact and gather: G.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape cancels capture not panel", keybind_panel.visible and keybind_panel.capture_action == "" and _bound_key("interact") == KEY_G and last_spoken.contains("cancelled"))
	# Help/labels reflect custom help key, then restore via profile flow.
	var help_assign: Dictionary = keybind_settings.assign("help", KEY_Y)
	_refresh_keybind_labels()
	check.call("custom help key in labels and help", bool(help_assign["ok"]) and help_menu_button.text == "Help (Y)." and "Help: Y key" in " ".join(help_box.find_children("", "Button", true, false).map(func(b: Variant) -> String: return b.text)))
	show_panel(keybind_panel)
	keybind_panel.refresh()
	# Profiles: empty name refused, save, change, load, overwrite, delete.
	keybind_panel.profile_input.text = "   "
	var empty_save: Dictionary = keybind_settings.save_profile(keybind_panel.profile_input.text)
	check.call("empty profile name refused", not bool(empty_save["ok"]))
	keybind_panel.profile_input.text = "Selftest Profile"
	keybind_panel.refresh("Save keybind settings.")
	reset_lock.call()
	focus_text.call(keybind_panel, "Save keybind settings.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("profile saved listed", keybind_settings.profile_names().has("Selftest Profile") and last_spoken.contains("saved"))
	keybind_settings.assign("interact", KEY_U)
	_refresh_keybind_labels()
	keybind_panel.refresh("Load profile: Selftest Profile.")
	reset_lock.call()
	focus_text.call(keybind_panel, "Load profile: Selftest Profile.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("profile load applies bindings", _bound_key("interact") == KEY_G and _bound_key("help") == KEY_Y and last_spoken.contains("loaded"))
	keybind_settings.assign("interact", KEY_U)
	var overwrite: Dictionary = keybind_settings.save_profile("Selftest Profile")
	keybind_settings.assign("interact", KEY_G)
	var reload_profile: Dictionary = keybind_settings.load_profile("Selftest Profile")
	check.call("profile overwrite reloads new bindings", bool(overwrite["ok"]) and bool(reload_profile["ok"]) and _bound_key("interact") == KEY_U)
	# Persistence reload from settings cfg.
	keybind_settings.bindings = keybind_settings.default_bindings()
	keybind_settings.load_bindings()
	check.call("keybind persistence reload", _bound_key("interact") == KEY_U and _bound_key("help") == KEY_Y)
	# Invalid saved data sanitizes safely.
	var sanitized: Dictionary = keybind_settings.sanitize({"help": KEY_ESCAPE, "interact": KEY_W, "move_forward": KEY_W, "gps": 999999})
	check.call("invalid duplicate reserved bindings sanitize", int(sanitized["help"]) == KEY_H and int(sanitized["move_forward"]) == KEY_W and int(sanitized["interact"]) != KEY_W and int(sanitized["gps"]) == KEY_G)
	# Reset defaults keeps profiles; delete removes only that profile.
	keybind_panel.refresh("Reset keybinds to defaults.")
	reset_lock.call()
	focus_text.call(keybind_panel, "Reset keybinds to defaults.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("reset defaults keeps profiles", _bound_key("help") == KEY_H and _bound_key("interact") == KEY_F and keybind_settings.profile_names().has("Selftest Profile"))
	keybind_panel.refresh("Delete profile: Selftest Profile.")
	reset_lock.call()
	focus_text.call(keybind_panel, "Delete profile: Selftest Profile.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("profile deleted", not keybind_settings.profile_names().has("Selftest Profile") and last_spoken.contains("deleted"))
	# Focus recovery + rapid Enter in keybind panel; Escape to Options.
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_DOWN))
	check.call("keybind panel null focus recovers by key", keybind_panel.visible and _focus_owner_valid(keybind_panel))
	reset_lock.call()
	check.call("rapid enter keybind panel focus kept", burst.call() and _visible_panel() != null and _focus_owner_valid(_visible_panel()))
	_open_keybinds()
	keybind_panel.refresh("Move forward: W.")
	focus_text.call(keybind_panel, "Move forward: W.")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape keybind panel returns options entry", options_panel.visible and owner_text.call() == "Keybind settings.")
	# Restore device settings/profiles byte-for-byte.
	if kb_settings_existed:
		var rf := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
		if rf:
			rf.store_string(kb_settings_snapshot)
			rf.flush()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS_PATH))
	if kb_profiles_existed:
		var rpf := FileAccess.open(keybind_settings.PROFILES_PATH, FileAccess.WRITE)
		if rpf:
			rpf.store_string(kb_profiles_snapshot)
			rpf.flush()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(keybind_settings.PROFILES_PATH))
	keybind_settings.load_bindings()
	_load_settings()
	_refresh_keybind_labels()
	in_game = false
	show_menu()
	print("KEYBINDS actions=%d profiles_restored=%s help=%s interact=%s" % [keybind_settings.ACTIONS.size(), str(FileAccess.file_exists(keybind_settings.PROFILES_PATH) == kb_profiles_existed), _key_name(_bound_key("help")), _key_name(_bound_key("interact"))])

	print("FOCUSGUARD recoveries=%d owner=%s panel_visible=%s" % [focus_guard_recoveries, owner_text.call(), str(_visible_panel() != null)])
	if speech_enabled != prior_speech_enabled:
		set_speech_enabled(prior_speech_enabled)
	in_game = false
	show_menu()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

	print("SELFTEST RESULT: %d passed, %d failed" % [counts[0], counts[1]])
	_quit_clean(0 if counts[1] == 0 else 1)


# ---------------------------------------------------------------- leak test
func _leak_sample(tag: String) -> void:
	var rss_kb := -1
	if FileAccess.file_exists("/proc/self/status"):
		var f := FileAccess.open("/proc/self/status", FileAccess.READ)
		if f:
			for line in f.get_as_text().split("\n"):
				if line.begins_with("VmRSS:"):
					rss_kb = int(line.split(" ", false)[1])
	print("LEAKTEST %s rss_kb=%d objects=%d resources=%d nodes=%d orphans=%d static_mem=%d video_mem=%d log=%d chat_chars=%d boiling_active=%s boiling_starts=%d boiling_stops=%d audio_children=%d" % [
		tag, rss_kb,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
		announcement_log.size(),
		chat_log.get_parsed_text().length() if chat_log else 0,
		str(audio.boiling_active), audio.boiling_start_count,
		audio.boiling_stop_count, audio.get_child_count()])


func _run_leaktest() -> void:
	# Standing pre-delivery check: repeated routes must not grow RAM,
	# object, resource, node, or orphan counts without bound.
	start_host(true)
	await get_tree().process_frame
	await get_tree().process_frame
	_leak_sample("baseline")
	for cycle in 3:
		for i in 100:
			_refresh_inv_panel()
			show_panel(inv_panel)
			_refresh_fire_panel()
			show_panel(fire_panel)
			_refresh_log_panel()
			show_panel(log_panel)
			show_panel(help_panel)
			show_panel(gps_panel)
			hide_panels()
			show_panel(join_panel)
			cancel_join()
			speak("Leak test announcement %d." % i)
			scan_surroundings()
			status_readout()
			audio.play("ui_move")
			yaw += 0.05
			_process(0.016)
		await get_tree().process_frame
		await get_tree().process_frame
		_leak_sample("panels_menu_speech_%d" % cycle)
	for cycle in 3:
		for i in 50:
			_after_state_change()
			apply_state(state_dict())
		await get_tree().process_frame
		await get_tree().process_frame
		_leak_sample("state_rebuild_%d" % cycle)
	in_game = true  # join-cancel cycles above returned to menu
	hide_panels()
	for cycle in 3:
		for i in 20:
			inv = Core.Inventory.new()
			inv.add("dry_grass")
			inv.add("firewood", 2)
			inv.add("firestarter")
			inv.add("pot")
			inv.add("puffball", 2)
			inv.add("water")
			fire = Core.Campfire.new()
			fire.build(inv)
			fire.light(inv, "firestarter")
			fire.place_pot(inv)
			fire.add_puffball(inv)
			fire.add_puffball(inv)
			fire.add_water(inv)
			fire.start_cooking()
			for j in 10:
				_sync_cooking_sound()
				apply_state(state_dict())
			fire.cook_left = Core.COOK_SECONDS * 0.25
			_sync_cooking_sound()
			fire.tick(Core.COOK_SECONDS + 1.0, inv)
			_sync_cooking_sound()
			_after_state_change()
			chat_rpc("Leak test chat %d" % i, 1)
		await get_tree().process_frame
		await get_tree().process_frame
		_leak_sample("cooking_chat_%d" % cycle)
	# Gather/movement soak: every node repeatedly, rapid interact,
	# random movement with collision/depenetration, menu cycles.
	in_game = true
	hide_panels()
	removed_ids.clear()
	_build_world_data()
	_refresh_interactable_visuals()
	var soak_ids: Array = []
	for it in interactables:
		soak_ids.append(it["id"])
	for cycle in 3:
		for gid in soak_ids:
			apply_action("gather", {"id": gid}, my_id)
		removed_ids.clear()
		_build_world_data()
		_refresh_interactable_visuals()
		var rng_leak := RandomNumberGenerator.new()
		rng_leak.seed = 7 + cycle
		player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
		for i in 500:
			var a := rng_leak.randf_range(0.0, TAU)
			_try_move(Vector3(cos(a), 0, sin(a)) * rng_leak.randf_range(0.05, 0.8))
			player_pos.y = ground_top(player_pos.x, player_pos.z)
			_depenetrate()
		show_panel(inv_panel)
		hide_panels()
		await get_tree().process_frame
		_leak_sample("gather_movement_soak_%d" % cycle)
	host_pin = "123456"
	for i in 50:
		start_discovery_broadcast()
		stop_discovery()
		start_pin_search("123456")
		cancel_join()
	await get_tree().process_frame
	_leak_sample("discovery_cycles")
	# Keybind panel rebuild cycles (separate menu node): repeated
	# refresh must free dying entries and keep counts flat.
	show_panel(keybind_panel)
	for i in 60:
		keybind_panel.refresh()
	hide_panels()
	await get_tree().process_frame
	await get_tree().process_frame
	_leak_sample("keybind_panel_cycles")
	for i in 60:
		chat_rpc("Leak test chat only %d" % i, 1)
	await get_tree().process_frame
	_leak_sample("chat_only")
	for i in 60:
		speak("Leak test speech only %d." % i)
	await get_tree().process_frame
	_leak_sample("speech_only")
	for i in 60:
		audio.play("ui_move")
	await get_tree().process_frame
	_leak_sample("audio_only")
	await get_tree().create_timer(2.0).timeout
	_leak_sample("audio_only_after_2s")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	_leak_sample("final")
	print("LEAKTEST DONE")
	_quit_clean(0)


# ---------------------------------------------------------------- screenshots
func _take_shots() -> void:
	var views := [
		["menu", Vector3(-13, 6.5, 13), Vector3(2, 0.5, -2), true],
		["clearing", Vector3(-8, 2.4, 6), Vector3(4, 0.8, -4), false],
		["lake", Vector3(2.5, 2.2, 4.5), Vector3(11, 0.2, 11), false],
		["forest", Vector3(-3, 2.4, -2), Vector3(-12, 1.6, -8), false],
		["camp", Vector3(-1.5, 2.3, 5.5), CAMP + Vector3(0, 0.8, 0), false],
	]
	# Light the campfire with pot for the camp shot.
	inv.add("dry_grass")
	inv.add("firewood", 2)
	inv.add("firestarter")
	inv.add("pot")
	fire.build(inv)
	fire.light(inv, "firestarter")
	fire.place_pot(inv)
	removed_ids["camp_pot"] = true
	_refresh_interactable_visuals()
	_build_campfire_visual()
	for view in views:
		if view[3]:
			show_panel(menu_panel)
		else:
			hide_panels()
		camera.position = view[1]
		camera.look_at(view[2], Vector3.UP)
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		var path := "res://screenshots/%s.png" % view[0]
		var err := img.save_png(path)
		print("SHOT %s err=%d size=%s" % [view[0], err, str(img.get_size())])
	print("SHOTS DONE")
	_quit_clean(0)
