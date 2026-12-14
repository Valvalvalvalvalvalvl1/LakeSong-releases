extends Node
## KeybindSettings node: owns custom keybind data, persistence in the
## shared settings cfg, and named profiles stored on this device.
## Main only queries bindings and routes input; the keybind menu panel
## is a separate scene/script that talks to this node.

signal bindings_changed

const SETTINGS_PATH := "user://lakesong_settings.cfg"
const PROFILES_PATH := "user://lakesong_keybind_profiles.json"
# Rebindable actions: [id, spoken label, default physical key].
# Reserved menu keys (Escape, Enter, Space, Tab) cannot be assigned
# to another action; Space/Enter remain assignable back to Jump/Chat.
# Arrow keys may be assigned: in menus they navigate, in game with no
# panel open they perform the assigned action. Left/Right also remain
# fixed turn alternates in game; Tab remains a fixed sonar alternate.
const ACTIONS := [
	["move_forward", "Move forward", KEY_W],
	["move_back", "Move back", KEY_S],
	["strafe_left", "Strafe left", KEY_A],
	["strafe_right", "Strafe right", KEY_D],
	["turn_left", "Turn left", KEY_Q],
	["turn_right", "Turn right", KEY_E],
	["look_up", "Look up", KEY_UP],
	["look_down", "Look down", KEY_DOWN],
	["jump", "Jump", KEY_SPACE],
	["interact", "Interact and gather", KEY_F],
	["sonar", "Sonar scan", KEY_N],
	["gps", "GPS", KEY_G],
	["spoken_map", "Spoken map", KEY_M],
	["announcement_log", "Announcement log", KEY_J],
	["repeat_announcement", "Repeat last announcement", KEY_L],
	["stop_speech", "Stop current speech", KEY_K],
	["inventory", "Inventory and crafting", KEY_I],
	["status", "Status readout", KEY_T],
	["camp_direction", "Camp direction", KEY_C],
	["partner_direction", "Partner direction", KEY_P],
	["partner_beacon", "Partner beacon on or off", KEY_B],
	["place_block", "Place block", KEY_R],
	["remove_block", "Remove placed block", KEY_X],
	["change_block", "Change selected block", KEY_V],
	["chat", "Chat", KEY_ENTER],
	["help", "Help", KEY_H],
]

var bindings: Dictionary = {}


func _ready() -> void:
	load_bindings()


func default_bindings() -> Dictionary:
	var out: Dictionary = {}
	for spec in ACTIONS:
		out[spec[0]] = int(spec[2])
	return out


func action_label(action: String) -> String:
	for spec in ACTIONS:
		if spec[0] == action:
			return str(spec[1])
	return action


func reserved_reason(action: String, code: int) -> String:
	if code == KEY_NONE:
		return "That key cannot be assigned."
	if code < 32 or (code > 126 and code < KEY_ESCAPE) or OS.get_keycode_string(code) == "":
		return "That key cannot be assigned."
	if code in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META, KEY_CAPSLOCK]:
		return "Modifier keys cannot be assigned on their own."
	if code == KEY_ESCAPE:
		return "Escape is reserved for closing menus and opening the Save and Exit pause menu."
	if code == KEY_TAB:
		return "Tab is reserved for menu navigation and the fixed sonar scan alternate."
	if code in [KEY_ENTER, KEY_KP_ENTER] and action != "chat":
		return "Enter is reserved for activating menu items and submitting text fields."
	if code == KEY_SPACE and action != "jump":
		return "Space is reserved for activating menu items."
	return ""


func sanitize(raw: Dictionary) -> Dictionary:
	# Invalid, reserved, or duplicate saved values fall back per action
	# to a safe unused default; no action is ever left unbound.
	var out: Dictionary = {}
	var used: Dictionary = {}
	for spec in ACTIONS:
		var action := str(spec[0])
		var code := int(raw.get(action, spec[2]))
		if reserved_reason(action, code) != "" or used.has(code):
			code = int(spec[2])
		if used.has(code):
			for cand in range(KEY_A, KEY_Z + 1):
				if not used.has(cand):
					code = cand
					break
		out[action] = code
		used[code] = action
	return out


func bound_key(action: String) -> int:
	if bindings.is_empty():
		bindings = default_bindings()
	for spec in ACTIONS:
		if spec[0] == action:
			return int(bindings.get(action, spec[2]))
	return KEY_NONE


