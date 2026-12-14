extends Control
## KeybindSettingsPanel: separate menu node/scene for custom keybinds.
## Owns the panel layout, capture state, and profile controls. Talks to
## the KeybindSettings node for data and to main through signals and
## injected UI helpers (button factory, focus restore, speech), so
## focus/speech behavior stays identical to every other menu.

signal close_requested
signal bindings_changed

var settings: Node = null
var helpers: Dictionary = {}
var capture_action := ""
var profile_name := ""
var profile_input: LineEdit = null

@onready var box: VBoxContainer = $Center/Panel/Scroll/Box


func setup(settings_node: Node, ui_helpers: Dictionary) -> void:
	settings = settings_node
	helpers = ui_helpers
	refresh()


func _speak(text: String) -> void:
	if helpers.has("speak"):
		(helpers["speak"] as Callable).call(text)


func _play_error() -> void:
	if helpers.has("play_error"):
		(helpers["play_error"] as Callable).call()


func start_capture(action: String) -> void:
	capture_action = action
	_speak("Press a key for %s. Escape cancels." % settings.action_label(action))


func handle_capture_key(code: int) -> void:
	var action := capture_action
	capture_action = ""
	if code == KEY_ESCAPE:
		refresh(settings.button_label(action))
		_speak("Keybind change cancelled. %s remains %s." % [settings.action_label(action), settings.key_name(settings.bound_key(action))])
		return
	var result: Dictionary = settings.assign(action, code)
	refresh(settings.button_label(action))
	_speak(str(result["message"]))
	if not bool(result["ok"]):
		_play_error()
	else:
		bindings_changed.emit()


func _save_profile() -> void:
	var result: Dictionary = settings.save_profile(profile_input.text if profile_input else "")
	if bool(result["ok"]):
		profile_name = str(result["name"])
		refresh("Save keybind settings.")
	_speak(str(result["message"]))
	if not bool(result["ok"]):
		_play_error()


func _load_profile(profile: String) -> void:
	var result: Dictionary = settings.load_profile(profile)
	if bool(result["ok"]):
		profile_name = profile
		refresh("Load profile: %s." % profile)
		bindings_changed.emit()
	_speak(str(result["message"]))
	if not bool(result["ok"]):
		_play_error()


func _delete_profile(profile: String) -> void:
	var result: Dictionary = settings.delete_profile(profile)
	if bool(result["ok"]):
		refresh("Save keybind settings.")
	_speak(str(result["message"]))
	if not bool(result["ok"]):
		_play_error()


func _reset() -> void:
	var result: Dictionary = settings.reset_to_defaults()
	refresh("Reset keybinds to defaults.")
	bindings_changed.emit()
	_speak(str(result["message"]))


func refresh(wanted: String = "", wanted_index: int = -1) -> void:
	if settings == null or helpers.is_empty() or box == null:
		return
	if wanted == "":
		wanted = str((helpers["focused_text"] as Callable).call(box))
		wanted_index = int((helpers["focused_index"] as Callable).call(self))
	if profile_input and is_instance_valid(profile_input) and not bool(profile_input.get_meta("dying", false)):
		profile_name = profile_input.text
	(helpers["clear_box"] as Callable).call(box)
	var make_label: Callable = helpers["make_label"]
	var make_button: Callable = helpers["make_button"]
	make_label.call(box, "Select an action, then press the new key. Escape cancels capture. Escape, Enter, Space, and Tab are reserved menu keys and cannot be assigned to another action. If a key is already used, the two actions swap keys. Arrow keys navigate menus; in game they perform their assigned action. Left and Right also turn in game, and Tab also scans.", 17)
	for spec in settings.ACTIONS:
		var action := str(spec[0])
		make_button.call(box, settings.button_label(action), func(a: String = action) -> void: start_capture(a))
	make_label.call(box, "Keybind profile name.", 20)
	profile_input = LineEdit.new()
	profile_input.text = profile_name
	profile_input.placeholder_text = "Profile name."
	profile_input.max_length = 60
	profile_input.custom_minimum_size = Vector2(380, 48)
	profile_input.add_theme_font_size_override("font_size", 24)
	(helpers["tag_line_edit"] as Callable).call(profile_input, "Keybind profile name.")
	profile_input.text_submitted.connect(func(_t: String) -> void: _save_profile())
	box.add_child(profile_input)
	make_button.call(box, "Save keybind settings.", func() -> void: _save_profile())
	var names: Array = settings.profile_names()
	if names.is_empty():
		make_label.call(box, "No saved keybind profiles on this device.", 17)
	else:
		make_label.call(box, "Saved keybind profiles on this device.", 17)
		for profile in names:
			var pname := str(profile)
			make_button.call(box, "Load profile: %s." % pname, func(n: String = pname) -> void: _load_profile(n))
			make_button.call(box, "Delete profile: %s." % pname, func(n: String = pname) -> void: _delete_profile(n))
	make_button.call(box, "Reset keybinds to defaults.", func() -> void: _reset())
	make_button.call(box, "Back to options (Escape).", func() -> void: close_requested.emit())
	(helpers["restore_focus"] as Callable).call(box, self, wanted, wanted_index)
