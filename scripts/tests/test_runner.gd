extends Node
## Test runner: headless self-test, leak test, screenshot capture.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const Core := preload("res://scripts/core.gd")
const AudioScript := preload("res://scripts/audio.gd")
const DEFAULT_PORT := 47770
const HOST_BIND_ADDRESS := "*"  # all interfaces: LAN-accessible, not localhost-only
const CAMP := Vector3(-5.0, 0.0, 1.0)
const SAVE_PATH := "user://lakesong_save.json"
const SETTINGS_PATH := "user://lakesong_settings.cfg"
const CRASH_LOG_PATH := "user://lakesong_crash_log.txt"
const LOG_MAX := 50

var announce_amount:
	get: return host.announce_amount
	set(value): host.announce_amount = value
var speech_enabled:
	get: return host.speech_enabled
	set(value): host.speech_enabled = value
var keybind_settings:
	get: return host.keybind_settings
	set(value): host.keybind_settings = value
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
var crash_log_lines:
	get: return host.crash_log_lines
	set(value): host.crash_log_lines = value
var depenetration_count:
	get: return host.depenetration_count
	set(value): host.depenetration_count = value
var last_depenetrate_announce_msec:
	get: return host.last_depenetrate_announce_msec
	set(value): host.last_depenetrate_announce_msec = value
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
var camera:
	get: return host.camera
	set(value): host.camera = value
var audio:
	get: return host.audio
	set(value): host.audio = value
var my_id:
	get: return host.my_id
	set(value): host.my_id = value
var announce_label:
	get: return host.announce_label
	set(value): host.announce_label = value
var hud_label:
	get: return host.hud_label
	set(value): host.hud_label = value
var hud_panel:
	get: return host.hud_panel
	set(value): host.hud_panel = value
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
var help_menu_button:
	get: return host.help_menu_button
	set(value): host.help_menu_button = value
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
var chat_log:
	get: return host.chat_log
	set(value): host.chat_log = value
var chat_input:
	get: return host.chat_input
	set(value): host.chat_input = value
var speech_toggle_button:
	get: return host.speech_toggle_button
	set(value): host.speech_toggle_button = value
var join_cancel_button:
	get: return host.join_cancel_button
	set(value): host.join_cancel_button = value
var connecting:
	get: return host.connecting
	set(value): host.connecting = value
var join_peer:
	get: return host.join_peer
	set(value): host.join_peer = value
var join_time_left:
	get: return host.join_time_left
	set(value): host.join_time_left = value
var pin_input:
	get: return host.pin_input
	set(value): host.pin_input = value
var host_pin:
	get: return host.host_pin
	set(value): host.host_pin = value
var searching:
	get: return host.searching
	set(value): host.searching = value
var discovery_peer:
	get: return host.discovery_peer
	set(value): host.discovery_peer = value
var fire_box:
	get: return host.fire_box
	set(value): host.fire_box = value
var menu_buttons:
	get: return host.menu_buttons
	set(value): host.menu_buttons = value
var options_back_button:
	get: return host.options_back_button
	set(value): host.options_back_button = value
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
var whats_new_box:
	get: return host.whats_new_box
	set(value): host.whats_new_box = value
var version_link_button:
	get: return host.version_link_button
	set(value): host.version_link_button = value
var version_info:
	get: return host.version_info
var help_box:
	get: return host.help_box
	set(value): host.help_box = value
var gps_box:
	get: return host.gps_box
	set(value): host.gps_box = value
var announcement_log:
	get: return host.announcement_log
	set(value): host.announcement_log = value
var last_spoken:
	get: return host.last_spoken
	set(value): host.last_spoken = value
var focus_guard_recoveries:
	get: return host.focus_guard_recoveries
	set(value): host.focus_guard_recoveries = value
var activation_lock_until_msec:
	get: return host.activation_lock_until_msec
	set(value): host.activation_lock_until_msec = value
var last_activation_msec:
	get: return host.last_activation_msec
	set(value): host.last_activation_msec = value
var last_activation_text:
	get: return host.last_activation_text
	set(value): host.last_activation_text = value
var faced_label:
	get: return host.faced_label
	set(value): host.faced_label = value
var faced_id:
	get: return host.faced_id
	set(value): host.faced_id = value
var faced_announced_id:
	get: return host.faced_announced_id
	set(value): host.faced_announced_id = value
var last_announce_text:
	get: return host.last_announce_text
	set(value): host.last_announce_text = value
var last_announce_msec:
	get: return host.last_announce_msec
	set(value): host.last_announce_msec = value
var cook_half_announced:
	get: return host.cook_half_announced
	set(value): host.cook_half_announced = value
var speech_spoken_count:
	get: return host.speech_spoken_count
	set(value): host.speech_spoken_count = value

func _quit_clean(...args: Array):
	return host.callv("_quit_clean", args)
func _load_settings(...args: Array):
	return host.speech_system.callv("_load_settings", args)
func _save_settings(...args: Array):
	return host.speech_system.callv("_save_settings", args)
func _apply_settings(...args: Array):
	return host.speech_system.callv("_apply_settings", args)
func _bound_key(...args: Array):
	return host.callv("_bound_key", args)
func _key_name(...args: Array):
	return host.callv("_key_name", args)
func _action_for_key(...args: Array):
	return host.callv("_action_for_key", args)
func _refresh_keybind_labels(...args: Array):
	return host.callv("_refresh_keybind_labels", args)
func _open_keybinds(...args: Array):
	return host.callv("_open_keybinds", args)
func speak(...args: Array):
	return host.speech_system.callv("speak", args)
func stop_current_speech(...args: Array):
	return host.speech_system.callv("stop_current_speech", args)
func set_speech_enabled(...args: Array):
	return host.speech_system.callv("set_speech_enabled", args)
func announce(...args: Array):
	return host.speech_system.callv("announce", args)
func surface_at(...args: Array):
	return host.world_system.callv("surface_at", args)
func ground_top(...args: Array):
	return host.world_system.callv("ground_top", args)
func _overlapping_solid(...args: Array):
	return host.world_system.callv("_overlapping_solid", args)
func _depenetrate(...args: Array):
	return host.world_system.callv("_depenetrate", args)
func _build_world_data(...args: Array):
	return host.world_system.callv("_build_world_data", args)
func _refresh_interactable_visuals(...args: Array):
	return host.world_system.callv("_refresh_interactable_visuals", args)
func _build_campfire_visual(...args: Array):
	return host.world_system.callv("_build_campfire_visual", args)
func _refresh_placed_visuals(...args: Array):
	return host.world_system.callv("_refresh_placed_visuals", args)
func _is_dying(...args: Array):
	return host.menu_system.callv("_is_dying", args)
func _entry_text(...args: Array):
	return host.menu_system.callv("_entry_text", args)
func _visible_panel(...args: Array):
	return host.menu_system.callv("_visible_panel", args)
func _panel_entries(...args: Array):
	return host.menu_system.callv("_panel_entries", args)
func _focus_entry(...args: Array):
	return host.menu_system.callv("_focus_entry", args)
func _focus_owner_valid(...args: Array):
	return host.menu_system.callv("_focus_owner_valid", args)
func _focus_guard(...args: Array):
	return host.menu_system.callv("_focus_guard", args)
func all_panels(...args: Array):
	return host.menu_system.callv("all_panels", args)
func hide_panels(...args: Array):
	return host.menu_system.callv("hide_panels", args)
func show_panel(...args: Array):
	return host.menu_system.callv("show_panel", args)
func _open_options(...args: Array):
	return host.menu_system.callv("_open_options", args)
func _open_help(...args: Array):
	return host.menu_system.callv("_open_help", args)
func _fit_all_panels(...args: Array):
	return host.menu_system.callv("_fit_all_panels", args)