func key_name(code: int) -> String:
	var n := OS.get_keycode_string(code)
	return n if n != "" else "Unknown key"


func button_label(action: String) -> String:
	return "%s: %s." % [action_label(action), key_name(bound_key(action))]


func action_for_key(code: int) -> String:
	for spec in ACTIONS:
		if bound_key(str(spec[0])) == code:
			return str(spec[0])
	return ""


func is_pressed(action: String) -> bool:
	var code := bound_key(action)
	return Input.is_physical_key_pressed(code) or Input.is_key_pressed(code)


func load_bindings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		var raw: Dictionary = {}
		for spec in ACTIONS:
			raw[spec[0]] = cfg.get_value("keybinds", spec[0], spec[2])
		bindings = sanitize(raw)
	else:
		bindings = default_bindings()


func save_bindings() -> void:
	# Load first so the shared settings section written by main is
	# preserved, and vice versa.
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	if bindings.is_empty():
		bindings = default_bindings()
	for spec in ACTIONS:
		cfg.set_value("keybinds", spec[0], int(bindings.get(spec[0], spec[2])))
	cfg.save(SETTINGS_PATH)


func assign(action: String, code: int) -> Dictionary:
	var reason := reserved_reason(action, code)
	if reason != "":
		return {"ok": false, "message": "Cannot assign %s to %s. %s" % [key_name(code), action_label(action), reason]}
	var old_code := bound_key(action)
	if code == old_code:
		return {"ok": true, "message": "%s is already %s." % [action_label(action), key_name(code)]}
	var other := action_for_key(code)
	bindings[action] = code
	if other != "":
		bindings[other] = old_code  # swap, never unbind
	save_bindings()
	bindings_changed.emit()
	if other != "":
		return {"ok": true, "message": "%s is now %s. %s is now %s. Bindings swapped so no action is unbound." % [action_label(action), key_name(code), action_label(other), key_name(old_code)]}
	return {"ok": true, "message": "%s is now %s." % [action_label(action), key_name(code)]}


func reset_to_defaults() -> Dictionary:
	bindings = default_bindings()
	save_bindings()
	bindings_changed.emit()
	return {"ok": true, "message": "Keybinds reset to defaults. Saved keybind profiles were not deleted."}


func load_profiles() -> Dictionary:
	if not FileAccess.file_exists(PROFILES_PATH):
		return {}
	var f := FileAccess.open(PROFILES_PATH, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and (parsed as Dictionary).get("profiles") is Dictionary:
		return (parsed as Dictionary)["profiles"]
	return {}


func _store_profiles(profiles: Dictionary) -> bool:
	var f := FileAccess.open(PROFILES_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"profiles": profiles}))
	f.flush()
	return true


func profile_names() -> Array:
	var names: Array = load_profiles().keys()
	names.sort()
	return names


func save_profile(profile_name: String) -> Dictionary:
	var name := profile_name.strip_edges()
	if name == "":
		return {"ok": false, "message": "Enter a profile name before choosing Save keybind settings."}
	var profiles := load_profiles()
	var existed := profiles.has(name)
	var data: Dictionary = {}
	for spec in ACTIONS:
		data[spec[0]] = bound_key(str(spec[0]))
	profiles[name] = data
	if not _store_profiles(profiles):
		return {"ok": false, "message": "Keybind profile %s could not be saved on this device." % name}
	return {"ok": true, "name": name, "message": "Keybind profile %s %s." % [name, "overwritten" if existed else "saved"]}


func load_profile(profile_name: String) -> Dictionary:
	var profiles := load_profiles()
	if not profiles.has(profile_name) or not (profiles[profile_name] is Dictionary):
		return {"ok": false, "message": "Keybind profile %s was not found on this device." % profile_name}
	bindings = sanitize(profiles[profile_name])
	save_bindings()
	bindings_changed.emit()
	return {"ok": true, "name": profile_name, "message": "Keybind profile %s loaded." % profile_name}


func delete_profile(profile_name: String) -> Dictionary:
	var profiles := load_profiles()
	if not profiles.has(profile_name):
		return {"ok": false, "message": "Keybind profile %s was not found on this device." % profile_name}
	profiles.erase(profile_name)
	if not _store_profiles(profiles):
		return {"ok": false, "message": "Keybind profile %s could not be deleted on this device." % profile_name}
	return {"ok": true, "name": profile_name, "message": "Keybind profile %s deleted." % profile_name}
