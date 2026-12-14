extends Node
## Input/navigation system: keyboard dispatch, movement, camera, sonar/status speech.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const Core := preload("res://scripts/core.gd")
const SIZE := 36
const HALF := SIZE / 2
const DEFAULT_PORT := 47770
const CAMP := Vector3(-5.0, 0.0, 1.0)
const STEP_UP := 1.15
const ACTIVATION_LOCK_MSEC := 180

var camera_motion:
	get: return host.camera_motion
	set(value): host.camera_motion = value
var in_game:
	get: return host.in_game
	set(value): host.in_game = value
var is_host:
	get: return host.is_host
	set(value): host.is_host = value
var inv:
	get: return host.inv
	set(value): host.inv = value
var fire:
	get: return host.fire
	set(value): host.fire = value
var interactables:
	get: return host.interactables
	set(value): host.interactables = value
var removed_ids:
	get: return host.removed_ids
	set(value): host.removed_ids = value
var placed:
	get: return host.placed
	set(value): host.placed = value
var hunger:
	get: return host.hunger
	set(value): host.hunger = value
var selected_block:
	get: return host.selected_block
	set(value): host.selected_block = value
var beacon_on:
	get: return host.beacon_on
	set(value): host.beacon_on = value
var player_pos:
	get: return host.player_pos
	set(value): host.player_pos = value
var yaw:
	get: return host.yaw
	set(value): host.yaw = value
var pitch:
	get: return host.pitch
	set(value): host.pitch = value
var vel_y:
	get: return host.vel_y
	set(value): host.vel_y = value
var on_ground:
	get: return host.on_ground
	set(value): host.on_ground = value
var step_accum:
	get: return host.step_accum
	set(value): host.step_accum = value
var bob_t:
	get: return host.bob_t
	set(value): host.bob_t = value
var camera:
	get: return host.camera
	set(value): host.camera = value
var audio:
	get: return host.audio
	set(value): host.audio = value
var partner_marker:
	get: return host.partner_marker
	set(value): host.partner_marker = value
var partner_pos:
	get: return host.partner_pos
	set(value): host.partner_pos = value
var partner_known:
	get: return host.partner_known
	set(value): host.partner_known = value
var hud_label:
	get: return host.hud_label
	set(value): host.hud_label = value
var menu_panel:
	get: return host.menu_panel
	set(value): host.menu_panel = value
var join_panel:
	get: return host.join_panel
	set(value): host.join_panel = value
var options_panel:
	get: return host.options_panel
	set(value): host.options_panel = value
var keybind_panel:
	get: return host.keybind_panel
	set(value): host.keybind_panel = value
var pause_panel:
	get: return host.pause_panel
	set(value): host.pause_panel = value
var fire_panel:
	get: return host.fire_panel
	set(value): host.fire_panel = value
var inv_panel:
	get: return host.inv_panel
	set(value): host.inv_panel = value
var chat_panel:
	get: return host.chat_panel
	set(value): host.chat_panel = value
var connecting:
	get: return host.connecting
	set(value): host.connecting = value
var host_pin:
	get: return host.host_pin
	set(value): host.host_pin = value
var help_panel:
	get: return host.help_panel
	set(value): host.help_panel = value
var gps_panel:
	get: return host.gps_panel
	set(value): host.gps_panel = value
var log_panel:
	get: return host.log_panel
	set(value): host.log_panel = value
var whats_new_panel:
	get: return host.whats_new_panel
	set(value): host.whats_new_panel = value
var last_spoken:
	get: return host.last_spoken
	set(value): host.last_spoken = value
var suppress_next_button_speech:
	get: return host.suppress_next_button_speech
	set(value): host.suppress_next_button_speech = value
var last_activation_msec:
	get: return host.last_activation_msec
	set(value): host.last_activation_msec = value
var faced_label:
	get: return host.faced_label
	set(value): host.faced_label = value
var faced_id:
	get: return host.faced_id
	set(value): host.faced_id = value
var faced_announced_id:
	get: return host.faced_announced_id
	set(value): host.faced_announced_id = value
var cook_half_announced:
	get: return host.cook_half_announced
	set(value): host.cook_half_announced = value
var timers:
	get: return host.timers
	set(value): host.timers = value
var mp_test_mode:
	get: return host.mp_test_mode
	set(value): host.mp_test_mode = value
var shot_mode:
	get: return host.shot_mode
	set(value): host.shot_mode = value

func _crash_log(...args: Array):
	return host.callv("_crash_log", args)
func _bound_key(...args: Array):
	return host.callv("_bound_key", args)
func _key_name(...args: Array):
	return host.callv("_key_name", args)
func _action_for_key(...args: Array):
	return host.callv("_action_for_key", args)
func _event_key_code(...args: Array):
	return host.callv("_event_key_code", args)
