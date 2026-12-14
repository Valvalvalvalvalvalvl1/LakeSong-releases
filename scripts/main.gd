extends Node3D
## LakeSong: two-player voxel clearing for blind and visual players together.
## Built-in speech only, direct connection, Vintage Story-style cooking.
## Host-authoritative shared state: inventory, campfire, gathered nodes,
## placed blocks, chat. Single player runs the same host logic offline.

const Core := preload("res://scripts/core.gd")
const AudioScript := preload("res://scripts/audio.gd")
const KeybindSettingsScript := preload("res://scripts/settings/keybind_settings.gd")
const KeybindSettingsPanelScene := preload("res://scenes/menus/keybind_settings_panel.tscn")
const MenuSystemScript := preload("res://scripts/menus/menu_system.gd")
const WorldSystemScript := preload("res://scripts/world/world_system.gd")
const TestRunnerScript := preload("res://scripts/tests/test_runner.gd")
const InputSystemScript := preload("res://scripts/systems/input_system.gd")
const NetworkSystemScript := preload("res://scripts/systems/network_system.gd")
const SpeechSystemScript := preload("res://scripts/systems/speech_system.gd")
const UpdaterInstallerScript := preload("res://scripts/systems/updater_installer_system.gd")
const VersionInfoScript := preload("res://scripts/systems/version_info.gd")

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
var speech_rate = 1.0
var speech_volume = 80.0
var sound_volume = 0.8  # legacy migration source for universal_volume
var universal_volume = 0.8
var universal_enabled = true
var music_volume = 0.5
var music_enabled = true
var ping_volume = 0.8
var ping_enabled = true
var effects_volume = 1.0
var effects_enabled = true
var announce_amount = 1  # 0 minimal, 1 normal, 2 verbose
var brightness = 1.0
var saturation = 1.0
var fov = 70.0
var text_scale = 1.0  # Options Text size slider; UI content scale
var camera_motion = false
var speech_voice_id = ""
var speech_enabled = true  # persistent Options toggle: Speech: On/Off
var keybind_settings: Node  # KeybindSettings node (scripts/settings/keybind_settings.gd)
var menu_system: Node  # MenuSystem node (scripts/menus/menu_system.gd)
var world_system: Node  # WorldSystem node (scripts/world/world_system.gd)
var test_runner: Node  # TestRunner node (scripts/tests/test_runner.gd)
var input_system: Node  # InputSystem node (scripts/systems/input_system.gd)
var network_system: Node  # NetworkSystem node (scripts/systems/network_system.gd)
var speech_system: Node  # SpeechSystem node (scripts/systems/speech_system.gd)
var updater_installer: Node  # UpdaterInstallerSystem node (scripts/systems/updater_installer_system.gd)
var version_info: Node  # VersionInfo node (scripts/systems/version_info.gd)

# Game state
var in_game = false
var is_host = true
var inv: Core.Inventory = Core.Inventory.new()
var fire: Core.Campfire = Core.Campfire.new()
var interactables: Array = []  # {id, kind, pos, label, amount, node}
var removed_ids: Dictionary = {}
var placed: Dictionary = {}  # "x,y,z" -> block type
var placed_nodes: Dictionary = {}
var hunger = 100.0
var selected_block = "plank_block"
var beacon_on = false
var saved_player_pos = Vector3.ZERO
var has_saved_player_pos = false
# Crash investigation: ring buffer of recent action names only (no
# chat text, no PIN, no addresses), flushed to CRASH_LOG_PATH on
# gather/state changes so an unreproduced crash leaves evidence.
var crash_log_lines: Array[String] = []
var crash_log_previous_unclean = false
var depenetration_count = 0
var last_depenetrate_announce_msec = -100000

# Player
var player_pos = Vector3(-5.0, 1.5, 4.0)
var yaw = 0.6
var pitch = -0.08
var vel_y = 0.0
var on_ground = true
var step_accum = 0.0
var bob_t = 0.0

var camera: Camera3D
var env: WorldEnvironment
var audio: Node
var sun: DirectionalLight3D
var fire_light: OmniLight3D
var fire_visual: Node3D
var partner_marker: Node3D
var partner_pos = Vector3.ZERO
var partner_known = false
var my_id = 1