func show_menu(...args: Array):
	return host.menu_system.callv("show_menu", args)
func return_to_menu(...args: Array):
	return host.menu_system.callv("return_to_menu", args)
func any_panel_open(...args: Array):
	return host.menu_system.callv("any_panel_open", args)
func spoken_map(...args: Array):
	return host.menu_system.callv("spoken_map", args)
func _refresh_log_panel(...args: Array):
	return host.menu_system.callv("_refresh_log_panel", args)
func _open_whats_new(...args: Array):
	return host.menu_system.callv("_open_whats_new", args)
func _close_whats_new(...args: Array):
	return host.menu_system.callv("_close_whats_new", args)
func generate_pin(...args: Array):
	return host.network_system.callv("generate_pin", args)
func spoken_pin(...args: Array):
	return host.network_system.callv("spoken_pin", args)
func host_lan_address(...args: Array):
	return host.network_system.callv("host_lan_address", args)
func discovery_packet(...args: Array):
	return host.network_system.callv("discovery_packet", args)
func decode_discovery_packet(...args: Array):
	return host.network_system.callv("decode_discovery_packet", args)
func validate_pin(...args: Array):
	return host.network_system.callv("validate_pin", args)
func start_discovery_broadcast(...args: Array):
	return host.network_system.callv("start_discovery_broadcast", args)
func stop_discovery(...args: Array):
	return host.network_system.callv("stop_discovery", args)
func start_host(...args: Array):
	return host.network_system.callv("start_host", args)
func cancel_join(...args: Array):
	return host.network_system.callv("cancel_join", args)
func start_pin_search(...args: Array):
	return host.network_system.callv("start_pin_search", args)
func start_join(...args: Array):
	return host.network_system.callv("start_join", args)
func _tick_join_timeout(...args: Array):
	return host.network_system.callv("_tick_join_timeout", args)
func _on_connection_failed(...args: Array):
	return host.network_system.callv("_on_connection_failed", args)
func _enter_game(...args: Array):
	return host.network_system.callv("_enter_game", args)
func apply_action(...args: Array):
	return host.network_system.callv("apply_action", args)
func _do_gather(...args: Array):
	return host.network_system.callv("_do_gather", args)
func state_dict(...args: Array):
	return host.network_system.callv("state_dict", args)
func apply_state(...args: Array):
	return host.network_system.callv("apply_state", args)
func _after_state_change(...args: Array):
	return host.network_system.callv("_after_state_change", args)
func _sync_cooking_sound(...args: Array):
	return host.network_system.callv("_sync_cooking_sound", args)
func chat_rpc(...args: Array):
	return host.network_system.callv("chat_rpc", args)
func _save_game(...args: Array):
	return host.network_system.callv("_save_game", args)
func _load_save(...args: Array):
	return host.network_system.callv("_load_save", args)
func compass_name(...args: Array):
	return host.input_system.callv("compass_name", args)
func scan_surroundings(...args: Array):
	return host.input_system.callv("scan_surroundings", args)
func scan_text(...args: Array):
	return host.input_system.callv("scan_text", args)
func status_readout(...args: Array):
	return host.input_system.callv("status_readout", args)
func _refresh_fire_panel(...args: Array):
	return host.menu_system.callv("_refresh_fire_panel", args)
func _refresh_inv_panel(...args: Array):
	return host.menu_system.callv("_refresh_inv_panel", args)
func _input(...args: Array):
	return host.callv("_input", args)
func _unhandled_input(...args: Array):
	return host.callv("_unhandled_input", args)
func interact(...args: Array):
	return host.input_system.callv("interact", args)
func _process(...args: Array):
	return host.callv("_process", args)
func _try_move(...args: Array):
	return host.input_system.callv("_try_move", args)
func _update_faced(...args: Array):
	return host.input_system.callv("_update_faced", args)
func _update_hud(...args: Array):
	return host.input_system.callv("_update_hud", args)