func _bound_pressed(...args: Array):
	return host.callv("_bound_pressed", args)
func _close_keybinds(...args: Array):
	return host.callv("_close_keybinds", args)
func speak(...args: Array):
	return host.speech_system.callv("speak", args)
func stop_current_speech(...args: Array):
	return host.speech_system.callv("stop_current_speech", args)
func announce(...args: Array):
	return host.speech_system.callv("announce", args)
func surface_at(...args: Array):
	return host.world_system.callv("surface_at", args)
func _cell_coord(...args: Array):
	return host.world_system.callv("_cell_coord", args)
func ground_top(...args: Array):
	return host.world_system.callv("ground_top", args)
func _solids_near(...args: Array):
	return host.world_system.callv("_solids_near", args)
func _solid_blocks(...args: Array):
	return host.world_system.callv("_solid_blocks", args)
func _penetration_depth(...args: Array):
	return host.world_system.callv("_penetration_depth", args)
func _depenetrate(...args: Array):
	return host.world_system.callv("_depenetrate", args)
func _visible_panel(...args: Array):
	return host.menu_system.callv("_visible_panel", args)
func _focus_owner_valid(...args: Array):
	return host.menu_system.callv("_focus_owner_valid", args)
func _focus_guard(...args: Array):
	return host.menu_system.callv("_focus_guard", args)
func hide_panels(...args: Array):
	return host.menu_system.callv("hide_panels", args)
func show_panel(...args: Array):
	return host.menu_system.callv("show_panel", args)
func _close_options(...args: Array):
	return host.menu_system.callv("_close_options", args)
func _open_help(...args: Array):
	return host.menu_system.callv("_open_help", args)
func close_help(...args: Array):
	return host.menu_system.callv("close_help", args)
func _close_whats_new(...args: Array):
	return host.menu_system.callv("_close_whats_new", args)
func _toggle_help(...args: Array):
	return host.menu_system.callv("_toggle_help", args)
func show_menu(...args: Array):
	return host.menu_system.callv("show_menu", args)
func any_panel_open(...args: Array):
	return host.menu_system.callv("any_panel_open", args)
func spoken_map(...args: Array):
	return host.menu_system.callv("spoken_map", args)
func _refresh_log_panel(...args: Array):
	return host.menu_system.callv("_refresh_log_panel", args)
func spoken_pin(...args: Array):
	return host.network_system.callv("spoken_pin", args)
func host_lan_address(...args: Array):
	return host.network_system.callv("host_lan_address", args)
func _tick_discovery(...args: Array):
	return host.network_system.callv("_tick_discovery", args)
func cancel_join(...args: Array):
	return host.network_system.callv("cancel_join", args)
func _tick_join_timeout(...args: Array):
	return host.network_system.callv("_tick_join_timeout", args)
func request_action(...args: Array):
	return host.network_system.callv("request_action", args)
func _after_state_change(...args: Array):
	return host.network_system.callv("_after_state_change", args)
func _sync_cooking_sound(...args: Array):
	return host.network_system.callv("_sync_cooking_sound", args)
func _refresh_fire_panel(...args: Array):
	return host.menu_system.callv("_refresh_fire_panel", args)
func _refresh_inv_panel(...args: Array):
	return host.menu_system.callv("_refresh_inv_panel", args)

func compass_name(dir: Vector3) -> String:
	var names = ["north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"]
	var ang = atan2(dir.x, -dir.z)  # 0 = north (-z)
	var idx = int(round(ang / (PI / 4.0))) % 8
	return names[(idx + 8) % 8]


func relative_name(target: Vector3) -> String:
	var to = target - player_pos
	to.y = 0
	if to.length() < 0.5:
		return "right here"
	var forward = Vector3(-sin(yaw), 0, -cos(yaw))
	var right = Vector3(cos(yaw), 0, -sin(yaw))
	var f = to.normalized().dot(forward)
	var r = to.normalized().dot(right)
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
	var dist = Vector2(target.x - player_pos.x, target.z - player_pos.z).length()
	return "%s: %s, %.0f meters, %s." % [label, relative_name(target), dist, compass_name(target - player_pos)]


func nearest_interactable(max_dist: float = 3.4) -> Dictionary:
	var best = {}
	var best_d = max_dist
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var d = Vector2(it["pos"].x - player_pos.x, it["pos"].z - player_pos.z).length()
		if d < best_d:
			best_d = d
			best = it
	return best