# UI
var hud_label: Label
var announce_label: Label
var hud_panel: PanelContainer
var announce_panel: PanelContainer
var menu_panel: Control
var join_panel: Control
var options_panel: Control
var keybind_panel: Control  # KeybindSettingsPanel scene instance
var keybind_box: VBoxContainer
var keybind_options_index = -1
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
var connecting = false
var join_peer: WebSocketMultiplayerPeer = null
var join_time_left = 0.0
const JOIN_TIMEOUT_SECONDS := 20.0
var pin_input: LineEdit
var join_pin_button: Button
var host_pin = ""
var join_pin = ""
var searching = false
var saw_wrong_pin_host = false
var discovery_peer: PacketPeerUDP = null
var discovery_broadcasting = false
var discovery_timer = 0.0
var pending_auth: Dictionary = {}  # peer id -> seconds left to present PIN
var fire_box: VBoxContainer
var inv_box: VBoxContainer
var menu_buttons: Array = []
var options_return: Control = null
var options_return_text = ""
var options_return_index = -1
var options_back_button: Button
var universal_toggle_button: Button
var music_toggle_button: Button
var ping_toggle_button: Button
var effects_toggle_button: Button
var help_panel: Control
var whats_new_panel: Control
var whats_new_box: VBoxContainer
var version_link_button: Button
var gps_panel: Control
var log_panel: Control
var help_box: VBoxContainer
var gps_box: VBoxContainer
var log_box: VBoxContainer
const LOG_MAX := 50
var announcement_log: Array[String] = []
var last_spoken = ""
var suppress_next_button_speech = false
var last_button_spoken: Button = null
var all_boxes: Array = []
# Focus guard state: the entry keyboard focus is supposed to be on.
# Rapid Enter used to deselect the whole menu (panel rebuilds freed the
# focused button and deferred restore could re-focus the dying button,
# which then freed and left focus null, requiring a mouse click).
var focus_intended_panel: Control = null
var focus_intended_text = ""
var focus_intended_index = -1
var focus_guard_recoveries = 0
var activation_in_progress = false
var activation_lock_until_msec = 0
var last_activation_msec = -100000
var last_activation_text = ""
const ACTIVATION_LOCK_MSEC := 180
var help_return: Control = null
var help_return_text = ""
var help_return_index = -1

var faced_label = ""
var faced_id = ""
var faced_announced_id = ""
var last_announce_text = ""
var last_announce_msec = -100000
var cook_half_announced = false
var timers = {"sync": 0.0, "beacon": 0.0, "hunger": 0.0}
var mp_test_mode = ""
var mp_test_done = false
var shot_mode = false


func _crash_log(event: String, flush: bool = false) -> void:
	crash_log_lines.append("%d %s" % [Time.get_ticks_msec(), event])
	while crash_log_lines.size() > 40:
		crash_log_lines.pop_front()
	if flush:
		_flush_crash_log()


func _flush_crash_log() -> void:
	var f = FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
	if f:
		f.store_string("LakeSong last-actions log. Action names only; no chat text, no PIN, no addresses.\n")
		f.store_string("clean_exit=false\n")
		for line in crash_log_lines:
			f.store_string(line + "\n")
		f.flush()


func _crash_log_session_start() -> void:
	if FileAccess.file_exists(CRASH_LOG_PATH):
		var f = FileAccess.open(CRASH_LOG_PATH, FileAccess.READ)
		if f:
			var prev = f.get_as_text()
			crash_log_previous_unclean = prev.contains("clean_exit=false")
	_crash_log("session_start previous_unclean=%s" % str(crash_log_previous_unclean), true)


var _quitting = false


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
	menu_system = MenuSystemScript.new()
	menu_system.name = "MenuSystem"
	menu_system.host = self
	add_child(menu_system)
	world_system = WorldSystemScript.new()
	world_system.name = "WorldSystem"
	world_system.host = self
	add_child(world_system)
	test_runner = TestRunnerScript.new()
	test_runner.name = "TestRunner"
	test_runner.host = self
	add_child(test_runner)
	input_system = InputSystemScript.new()
	input_system.name = "InputSystem"
	input_system.host = self
	add_child(input_system)
	network_system = NetworkSystemScript.new()
	network_system.name = "NetworkSystem"
	network_system.host = self
	add_child(network_system)
	speech_system = SpeechSystemScript.new()
	speech_system.name = "SpeechSystem"
	speech_system.host = self
	add_child(speech_system)
	version_info = VersionInfoScript.new()
	version_info.name = "VersionInfo"
	add_child(version_info)
	updater_installer = UpdaterInstallerScript.new()
	updater_installer.name = "UpdaterInstallerSystem"
	updater_installer.host = self
	add_child(updater_installer)
	_crash_log_session_start()
	audio = AudioScript.new()
	add_child(audio)
	keybind_settings = KeybindSettingsScript.new()
	keybind_settings.name = "KeybindSettings"
	add_child(keybind_settings)  # _ready loads bindings/profiles paths
	speech_system._load_settings()
	world_system._build_world_data()
	world_system._build_rendering()
	menu_system._build_ui()
	menu_system._fit_all_panels()
	speech_system._apply_settings()
	var args = OS.get_cmdline_user_args()
	if "--keybind-shot" in args:
		_keybind_shot()
		return
	if "--selftest" in args:
		test_runner._run_selftest()
		return
	if "--leaktest" in args:
		test_runner._run_leaktest()
		return
	if "--mp-host" in args:
		mp_test_mode = "host"
		network_system.start_host()
		network_system._mp_timeout(25.0)
	elif "--mp-client" in args:
		mp_test_mode = "client"
		network_system.start_join("127.0.0.1", DEFAULT_PORT)
		network_system._mp_timeout(25.0)
	elif "--mp-pin-client" in args:
		mp_test_mode = "client"
		menu_system.show_panel(join_panel)
		network_system.start_pin_search(OS.get_environment("LAKESONG_MP_PIN"))
		network_system._mp_timeout(25.0)
	elif "--shots" in args:
		shot_mode = true
		network_system.start_host(true)
		test_runner._take_shots()
	else:
		var updater_message := _install_updater_if_needed()
		menu_system.show_menu()
		if updater_message != "":
			speech_system.announce(updater_message, 0, false)