func _run_selftest() -> void:
	var counts = [0, 0]  # [passed, failed]; array so lambda captures by reference
	var check = func(name: String, cond: bool) -> void:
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
	var ev = f.tick(Core.COOK_SECONDS + 1.0)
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
	var burn_ev = f2.tick(Core.FIRE_SECONDS + 1.0, inv3)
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
	var saved_inv_count = inv.count("puffball")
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
	check.call("menu has five buttons plus version link", menu_buttons.size() == 6)
	var labels_ok = true
	var signals_ok = true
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
	var help_buttons = help_box.find_children("", "Button", true, false).size()
	var gps_buttons = gps_box.find_children("", "Button", true, false).size()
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
	var esc = InputEventKey.new()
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
	var pin = generate_pin()
	check.call("pin is six digits", pin.length() == 6 and pin.is_valid_int())
	check.call("spoken pin digit friendly", spoken_pin("123456") == "1 2 3 4 5 6")
	var decoded = decode_discovery_packet(discovery_packet("123456", DEFAULT_PORT))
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
	check.call("short pin refused without search", not searching and last_spoken.begins_with("Enter exactly 6 PIN digits"))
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
	var facing_count = 0
	var progress_count = 0
	var ready_count = 0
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
	var prior_speech_for_boil = speech_enabled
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
	var prior_amount = announce_amount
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
	var prior_speech_enabled = speech_enabled
	set_speech_enabled(true)
	var option_labels: Array[String] = []
	for b in options_panel.find_children("", "Button", true, false):
		option_labels.append(b.text)
	check.call("options has speech on toggle", option_labels.has("Speech: On."))
	check.call("options has no speech voice button", not option_labels.has("Speech voice."))
	check.call("options keeps test speech", option_labels.has("Test speech."))
	var option_slider_names: Array[String] = []
	for option_slider in options_panel.find_children("", "HSlider", true, false):
		option_slider_names.append(option_slider.accessibility_name)
	check.call("options keeps speech rate volume", option_slider_names.has("Speech rate.") and option_slider_names.has("Speech volume."))
	check.call("options has stop current speech K", option_labels.has("Stop current speech (K)."))
	check.call("options has no ambiguous stop speech", not option_labels.has("Stop speech."))
	var spoken_before = speech_spoken_count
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
	var k_event = InputEventKey.new()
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
	# Removed Speech Voice selection sanitizes old settings; speech
	# itself remains and uses the default system voice with no
	# voice-list enumeration in game code (static grep in report).
	var voice_cfg = ConfigFile.new()
	voice_cfg.load(SETTINGS_PATH)
	voice_cfg.set_value("s", "speech_voice_id", "old-selftest-voice")
	voice_cfg.save(SETTINGS_PATH)
	_save_settings()
	var voice_cfg_after = ConfigFile.new()
	voice_cfg_after.load(SETTINGS_PATH)
	check.call("old speech voice setting sanitized", not voice_cfg_after.has_section_key("s", "speech_voice_id"))

	# Focus-loss regression: rapid Enter must never deselect a menu, and
	# null focus in any panel recovers by keyboard alone, no mouse.
	set_speech_enabled(true)
	var reset_lock = func() -> void:
		activation_lock_until_msec = 0
		last_activation_msec = Time.get_ticks_msec() - 1000
		last_activation_text = ""
	var burst = func() -> bool:
		# 20 rapid Enter activations on whatever entry has focus.
		for i in 20:
			var owner = get_viewport().gui_get_focus_owner()
			if owner is Button:
				(owner as Button).pressed.emit()
			elif _visible_panel() != null:
				return false
			else:
				break
			var p2 = _visible_panel()
			if p2 != null and not _focus_owner_valid(p2):
				return false
		return true
	var focus_text = func(panel: Control, text: String) -> bool:
		for e in _panel_entries(panel):
			if _entry_text(e).begins_with(text):
				return _focus_entry(panel, e, true)
		return false
	var owner_text = func() -> String:
		var owner = get_viewport().gui_get_focus_owner()
		return _entry_text(owner) if owner != null else ""
	var make_key = func(k: int) -> InputEventKey:
		var e = InputEventKey.new()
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
	var null_panels = [
		[menu_panel, "Join Game."], [join_panel, "Cancel Join (Escape)."],
		[options_panel, "Speech rate."], [pause_panel, "Resume (Escape)."],
		[fire_panel, "Close campfire menu (Escape)."], [inv_panel, "Close inventory (Escape)."],
		[chat_panel, "Chat message."], [help_panel, "Close help (H or Escape)."],
		[gps_panel, "GPS: Camp."], [log_panel, "Close announcement log (Escape)."],
		[whats_new_panel, "Close what's new (Escape)."],
	]
	var null_key_ok = true
	var null_frame_ok = true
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
	var enter_release = InputEventKey.new()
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
	var amount_before = announce_amount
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
	check.call("rapid escape after close opens pause", pause_panel.visible and owner_text.call() == "Resume (Escape).")
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape pause resumes after rapid route", not any_panel_open())
	reset_lock.call()
	_input(make_key.call(KEY_ESCAPE))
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
	var esc_panels = [
		[inv_panel, "Close inventory (Escape)."], [fire_panel, "Close campfire menu (Escape)."],
		[gps_panel, "Close GPS (Escape)."], [log_panel, "Close announcement log (Escape)."],
		[chat_panel, "Close chat (Escape)."], [pause_panel, "Resume (Escape)."],
	]
	var esc_close_ok = true
	var h_return_ok = true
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
	var help_all = " ".join(help_texts)
	var key_tokens = ["W, A, S, D", "Q and E", "Left and Right", "Up and Down", "Space key", "F key", "N key or Tab", "G key", "M key", "J key", "L key", "K key", "I key", "T key", "C key", "P key", "B key", "R key", "X key", "V key", "Enter key", "Escape key", "H key"]
	var help_keys_ok = true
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
	var approach_ok = 0
	var approach_total = 0
	for it in stones:
		var c: Vector3 = it["pos"]
		for ai in 8:
			for chunk in [0.07, 0.21, 0.7]:
				var dir = Vector2(cos(TAU * ai / 8.0), sin(TAU * ai / 8.0))
				player_pos = Vector3(c.x + dir.x * 2.4, 0.0, c.z + dir.y * 2.4)
				player_pos.y = ground_top(player_pos.x, player_pos.z)
				_depenetrate()
				var travelled = 0.0
				while travelled < 3.2:
					_try_move(Vector3(-dir.x, 0, -dir.y) * chunk)
					player_pos.y = ground_top(player_pos.x, player_pos.z)
					_depenetrate()  # as _process does every frame
					travelled += chunk
				approach_total += 1
				var free_now = _overlapping_solid(player_pos).is_empty()
				var before_escape = player_pos
				# Escape route must exist in some direction (turning is
				# always available); reverse alone may face a step down
				# taken on the way in.
				var escaped = false
				for ei in 8:
					player_pos = before_escape
					var edir = Vector2(cos(TAU * ei / 8.0), sin(TAU * ei / 8.0))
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
	var jump_ok = 0
	for it in stones:
		var c2: Vector3 = it["pos"]
		var dir2 = Vector2(0.7071, 0.7071)
		player_pos = Vector3(c2.x + dir2.x * 2.0, 0.0, c2.z + dir2.y * 2.0)
		player_pos.y = ground_top(player_pos.x, player_pos.z)
		_depenetrate()
		vel_y = 4.6
		for step_i in 90:
			_try_move(Vector3(-dir2.x, 0, -dir2.y) * 0.07)
			vel_y = maxf(vel_y - 14.0 * 0.016, -18.0)
			player_pos.y += vel_y * 0.016
			var support = ground_top(player_pos.x, player_pos.z)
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
	var solid_ok = 0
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
		var dist_c = Vector2(player_pos.x - target.x, player_pos.z - target.z).length()
		if _overlapping_solid(player_pos).is_empty() and dist_c > 0.55:
			var slide_before = player_pos
			_try_move(Vector3(0, 0, 0.8))
			if player_pos.distance_to(slide_before) > 0.2:
				solid_ok += 1
	check.call("tree bush campfire solid with slide escape", solid_ok == solid_targets.size())
	# Forced overlap recovery for each solid type, spoken once.
	var depen_before = depenetration_count
	last_depenetrate_announce_msec = -100000
	last_announce_text = ""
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
	var sync_state = state_dict()
	sync_state["placed"] = {"0,1,0": "stone_block"}
	apply_state(sync_state)
	check.call("sync placed block onto player depenetrates", _overlapping_solid(player_pos).is_empty())
	placed.clear()
	_refresh_placed_visuals()
	# Placing a block inside a rock is refused, inventory kept.
	inv = Core.Inventory.new()
	inv.add("plank_block")
	var rock_key = "%d,%d,%d" % [int(round(rock0.x)), int(round(rock0.y)), int(round(rock0.z))]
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
	var tree_id = str(trees[0]["id"])
	var wood_before = inv.count("firewood")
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
	var removed_node_null = true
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
	var crash_text = ""
	if FileAccess.file_exists(CRASH_LOG_PATH):
		var cf = FileAccess.open(CRASH_LOG_PATH, FileAccess.READ)
		if cf:
			crash_text = cf.get_as_text()
	check.call("crash log flushed gather no pin chat", crash_text.contains("action gather") and crash_text.contains("clean_exit=false") and not crash_text.contains("LAN PIN"))
	# Soak: movement, gather, menu cycles; no overlap, capped logs.
	var rng_soak = RandomNumberGenerator.new()
	rng_soak.seed = 99
	player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
	for i in 2000:
		var a = rng_soak.randf_range(0.0, TAU)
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
	var kb_settings_snapshot = ""
	var kb_settings_existed = FileAccess.file_exists(SETTINGS_PATH)
	if kb_settings_existed:
		var sf = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if sf:
			kb_settings_snapshot = sf.get_as_text()
	var kb_profiles_snapshot = ""
	var kb_profiles_existed = FileAccess.file_exists(keybind_settings.PROFILES_PATH)
	if kb_profiles_existed:
		var pf = FileAccess.open(keybind_settings.PROFILES_PATH, FileAccess.READ)
		if pf:
			kb_profiles_snapshot = pf.get_as_text()
	keybind_settings.reset_to_defaults()
	_refresh_keybind_labels()
	check.call("keybind settings separate node script", host.has_node("KeybindSettings") and host.get_node("KeybindSettings").get_script().resource_path == "res://scripts/settings/keybind_settings.gd")
	check.call("keybind panel separate scene node script", keybind_panel.name == "KeybindSettingsPanel" and keybind_panel.get_script().resource_path == "res://scripts/menus/keybind_settings_panel.gd" and keybind_panel.scene_file_path == "res://scenes/menus/keybind_settings_panel.tscn")
	check.call("refactor system nodes separate scripts", host.get_node("MenuSystem").get_script().resource_path == "res://scripts/menus/menu_system.gd" and host.get_node("WorldSystem").get_script().resource_path == "res://scripts/world/world_system.gd" and host.get_node("SpeechSystem").get_script().resource_path == "res://scripts/systems/speech_system.gd" and host.get_node("NetworkSystem").get_script().resource_path == "res://scripts/systems/network_system.gd" and host.get_node("InputSystem").get_script().resource_path == "res://scripts/systems/input_system.gd" and host.get_node("TestRunner").get_script().resource_path == "res://scripts/tests/test_runner.gd")
	var menu_scenes_ok = true
	for panel in [menu_panel, join_panel, options_panel, pause_panel, fire_panel, inv_panel, chat_panel, help_panel, gps_panel, log_panel]:
		if not panel.scene_file_path.begins_with("res://scenes/menus/") or not panel.get_script().resource_path.begins_with("res://scripts/menus/"):
			menu_scenes_ok = false
	check.call("every menu separate scene node script", menu_scenes_ok)
	check.call("world asset nodes separate scripts", host.get_node("WorldSystem/Lake").get_script().resource_path == "res://scripts/world/assets/lake_asset.gd" and host.get_node("WorldSystem/Campfire").get_script().resource_path == "res://scripts/world/assets/campfire_asset.gd" and host.get_node("WorldSystem/Partner").get_script().resource_path == "res://scripts/world/assets/partner_asset.gd" and host.get_node("WorldSystem/PlayerCamera").get_script().resource_path == "res://scripts/world/assets/player_camera_asset.gd" and interactables[0]["node"].get_script().resource_path.begins_with("res://scripts/world/assets/"))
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
	# Princeton OIT game accessibility: AccessKit name/role/value,
	# panel headings, native controls, visible focus, focus chain,
	# slider values, form labels/instructions, specific errors,
	# text scaling with scrolling panels.
	check.call("accesskit support enabled", int(ProjectSettings.get_setting("accessibility/general/accessibility_support", 0)) == 1)
	_refresh_inv_panel()
	_refresh_fire_panel()
	var acc_panels_ok = true
	var acc_entries_ok = true
	var acc_focus_ok = true
	for acc_panel in all_panels():
		show_panel(acc_panel)
		if acc_panel.accessibility_name == "" or acc_panel.accessibility_description == "":
			acc_panels_ok = false
		var acc_title = acc_panel.get_node_or_null("Center/Panel/Scroll/Box/Title") as Label
		if acc_title == null or acc_title.accessibility_name == "":
			acc_panels_ok = false
		for acc_entry in _panel_entries(acc_panel):
			if acc_entry.accessibility_name == "" or acc_entry.accessibility_description == "":
				acc_entries_ok = false
			if acc_entry is Button and acc_entry.accessibility_name != acc_entry.text:
				acc_entries_ok = false
			if acc_entry is HSlider and not acc_entry.accessibility_description.contains("Value"):
				acc_entries_ok = false
			if acc_entry is LineEdit and not acc_entry.accessibility_description.contains("Text field"):
				acc_entries_ok = false
			if str(acc_entry.focus_next) == "" or str(acc_entry.focus_previous) == "":
				acc_focus_ok = false
			if acc_entry is Button:
				var acc_style = acc_entry.get_theme_stylebox("focus") as StyleBoxFlat
				if acc_style == null or acc_style.border_width_left < 3:
					acc_focus_ok = false
	check.call("princeton panel headings accessible names", acc_panels_ok)
	check.call("princeton every focusable name role value", acc_entries_ok)
	check.call("princeton visible focus and tab chain", acc_focus_ok)
	check.call("princeton form labels instructions", host.ip_input.accessibility_name == "Host address." and host.pin_input.accessibility_description.contains("6-digit") and chat_input.accessibility_name == "Chat message." and keybind_panel.profile_input.accessibility_description.contains("saves the profile"))
	check.call("princeton live status regions", announce_label.accessibility_live == 1 and host.join_status_label.accessibility_live == 1)
	show_panel(options_panel)
	var acc_sliders = options_panel.find_children("", "HSlider", true, false)
	var acc_rate: HSlider = null
	var acc_text_size: HSlider = null
	for acc_s in acc_sliders:
		if acc_s.accessibility_name == "Speech rate.":
			acc_rate = acc_s
		if acc_s.accessibility_name == "Text size.":
			acc_text_size = acc_s
	check.call("princeton text size slider present", acc_text_size != null)
	if acc_rate:
		acc_rate.grab_focus()
	check.call("princeton slider focus speaks name value", acc_rate != null and last_spoken.contains("Speech rate.") and last_spoken.contains("Value"))
	if acc_text_size:
		acc_text_size.grab_focus()
		acc_text_size.value = 1.2
	check.call("princeton text size scales ui", acc_text_size != null and absf(host.text_scale - 1.2) < 0.01 and absf(get_tree().root.content_scale_factor - 1.2) < 0.01 and last_spoken.contains("120 percent"))
	if acc_text_size:
		acc_text_size.value = 1.0
	start_pin_search("12")
	check.call("princeton pin error specific unchanged", last_spoken.contains("exactly 6 PIN digits") and last_spoken.contains("No search started") and last_spoken.contains("nothing changed"))
	var acc_empty_profile: Dictionary = keybind_settings.save_profile("   ")
	check.call("princeton profile error specific unchanged", not bool(acc_empty_profile["ok"]) and str(acc_empty_profile["message"]).contains("unchanged"))
	show_panel(help_panel)
	var acc_help_text = " ".join(help_box.find_children("", "Button", true, false).map(func(b: Variant) -> String: return b.text))
	check.call("princeton help accessibility entry", acc_help_text.contains("only selected item is spoken") and acc_help_text.contains("Text size"))

	# v0.8.2 version/build link and What's new popup: explicit
	# keyboard acceptance routes, not only code-text presence.
	if not speech_enabled:
		set_speech_enabled(true)
	in_game = false
	reset_lock.call()
	show_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	var version_entries = _panel_entries(menu_panel)
	var version_entry_names: Array[String] = []
	for version_entry in version_entries:
		version_entry_names.append(_entry_text(version_entry))
	var version_rect = version_link_button.get_global_rect()
	var announce_rect = announce_label.get_global_rect()
	var version_focus_style = version_link_button.get_theme_stylebox("focus") as StyleBoxFlat
	check.call("version info single source v0.8.2 build 10", version_info.VERSION == "0.8.2" and version_info.BUILD == 10 and version_info.TAG == "v0.8.2" and version_info.display_text() == "Version 0.8.2 · Build 10.")
	check.call("version link bottom right clear of announcement", version_link_button.anchor_left == 1.0 and version_link_button.anchor_right == 1.0 and version_link_button.anchor_top == 1.0 and version_link_button.anchor_bottom == 1.0 and version_link_button.offset_right < 0.0 and version_link_button.offset_bottom < 0.0 and not version_rect.intersects(announce_rect))
	check.call("version link after exit in menu order", version_entry_names == ["New Game.", "Join Game.", "Options.", "Help (H).", "Exit game.", "Version 0.8.2 · Build 10."] and menu_buttons[4].text == "Exit game." and menu_buttons[5] == version_link_button)
	check.call("version link accessible name role value focus", version_link_button.accessibility_name == "Version 0.8.2 · Build 10." and version_link_button.accessibility_description.contains("Link button") and version_link_button.accessibility_description.contains("version 0.8.2, build 10") and version_focus_style != null and version_focus_style.border_width_left >= 3)
	var whats_new_text = " ".join(version_info.whats_new_entries())
	check.call("whats new v0.8.2 layout restore voice announcement", version_info.whats_new_entries().size() == 7 and whats_new_text.contains("0.8.2, Build 10") and whats_new_text.contains("layout fills") and whats_new_text.contains("taskbar") and whats_new_text.contains("Alt-Tab") and whats_new_text.contains("Focus returns") and whats_new_text.contains("all changes since the last update") and whats_new_text.contains("Removed the Speech Voice button") and whats_new_text.contains("default system voice") and whats_new_text.contains("Removed the large bottom announcement bar") and not whats_new_text.contains("Win98"))
	# Plain-text changelog since last update on device.
	var changelog_skipped = version_info.changelog_text("0.7.0")
	var changelog_from_080 = version_info.changelog_text("0.8.0")
	var changelog_same = version_info.changelog_text("0.8.2")
	var changelog_unknown = version_info.changelog_text("")
	check.call("changelog skipped versions grouped", changelog_skipped.contains("Version 0.8.0") and changelog_skipped.contains("Version 0.8.1") and changelog_skipped.contains("Version 0.8.2") and changelog_skipped.contains("Added:") and changelog_skipped.contains("Improved:") and changelog_skipped.contains("Fixed:") and changelog_skipped.contains("Removed: The Speech Voice button") and changelog_skipped.contains("Removed: The large bottom announcement bar") and changelog_skipped.contains("Restored: The earlier announcement display"))
	check.call("changelog since 0.8.0 excludes 0.8.0", not changelog_from_080.contains("Version 0.8.0") and changelog_from_080.contains("Version 0.8.1") and changelog_from_080.contains("Version 0.8.2"))
	check.call("changelog same version no new", changelog_same.contains("No new additions since the last update") and changelog_same.contains("Version 0.8.2"))
	check.call("changelog unknown current only", changelog_unknown.contains("Previous version unknown") and changelog_unknown.contains("Version 0.8.2") and not changelog_unknown.contains("Version 0.8.1"))
	var changelog_banned = [".gd", ".ps1", ".exe", ".txt", "scripts/", "function", "SHA", "hash", "TableLayout", "WS_MINIMIZEBOX", "user://"]
	var changelog_plain = true
	for banned in changelog_banned:
		if changelog_skipped.contains(banned):
			changelog_plain = false
	check.call("changelog plain no code file refs", changelog_plain)
	var changelog_cfg_path = "user://lakesong_changelog_test.cfg"
	var changelog_record_path = "user://lakesong-previous-version-test.txt"
	var changelog_doc_path = "user://LakeSong-changes-test.txt"
	for test_path in [changelog_cfg_path, changelog_record_path, changelog_doc_path]:
		if FileAccess.file_exists(test_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var record_file = FileAccess.open(changelog_record_path, FileAccess.WRITE)
	record_file.store_string("v0.8.0\n")
	record_file.close()
	version_info.settings_path_override = changelog_cfg_path
	version_info.updater_record_path_override = changelog_record_path
	version_info.changelog_path_override = changelog_doc_path
	check.call("changelog tracking updater record", version_info.record_launch() == "0.8.0" and version_info.previous_version == "0.8.0")
	check.call("changelog tracking same relaunch retains previous", version_info.record_launch() == "0.8.0")
	var changelog_opened_path = [""]
	version_info.shell_open_override = func(path: String) -> bool:
		changelog_opened_path[0] = path
		return true
	var changelog_open_result: Dictionary = version_info.open_changelog()
	var changelog_doc_text = FileAccess.get_file_as_string(changelog_doc_path)
	check.call("changelog open mock writes grouped txt", bool(changelog_open_result["ok"]) and changelog_opened_path[0] == changelog_doc_path and changelog_doc_text.contains("Version 0.8.1") and changelog_doc_text.contains("Version 0.8.2") and not changelog_doc_text.contains("Version 0.8.0"))
	version_info.shell_open_override = func(_path: String) -> bool: return false
	var changelog_error_result: Dictionary = version_info.open_changelog()
	check.call("changelog open error reported", not bool(changelog_error_result["ok"]) and str(changelog_error_result["message"]).contains("could not be opened"))
	version_info.shell_open_override = Callable()
	version_info.settings_path_override = ""
	version_info.updater_record_path_override = ""
	version_info.changelog_path_override = ""
	version_info.previous_version = ""
	# Down from Exit game reaches link and speaks selected item only;
	# Up returns to Exit game.
	reset_lock.call()
	focus_text.call(menu_panel, "Exit game.")
	Input.parse_input_event(make_key.call(KEY_DOWN))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("down exit reaches version link speaks", get_viewport().gui_get_focus_owner() == version_link_button and last_spoken == "Version 0.8.2 · Build 10.")
	Input.parse_input_event(make_key.call(KEY_UP))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("up version returns exit speaks", owner_text.call() == "Exit game." and last_spoken == "Exit game.")
	# Tab / Shift+Tab logical order includes link both ways and wraps.
	Input.parse_input_event(make_key.call(KEY_TAB))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("tab exit reaches version link", get_viewport().gui_get_focus_owner() == version_link_button)
	var shift_tab = InputEventKey.new()
	shift_tab.keycode = KEY_TAB
	shift_tab.shift_pressed = true
	shift_tab.pressed = true
	Input.parse_input_event(shift_tab)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("shift tab version returns exit", owner_text.call() == "Exit game.")
	focus_text.call(menu_panel, "Version 0.8.2")
	Input.parse_input_event(make_key.call(KEY_TAB))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("tab version wraps new game", owner_text.call() == "New Game.")
	Input.parse_input_event(shift_tab)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("shift tab new game wraps version", get_viewport().gui_get_focus_owner() == version_link_button)
	# Focus guard: null focus recovers to intended version link by
	# key and by frame, without skipping to another entry.
	get_viewport().gui_release_focus()
	_input(make_key.call(KEY_DOWN))
	check.call("version link null focus key recovery no skip", menu_panel.visible and get_viewport().gui_get_focus_owner() == version_link_button)
	get_viewport().gui_release_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("version link null focus guard recovery", menu_panel.visible and get_viewport().gui_get_focus_owner() == version_link_button)
	# Enter opens popup, title/version announced, first entry focused;
	# Escape closes one level and returns focus/speech to link.
	reset_lock.call()
	Input.parse_input_event(make_key.call(KEY_ENTER))
	var version_enter_release = InputEventKey.new()
	version_enter_release.keycode = KEY_ENTER
	version_enter_release.pressed = false
	Input.parse_input_event(version_enter_release)
	await get_tree().process_frame
	await get_tree().process_frame
	var whats_new_entries = _panel_entries(whats_new_panel)
	check.call("enter version opens whats new focused", whats_new_panel.visible and whats_new_entries.size() == 9 and get_viewport().gui_get_focus_owner() == whats_new_entries[0] and last_spoken == "What's new in this update. Version 0.8.2 · Build 10.")
	check.call("whats new heading entries close accessible", whats_new_panel.accessibility_name == "What's new in this update panel." and whats_new_box.get_node("Title").text == "What's new in this update" and _entry_text(whats_new_entries[-1]) == "Close what's new (Escape)." and whats_new_entries[0].accessibility_description.contains("What's new entry"))
	var changelog_link = whats_new_entries[-2]
	check.call("changelog link accessible", _entry_text(changelog_link).begins_with("Open all changes") and changelog_link.accessibility_name.begins_with("Open all changes") and changelog_link.accessibility_description.contains("Link button") and changelog_link.accessibility_description.contains("plain text document"))
	version_info.changelog_path_override = "user://LakeSong-changes-link-test.txt"
	version_info.shell_open_override = func(_path: String) -> bool: return true
	reset_lock.call()
	focus_text.call(whats_new_panel, "Open all changes")
	Input.parse_input_event(make_key.call(KEY_ENTER))
	var changelog_enter_release = InputEventKey.new()
	changelog_enter_release.keycode = KEY_ENTER
	changelog_enter_release.pressed = false
	Input.parse_input_event(changelog_enter_release)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("changelog link enter opens focus returns", whats_new_panel.visible and get_viewport().gui_get_focus_owner() == changelog_link and last_spoken.contains("Opened all changes"))
	version_info.shell_open_override = func(_path: String) -> bool: return false
	reset_lock.call()
	(changelog_link as Button).pressed.emit()
	await get_tree().process_frame
	check.call("changelog link error announced focus returns", get_viewport().gui_get_focus_owner() == changelog_link and last_spoken.contains("could not be opened"))
	version_info.shell_open_override = Callable()
	version_info.changelog_path_override = ""
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape whats new returns version focus", menu_panel.visible and get_viewport().gui_get_focus_owner() == version_link_button and last_spoken == "Version 0.8.2 · Build 10.")
	# Space opens; Close button returns focus to link.
	reset_lock.call()
	Input.parse_input_event(make_key.call(KEY_SPACE))
	var version_space_release = InputEventKey.new()
	version_space_release.keycode = KEY_SPACE
	version_space_release.pressed = false
	Input.parse_input_event(version_space_release)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("space version opens whats new", whats_new_panel.visible and _focus_owner_valid(whats_new_panel))
	reset_lock.call()
	focus_text.call(whats_new_panel, "Close what's new (Escape).")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("close whats new returns version focus", menu_panel.visible and get_viewport().gui_get_focus_owner() == version_link_button and last_spoken == "Version 0.8.2 · Build 10.")
	# Mouse activation signal route opens same popup; H still only
	# toggles help and Escape from help returns to What's new.
	reset_lock.call()
	version_link_button.pressed.emit()
	check.call("mouse signal version opens whats new", whats_new_panel.visible and _focus_owner_valid(whats_new_panel))
	_input(make_key.call(KEY_H))
	check.call("H from whats new opens help only", help_panel.visible and not whats_new_panel.visible)
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape help returns whats new", whats_new_panel.visible and _focus_owner_valid(whats_new_panel))
	_input(make_key.call(KEY_ESCAPE))
	check.call("escape whats new after help returns link", menu_panel.visible and get_viewport().gui_get_focus_owner() == version_link_button)
	print("VERSIONLINK text=%s entries=%s owner=%s whats_new=%d" % [version_link_button.text, str(version_entry_names), owner_text.call(), version_info.whats_new_entries().size()])

	# Audio repair: procedural streams have audible amplitude/length,
	# players are in tree on unmuted Master, cues trigger playback,
	# invalid sound volume sanitizes, explicit zero remains mute.
	var audio_streams_ok = true
	var audio_peak_min = 1.0
	for audio_name in ["ui_move", "ui_select", "step_grass", "step_dirt", "scan", "gather", "beacon", "test_sound", "boiling_loop"]:
		var audio_stream: AudioStreamWAV = audio.streams.get(audio_name)
		if audio_stream == null or audio_stream.data.size() < 2000 or audio_stream.mix_rate != 22050 or audio_stream.format != AudioStreamWAV.FORMAT_16_BITS:
			audio_streams_ok = false
			continue
		var audio_peak = 0
		for audio_i in range(0, audio_stream.data.size(), 2):
			audio_peak = maxi(audio_peak, absi(audio_stream.data.decode_s16(audio_i)))
		audio_peak_min = minf(audio_peak_min, float(audio_peak) / 32767.0)
		if audio_peak < 3000:
			audio_streams_ok = false
	check.call("audio streams length format amplitude", audio_streams_ok)
	var audio_master = AudioServer.get_bus_index("Master")
	check.call("audio master bus unmuted zero db", audio_master >= 0 and not AudioServer.is_bus_mute(audio_master) and absf(AudioServer.get_bus_volume_db(audio_master)) < 0.01)
	var audio_players_ok = audio.players.size() == 10 and audio.boiling_player != null
	for audio_player in audio.players:
		if not audio_player.is_inside_tree() or audio_player.bus not in ["Effects", "Ping", "Music"] or audio_player.process_mode != Node.PROCESS_MODE_ALWAYS:
			audio_players_ok = false
	check.call("audio players in tree routed buses always", audio_players_ok)
	host.universal_volume = 0.8
	host.universal_enabled = true
	host.effects_volume = 1.0
	host.effects_enabled = true
	_apply_settings()
	var audio_play_before = audio.play_count
	for audio_cue in ["ui_move", "ui_select", "step_grass", "scan", "gather", "beacon", "test_sound"]:
		audio.play(audio_cue)
	check.call("audio cues trigger players nonzero volume", audio.play_count == audio_play_before + 7 and audio.last_play_name == "test_sound" and audio.last_player != null and audio.last_player.stream == audio.streams["test_sound"] and audio.last_player.bus == "Effects" and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	print("AUDIO peak_min=%.3f play_count=%d last=%s player_playing=%s volume_db=%.2f bus=%s" % [audio_peak_min, audio.play_count, audio.last_play_name, str(audio.last_player.playing if audio.last_player else false), audio.volume_db, str(audio_master)])
	show_panel(options_panel)
	var test_sound_found = false
	for options_entry in _panel_entries(options_panel):
		if _entry_text(options_entry) == "Test sound.":
			test_sound_found = true
			_focus_entry(options_panel, options_entry, true)
			reset_lock.call()
			(options_entry as Button).pressed.emit()
	check.call("options test sound keyboard entry plays", test_sound_found and audio.last_play_name == "test_sound" and last_spoken.contains("Universal 80 percent"))
	host.universal_volume = NAN
	_apply_settings()
	check.call("audio invalid universal volume sanitizes audible", absf(host.universal_volume - 0.8) < 0.01 and not AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	host.universal_volume = 0.0
	_apply_settings()
	check.call("audio explicit zero universal mute preserved", host.universal_volume == 0.0 and AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	host.universal_volume = 0.8
	_apply_settings()
	# Buses, routing, toggles, music, persistence.
	var audio_buses_ok = true
	for bus_name in ["Music", "Ping", "Effects"]:
		var bus_idx = AudioServer.get_bus_index(bus_name)
		if bus_idx < 0 or AudioServer.get_bus_send(bus_idx) != "Master":
			audio_buses_ok = false
	check.call("audio buses music ping effects send master", audio_buses_ok)
	audio.play("scan")
	var ping_routed = audio.last_player.bus == "Ping"
	audio.play("beacon")
	ping_routed = ping_routed and audio.last_player.bus == "Ping"
	audio.play("step_grass")
	check.call("audio ping effects routing", ping_routed and audio.last_player.bus == "Effects" and audio.boiling_player.bus == "Effects")
	check.call("audio music loop player", audio.music_player != null and audio.music_player.bus == "Music" and audio.music_player.stream == audio.streams["music_loop"] and audio.streams["music_loop"].loop_mode == AudioStreamWAV.LOOP_FORWARD)
	host.music_enabled = false
	host.ping_volume = 0.5
	_apply_settings()
	check.call("audio toggle mute and ping volume bus", AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ping")) - linear_to_db(0.4)) < 0.01)
	host.music_enabled = true
	host.ping_volume = 0.8
	_save_settings()
	host.music_volume = 0.1
	host.effects_enabled = false
	_load_settings()
	check.call("audio controls persist", absf(host.music_volume - 0.5) < 0.01 and host.effects_enabled and absf(host.universal_volume - 0.8) < 0.01)
	_apply_settings()

	# Repair: in-game Escape -> visible pause -> Options -> return ->
	# resume, through real _input routing even immediately after a
	# prior activation. Main-menu Options route still works.
	in_game = true
	hide_panels()
	last_activation_msec = Time.get_ticks_msec()
	activation_lock_until_msec = last_activation_msec + 180
	_input(make_key.call(KEY_ESCAPE))
	var repair_pause_labels: Array[String] = []
	for repair_entry in _panel_entries(pause_panel):
		repair_pause_labels.append(_entry_text(repair_entry))
	check.call("repair escape gameplay opens visible pause options route", pause_panel.visible and pause_panel.is_visible_in_tree() and repair_pause_labels == ["Resume (Escape).", "Options.", "Save game.", "Save and exit to menu."] and owner_text.call() == "Resume (Escape)." and last_spoken == "Resume (Escape).")
	reset_lock.call()
	Input.parse_input_event(make_key.call(KEY_DOWN))
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("repair down pause reaches options speaks", owner_text.call() == "Options." and last_spoken == "Options.")
	Input.parse_input_event(make_key.call(KEY_ENTER))
	var repair_enter_release = InputEventKey.new()
	repair_enter_release.keycode = KEY_ENTER
	repair_enter_release.pressed = false
	Input.parse_input_event(repair_enter_release)
	await get_tree().process_frame
	await get_tree().process_frame
	check.call("repair enter pause options opens in game", options_panel.visible and _focus_owner_valid(options_panel) and options_back_button.text == "Back to pause menu (Escape).")
	_input(make_key.call(KEY_ESCAPE))
	check.call("repair escape options returns pause options entry", pause_panel.visible and owner_text.call() == "Options.")
	_input(make_key.call(KEY_ESCAPE))
	check.call("repair escape pause resumes announcement visible", not any_panel_open() and announce_label.visible)
	in_game = false
	reset_lock.call()
	show_menu()
	focus_text.call(menu_panel, "Options.")
	(get_viewport().gui_get_focus_owner() as Button).pressed.emit()
	check.call("repair main menu options still opens", options_panel.visible and options_back_button.text == "Back to main menu (Escape).")
	_input(make_key.call(KEY_ESCAPE))
	check.call("repair main options escape returns menu entry", menu_panel.visible and owner_text.call() == "Options.")
	# Readability: every panel entry wraps within its scroll width at
	# 80%, 100%, and 160% text; panels stay in viewport; announcement
	# backing is hidden under non-main panels and HUD has backing.
	var readability_ok = true
	var readability_detail = ""
	for repair_scale in [0.8, 1.0, 1.2, 1.4, 1.6]:
		host.text_scale = repair_scale
		_apply_settings()
		_fit_all_panels()
		await get_tree().process_frame
		await get_tree().process_frame
		var repair_viewport = get_viewport().get_visible_rect()
		for repair_panel in all_panels():
			show_panel(repair_panel)
			await get_tree().process_frame
			var repair_scroll = repair_panel.get_node_or_null("Center/Panel/Scroll") as ScrollContainer
			if repair_panel == keybind_panel:
				repair_scroll = repair_panel.get_node_or_null("Center/Panel/Scroll") as ScrollContainer
			if repair_scroll == null or repair_scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
				readability_ok = false
				readability_detail += " scroll:%s" % repair_panel.name
				continue
			var repair_panel_rect = (repair_panel.get_node("Center/Panel") as Control).get_global_rect()
			if repair_panel_rect.position.x < repair_viewport.position.x - 1.0 or repair_panel_rect.end.x > repair_viewport.end.x + 1.0 or repair_panel_rect.position.y < repair_viewport.position.y - 1.0 or repair_panel_rect.end.y > repair_viewport.end.y + 1.0:
				readability_ok = false
				readability_detail += " panelrect:%s:%s:%s" % [repair_panel.name, str(repair_panel_rect), str(repair_viewport)]
			if repair_panel != menu_panel and announce_label.visible:
				readability_ok = false
				readability_detail += " announce-overlap:%s" % repair_panel.name
			var repair_scroll_rect = repair_scroll.get_global_rect()
			if repair_scroll_rect.position.x < repair_viewport.position.x - 1.0 or repair_scroll_rect.end.x > repair_viewport.end.x + 1.0:
				readability_ok = false
				readability_detail += " scrollrect:%s:%s" % [repair_panel.name, str(repair_scroll_rect)]
			if repair_panel == menu_panel:
				var repair_version_rect = version_link_button.get_global_rect()
				var repair_announce_rect = announce_label.get_global_rect()
				var repair_hud_rect = hud_panel.get_global_rect()
				if repair_version_rect.position.x < repair_viewport.position.x - 1.0 or repair_version_rect.end.x > repair_viewport.end.x + 1.0 or repair_version_rect.end.y > repair_viewport.end.y + 1.0 or repair_version_rect.intersects(repair_announce_rect) or repair_panel_rect.intersects(repair_announce_rect):
					readability_ok = false
					readability_detail += " versionrect:%s:%s" % [str(repair_version_rect), str(repair_announce_rect)]
				if repair_hud_rect.position.x < repair_viewport.position.x - 1.0 or repair_hud_rect.end.x > repair_viewport.end.x + 1.0 or repair_announce_rect.position.x < repair_viewport.position.x - 1.0 or repair_announce_rect.end.x > repair_viewport.end.x + 1.0 or repair_announce_rect.end.y > repair_viewport.end.y + 1.0:
					readability_ok = false
					readability_detail += " hudannouncerect:%s:%s" % [str(repair_hud_rect), str(repair_announce_rect)]
			for repair_child in repair_panel.find_children("", "Control", true, false):
				if _is_dying(repair_child):
					continue
				if repair_child is Button:
					var repair_button = repair_child as Button
					if repair_button.autowrap_mode == TextServer.AUTOWRAP_OFF or repair_button.custom_minimum_size.x > repair_scroll.size.x + 1.0:
						readability_ok = false
						readability_detail += " button:%s:%s" % [repair_panel.name, repair_button.text.left(24)]
				elif repair_child is Label:
					var repair_label = repair_child as Label
					if repair_label.autowrap_mode == TextServer.AUTOWRAP_OFF or repair_label.custom_minimum_size.x > repair_scroll.size.x + 1.0:
						readability_ok = false
						readability_detail += " label:%s:%s" % [repair_panel.name, repair_label.text.left(24)]
				elif repair_child is LineEdit or repair_child is HSlider or repair_child is RichTextLabel:
					if (repair_child as Control).custom_minimum_size.x > repair_scroll.size.x + 1.0:
						readability_ok = false
						readability_detail += " field:%s" % repair_panel.name
				if repair_child != version_link_button and (repair_child is Button or repair_child is Label or repair_child is LineEdit or repair_child is HSlider or repair_child is RichTextLabel) and repair_scroll.is_ancestor_of(repair_child):
					var repair_child_rect = (repair_child as Control).get_global_rect()
					if repair_child_rect.size.x > repair_scroll_rect.size.x + 2.0 or repair_child_rect.position.x < repair_scroll_rect.position.x - 2.0 or repair_child_rect.end.x > repair_scroll_rect.end.x + 2.0:
						readability_ok = false
						readability_detail += " runoff:%s:%s:%s" % [repair_panel.name, repair_child.name, str(repair_child_rect)]
	host.text_scale = 1.0
	_apply_settings()
	_fit_all_panels()
	if not readability_ok:
		print("FAILDETAIL readability", readability_detail)
	check.call("repair menu text wraps panels viewport text sizes", readability_ok)
	var repair_max_text_ok = true
	for repair_text_panel in [help_panel, whats_new_panel]:
		for repair_text_entry in _panel_entries(repair_text_panel):
			if _entry_text(repair_text_entry).length() > 130:
				repair_max_text_ok = false
				print("FAILDETAIL long text ", _entry_text(repair_text_entry).length(), " ", _entry_text(repair_text_entry))
	check.call("repair help whatsnew entries shortened max 130", repair_max_text_ok)
	print("ANNOUNCE rect=%s parent=%s shadow=%s clip=%s" % [str(announce_label.get_global_rect()), announce_label.get_parent().get_class(), str(announce_label.get_theme_color("font_shadow_color")), str(announce_label.clip_contents)])
	check.call("announcement plain label restored wrap shadow", hud_panel != null and announce_label != null and announce_label.get_parent() is CanvasLayer and announce_label.autowrap_mode != TextServer.AUTOWRAP_OFF and announce_label.get_theme_color("font_shadow_color").a > 0.0 and announce_label.get_global_rect().end.y <= get_viewport().get_visible_rect().end.y + 1.0 and announce_label.get_global_rect().position.x == 18.0)
	show_panel(help_panel)
	check.call("repair announcement hidden under help no overlap", not announce_label.visible)
	hide_panels()
	check.call("repair announcement returns gameplay", announce_label.visible)
	print("READABILITY scales=0.8,1.0,1.2,1.4,1.6 detail=%s" % readability_detail)

	# Updater self-install: embedded payload installs/updates the
	# Win98 updater beside the exe, no manual extraction. Temp dirs.
	var ui = host.updater_installer
	var ui_base := ProjectSettings.globalize_path("user://updater_installer_test")
	for ui_sub in ["missing", "outdated", "locked"]:
		var ui_old := DirAccess.open(ui_base + "/" + ui_sub)
		if ui_old:
			for ui_f in ui_old.get_files():
				DirAccess.remove_absolute(ui_base + "/" + ui_sub + "/" + ui_f)
			DirAccess.remove_absolute(ui_base + "/" + ui_sub)
	DirAccess.remove_absolute(ui_base + "/not_a_dir")
	var ui_names := ["LakeSong-Updater.bat", "LakeSong-Updater.ps1", "LakeSong-Updater.vbs"]
	var ui_payload_ok := true
	for ui_n in ui_names:
		if ui._sha256_hex(ui.payload_bytes(ui_n)) != ui.payload_sha256(ui_n):
			ui_payload_ok = false
	check.call("updater payload embedded hashes", ui_payload_ok)
	var updater_ps1 = FileAccess.get_file_as_string("res://updater/LakeSong-Updater.ps1")
	var prompt_index = updater_ps1.find("Resolve-GodotFilesPrompt\n            Announce-Accessible")
	var invoke_index = updater_ps1.find("Invoke-Update", prompt_index)
	check.call("updater godot prompt first checkbox backup staging failure", prompt_index >= 0 and invoke_index > prompt_index and updater_ps1.contains("Do not mention this again.") and updater_ps1.contains("lakesong-updater-settings.json") and updater_ps1.contains("LakeSong-Godot-backup-") and updater_ps1.contains("LakeSong-Godot-staging.tmp") and updater_ps1.contains("Existing LakeSong-Godot files were left untouched") and updater_ps1.contains("Godot 4.7.2 standard") and updater_ps1.contains("Escape/X counts as explicit Not now") and updater_ps1.contains("Checking files") and updater_ps1.contains("Repairing files") and updater_ps1.contains("Get-SourceIntegrityProblems") and updater_ps1.contains("including edits, will be backed up first") and updater_ps1.contains("Corrupt files were not launched"))
	DirAccess.make_dir_recursive_absolute(ui_base + "/missing")
	var ui_r1: Dictionary = ui.install_if_needed(ui_base + "/missing")
	var ui_missing_ok: bool = ui_r1.ok and ui_r1.changed and ui_r1.installed.size() == 3
	for ui_n in ui_names:
		if ui._read_bytes(ui_base + "/missing/" + ui_n) != ui.payload_bytes(ui_n):
			ui_missing_ok = false
	check.call("updater install missing files", ui_missing_ok)
	var ui_r2: Dictionary = ui.install_if_needed(ui_base + "/missing")
	check.call("updater install current no-op", ui_r2.ok and not ui_r2.changed and ui_r2.current.size() == 3)
	DirAccess.make_dir_recursive_absolute(ui_base + "/outdated")
	for ui_n in ui_names:
		ui._write_bytes(ui_base + "/outdated/" + ui_n, "old updater".to_utf8_buffer())
	var ui_r3: Dictionary = ui.install_if_needed(ui_base + "/outdated")
	var ui_backups := 0
	var ui_dir := DirAccess.open(ui_base + "/outdated")
	if ui_dir:
		for ui_f in ui_dir.get_files():
			if ".old-" in ui_f:
				ui_backups += 1
	var ui_outdated_ok: bool = ui_r3.ok and ui_r3.changed and ui_backups == 3
	for ui_n in ui_names:
		if ui._read_bytes(ui_base + "/outdated/" + ui_n) != ui.payload_bytes(ui_n):
			ui_outdated_ok = false
	check.call("updater install outdated with backups", ui_outdated_ok)
	DirAccess.make_dir_recursive_absolute(ui_base + "/locked")
	for ui_n in ui_names:
		ui._write_bytes(ui_base + "/locked/" + ui_n, "old updater".to_utf8_buffer())
	ui.simulate_locked = ui_names.duplicate()
	var ui_r4: Dictionary = ui.install_if_needed(ui_base + "/locked")
	ui.simulate_locked = []
	var ui_locked_ok: bool = ui_r4.pending and not ui_r4.changed
	for ui_n in ui_names:
		if ui._read_bytes(ui_base + "/locked/" + ui_n) != "old updater".to_utf8_buffer():
			ui_locked_ok = false
		if ui._read_bytes(ui_base + "/locked/" + ui_n + ".new") != ui.payload_bytes(ui_n):
			ui_locked_ok = false
	check.call("updater install locked staged old untouched", ui_locked_ok)
	ui._write_bytes(ui_base + "/not_a_dir", "x".to_utf8_buffer())
	var ui_r5: Dictionary = ui.install_if_needed(ui_base + "/not_a_dir")
	check.call("updater install failure reported", not ui_r5.ok and ui_r5.failed.size() == 3 and str(ui_r5.message).contains("game will continue"))
	check.call("updater install log written", FileAccess.file_exists(ui_base + "/missing/lakesong-updater-install.log"))
	# Restore device settings/profiles byte-for-byte.
	if kb_settings_existed:
		var rf = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
		if rf:
			rf.store_string(kb_settings_snapshot)
			rf.flush()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS_PATH))
	if kb_profiles_existed:
		var rpf = FileAccess.open(keybind_settings.PROFILES_PATH, FileAccess.WRITE)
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


func _leak_sample(tag: String) -> void:
	var rss_kb = -1
	if FileAccess.file_exists("/proc/self/status"):
		var f = FileAccess.open("/proc/self/status", FileAccess.READ)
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
			_open_whats_new()
			_close_whats_new()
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
		var rng_leak = RandomNumberGenerator.new()
		rng_leak.seed = 7 + cycle
		player_pos = Vector3(-5.0, ground_top(-5.0, 4.0), 4.0)
		for i in 500:
			var a = rng_leak.randf_range(0.0, TAU)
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


func _take_shots() -> void:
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
	var shots = [
		["menu", 1.0, "menu"], ["help", 1.0, "help"], ["pause", 1.0, "pause"],
		["options_ingame", 1.0, "options"], ["help_160", 1.6, "help"],
		["options_160", 1.6, "options"], ["pause_160", 1.6, "pause"], ["menu_160", 1.6, "menu"],
		["clearing", 1.0, "game"], ["camp", 1.0, "game"],
	]
	for shot in shots:
		host.text_scale = float(shot[1])
		_apply_settings()
		_fit_all_panels()
		in_game = shot[2] != "menu"
		camera.position = Vector3(-8, 2.4, 6)
		camera.look_at(Vector3(4, 0.8, -4), Vector3.UP)
		match shot[2]:
			"menu":
				show_panel(menu_panel)
			"help":
				_open_help(pause_panel if in_game else menu_panel)
			"pause":
				show_panel(pause_panel)
			"options":
				_open_options(pause_panel)
			_:
				hide_panels()
		await get_tree().process_frame
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img = get_viewport().get_texture().get_image()
		var path = "res://screenshots/%s.png" % shot[0]
		var err = img.save_png(path)
		print("SHOT %s err=%d size=%s panel=%s announce_visible=%s" % [shot[0], err, str(img.get_size()), str(_visible_panel().name if _visible_panel() else "none"), str(announce_label.visible)])
	host.text_scale = 1.0
	_apply_settings()
	print("SHOTS DONE")
	_quit_clean(0)