func faced_interactable() -> Dictionary:
	var forward = Vector3(-sin(yaw), 0, -cos(yaw))
	var best = {}
	var best_score = 0.55
	for it in interactables:
		if removed_ids.has(it["id"]):
			continue
		var to: Vector3 = it["pos"] - player_pos
		to.y = 0
		var d = to.length()
		if d > 5.0 or d < 0.01:
			continue
		var score = to.normalized().dot(forward) - d * 0.04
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
		var d = Vector2(it["pos"].x - player_pos.x, it["pos"].z - player_pos.z).length()
		if d < 14.0:
			found.append([d, it])
	found.sort_custom(func(a, b): return a[0] < b[0])
	# One entry per kind, nearest first, up to six.
	var seen = {}
	var parts: Array[String] = []
	for entry in found:
		var it: Dictionary = entry[1]
		if seen.has(it["kind"]):
			continue
		seen[it["kind"]] = true
		parts.append(describe_target(it["label"], it["pos"]))
		if parts.size() >= 6:
			break
	var surface = surface_at(floori(player_pos.x), floori(player_pos.z))
	var head = "Scan. Standing on %s, facing %s. " % [surface, compass_name(Vector3(-sin(yaw), 0, -cos(yaw)))]
	var partner_part = describe_target("Partner", partner_pos) if partner_known else "Partner not connected."
	return head + partner_part + " " + (" ".join(parts) if parts.size() > 0 else "Nothing notable nearby.")


func status_readout() -> void:
	var surface = surface_at(floori(player_pos.x), floori(player_pos.z))
	var jug_state = "Jug: full of water." if inv.has("jug_water") else ("Jug: empty." if inv.has("jug") else "Jug: none carried; one is at camp or can be crafted in inventory.")
	var host_part = ""
	if is_host and host_pin != "":
		var lan = host_lan_address()
		host_part = " Hosting on the local network. LAN address %s port %d. LAN PIN %s." % [lan if lan != "" else "not found", DEFAULT_PORT, spoken_pin(host_pin)]
	speak("Status. Hunger %d of 100. Standing on %s. Facing %s. %s %s %s%s" % [
		int(hunger), surface, compass_name(Vector3(-sin(yaw), 0, -cos(yaw))),
		describe_target("Camp", CAMP),
		describe_target("Partner", partner_pos) if partner_known else "Partner not connected.", jug_state, host_part])


func handle_input(event: InputEvent) -> void:
	# Keyboard-access softlock guard: _input runs before GUI handling.
	# ANY key press while a menu/panel is open first recovers focus
	# immediately if it is null/invalid/outside the panel, so arrows,
	# Tab, Enter, Escape, help key, or any other key can never leave
	# the player stranded needing a mouse click.
	if event is InputEventKey and event.pressed:
		var k = _event_key_code(event)
		if keybind_panel and keybind_panel.capture_action != "":
			if not event.echo:
				keybind_panel.handle_capture_key(k)
			get_viewport().set_input_as_handled()
			return
		var panel = _visible_panel()
		if panel == null and in_game and k == KEY_ESCAPE and not event.echo:
			# Escape in gameplay opens pause directly in _input, not
			# only via _unhandled_input/GUI routing, and is not subject
			# to the rapid-activation lock. Pause contains Options.
			show_panel(pause_panel)
			get_viewport().set_input_as_handled()
			return
		if panel != null:
			if not _focus_owner_valid(panel):
				_focus_guard()
				var owner = get_viewport().gui_get_focus_owner()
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
				elif panel == whats_new_panel:
					_close_whats_new()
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


func handle_unhandled_input(event: InputEvent) -> void:
	if not in_game:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k = _event_key_code(event)
		if any_panel_open():
			if k == KEY_ESCAPE:
				last_activation_msec = Time.get_ticks_msec()
				hide_panels()
			return
		# Rapid chat/Escape right after a panel transition (Resume,
		# Close, chat submit) must not immediately open chat/pause.
		if k in [KEY_ENTER, KEY_KP_ENTER, _bound_key("chat")] and Time.get_ticks_msec() - last_activation_msec < ACTIVATION_LOCK_MSEC:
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
	var it = nearest_interactable()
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
	var forward = Vector3(-sin(yaw), 0, -cos(yaw))
	var target = player_pos + forward * 1.6
	return Vector3(floori(target.x), floori(player_pos.y + 0.1), floori(target.z))


func place_block() -> void:
	var cell = faced_cell()
	var key = "%d,%d,%d" % [int(cell.x), int(cell.y), int(cell.z)]
	audio.play("place")
	request_action("place_block", {"key": key, "kind": selected_block})


func remove_block() -> void:
	var forward = Vector3(-sin(yaw), 0, -cos(yaw))
	for dist in [1.2, 1.8, 2.4, 3.0]:
		var target: Vector3 = player_pos + forward * float(dist)
		for y_off in [0.0, 1.0, -1.0]:
			var cell = Vector3(floori(target.x), floori(player_pos.y + y_off), floori(target.z))
			var key = "%d,%d,%d" % [int(cell.x), int(cell.y), int(cell.z)]
			if placed.has(key):
				audio.play("remove")
				request_action("remove_block", {"key": key})
				return
	announce("No placed block in front.", 0)
	audio.play("error")