# ---------------------------------------------------------------- settings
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
		help_menu_button.accessibility_name = help_menu_button.text
	if stop_speech_button:
		stop_speech_button.text = "Stop current speech (%s)." % _key_name(_bound_key("stop_speech"))
		stop_speech_button.accessibility_name = stop_speech_button.text
	if help_box:
		menu_system._build_help()
	if keybind_panel and keybind_panel.visible:
		keybind_panel.refresh()


func _open_keybinds() -> void:
	keybind_panel.capture_action = ""
	var owner = get_viewport().gui_get_focus_owner()
	keybind_options_index = menu_system._panel_entries(options_panel).find(owner) if owner != null else -1
	keybind_panel.refresh()
	menu_system.show_panel(keybind_panel)


func _keybind_shot() -> void:
	# Rendered-path check for the separate keybind menu scene.
	menu_system.show_panel(options_panel)
	_open_keybinds()
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	var err = img.save_png("/tmp/lakesong-keybind-panel.png")
	print("KEYBIND SHOT err=%d size=%s panel_visible=%s focus=%s" % [err, str(img.get_size()), str(keybind_panel.visible), menu_system._entry_text(get_viewport().gui_get_focus_owner())])
	_quit_clean(0 if err == OK else 1)


func _close_keybinds() -> void:
	keybind_panel.capture_action = ""
	menu_system.show_panel(options_panel)
	var entry = menu_system._choose_entry(options_panel, "Keybind settings.", keybind_options_index)
	if entry != null:
		menu_system._focus_entry(options_panel, entry, true)


# ---------------------------------------------------------------- speech
# Two separate controls, do not conflate:
# - speech_enabled: persistent Options toggle ("Speech: On."/"Speech: Off.").
#   Off blocks every built-in utterance until turned back On; text still
#   records to the announcement log and HUD label.
# - speech_system.stop_current_speech() (K key / "Stop current speech (K)."): temporary
#   interrupt of the current utterance/queue only; setting unchanged.
var _tts_voices_cache: Array = []
var speech_spoken_count = 0  # utterances accepted for TTS (test evidence)


# ---------------------------------------------------------------- world data
# ---------------------------------------------------------------- rendering
var _mat_cache: Dictionary = {}
var _mesh_cache: Dictionary = {}


var _fire_visual_state = "__unset__"


# ---------------------------------------------------------------- UI

# ---------------------------------------------------------------- game flow
# ---------------------------------------------------------------- shared actions
# ---------------------------------------------------------------- cooking sound
func _exit_tree() -> void:
	_crash_log("clean_exit")
	var f = FileAccess.open(CRASH_LOG_PATH, FileAccess.WRITE)
	if f:
		f.store_string("LakeSong last-actions log. Action names only; no chat text, no PIN, no addresses.\n")
		f.store_string("clean_exit=true\n")
		for line in crash_log_lines:
			f.store_string(line + "\n")
		f.flush()
	if audio:
		audio.stop_boiling()


# ---------------------------------------------------------------- chat
# ---------------------------------------------------------------- save/load
# ---------------------------------------------------------------- navigation speech
# ---------------------------------------------------------------- panels content
# ---------------------------------------------------------------- input and movement
func _input(event: InputEvent) -> void:
	input_system.handle_input(event)


func _unhandled_input(event: InputEvent) -> void:
	input_system.handle_unhandled_input(event)


func _process(dt: float) -> void:
	input_system.tick_process(dt)


# ---------------------------------------------------------------- self-test
# ---------------------------------------------------------------- leak test
# ---------------------------------------------------------------- screenshots


# The updater is one of the things that updates: exported Windows
# builds carry the Win98 updater embedded and install/update the
# files beside LakeSong.exe on launch, so no manual extraction is
# ever needed. Skipped in the editor and in headless/test modes
# (self-test exercises the installer against a temp directory).
func _install_updater_if_needed() -> String:
	if OS.has_feature("editor") or DisplayServer.get_name() == "headless":
		return ""
	if OS.get_name() != "Windows":
		return ""
	updater_installer.allow_helper = true
	var result: Dictionary = updater_installer.install_if_needed()
	if result.changed or result.pending or not result.ok:
		return str(result.message)
	return ""