func tick_process(dt: float) -> void:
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
		var t = Time.get_ticks_msec() / 1000.0
		camera.position = Vector3(-13, 6.5, 13)
		camera.look_at(Vector3(2, 0.5, -2), Vector3.UP)
		return
	# Campfire timers are authoritative on host; clients count down
	# locally only to drive the boiling rate/visual timer between the
	# host's state broadcasts (completion/cancel still come from host).
	if is_host:
		var event = fire.tick(dt, inv)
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
		var d = player_pos.distance_to(partner_pos)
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
	var turn = 0.0
	if _bound_pressed("turn_left") or Input.is_key_pressed(KEY_LEFT):
		turn += 1.0
	if _bound_pressed("turn_right") or Input.is_key_pressed(KEY_RIGHT):
		turn -= 1.0
	yaw += turn * 1.9 * dt
	if _bound_pressed("look_up"):
		pitch = clampf(pitch + 1.2 * dt, -0.9, 0.9)
	if _bound_pressed("look_down"):
		pitch = clampf(pitch - 1.2 * dt, -0.9, 0.9)
	var forward = Vector3(-sin(yaw), 0, -cos(yaw))
	var right = Vector3(cos(yaw), 0, -sin(yaw))
	var wish = Vector3.ZERO
	if _bound_pressed("move_forward"):
		wish += forward
	if _bound_pressed("move_back"):
		wish -= forward
	if _bound_pressed("strafe_right"):
		wish += right
	if _bound_pressed("strafe_left"):
		wish -= right
	var in_water = surface_at(_cell_coord(player_pos.x), _cell_coord(player_pos.z)) == "water"
	var speed = 2.2 if in_water else 4.2
	if wish.length() > 0.01:
		wish = wish.normalized() * speed * dt
		var before = player_pos
		if _try_move(wish):
			audio.play("collision", 0.7)
			announce("Blocked.", 2)
		step_accum += Vector2(player_pos.x - before.x, player_pos.z - before.z).length()
		if step_accum > 2.0 and on_ground:
			step_accum = 0.0
			var surface = surface_at(_cell_coord(player_pos.x), _cell_coord(player_pos.z))
			audio.play("splash" if surface == "water" else "step_" + surface, 0.8)
	# Gravity and ground.
	var top = ground_top(player_pos.x, player_pos.z)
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
	var p = Vector2(next.x, next.z)
	var support = ground_top(next.x, next.z)
	var feet_levels = [next.y]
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
	var collided = false
	var steps = clampi(int(ceil(delta.length() / 0.05)), 1, 64)
	var step = delta / float(steps)
	for i in steps:
		var next = player_pos + step
		next.x = clampf(next.x, -HALF + 1.0, HALF - 1.0)
		next.z = clampf(next.z, -HALF + 1.0, HALF - 1.0)
		# A move that reduces existing penetration is always allowed:
		# refusing it is what wedged the player inside the rocks.
		var current_depth = _penetration_depth(player_pos)
		if not _blocked(next) or _penetration_depth(next) < current_depth - 0.001:
			player_pos = next
			continue
		collided = true
		var slide_x = Vector3(next.x, player_pos.y, player_pos.z)
		var slide_z = Vector3(player_pos.x, player_pos.y, next.z)
		if absf(step.x) > 0.0001 and (not _blocked(slide_x) or _penetration_depth(slide_x) < current_depth - 0.001):
			player_pos = slide_x
		elif absf(step.z) > 0.0001 and (not _blocked(slide_z) or _penetration_depth(slide_z) < current_depth - 0.001):
			player_pos = slide_z
		else:
			break
	return collided


func _update_camera(dt: float) -> void:
	bob_t += dt * 7.0
	var bob = sin(bob_t) * 0.045 if camera_motion and on_ground else 0.0
	camera.position = player_pos + Vector3(0, 1.62 + bob, 0)
	camera.rotation = Vector3(pitch, yaw, 0)


func _update_faced() -> void:
	# Announce only when the faced target identity changes (movement,
	# turn, or interaction). The label must stay stable: embedding
	# fire.describe() here made the cooking countdown change the label
	# every second, looping "Facing campfire..." and truncating speech.
	var it = faced_interactable()
	var id = str(it.get("id", ""))
	var label = ""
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
	var surface = surface_at(floori(player_pos.x), floori(player_pos.z))
	var facing = compass_name(Vector3(-sin(yaw), 0, -cos(yaw)))
	var text = "LakeSong  Hunger %d  %s  Facing %s%s" % [
		int(hunger), surface, facing,
		"  Facing: " + faced_label if faced_label != "" else ""]
	if hud_label.text != text:
		hud_label.text = text


