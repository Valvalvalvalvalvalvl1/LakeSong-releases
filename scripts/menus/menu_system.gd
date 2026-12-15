extends Node
## Menu system: builds/routes every menu panel, focus guard, help/GPS/log/inventory/campfire panels.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const Core := preload("res://scripts/core.gd")
const KeybindSettingsPanelScene := preload("res://scenes/menus/keybind_settings_panel.tscn")
const DEFAULT_PORT := 47770
const CAMP := Vector3(-5.0, 0.0, 1.0)
const SAVE_PATH := "user://lakesong_save.json"
const ACTIVATION_LOCK_MSEC := 180

var speech_rate:
	get: return host.speech_rate
	set(value): host.speech_rate = value
var speech_volume:
	get: return host.speech_volume
	set(value): host.speech_volume = value
var sound_volume:
	get: return host.sound_volume
	set(value): host.sound_volume = value
var universal_volume:
	get: return host.universal_volume
	set(value): host.universal_volume = value
var universal_enabled:
	get: return host.universal_enabled
	set(value): host.universal_enabled = value
var music_volume:
	get: return host.music_volume
	set(value): host.music_volume = value
var music_enabled:
	get: return host.music_enabled
	set(value): host.music_enabled = value
var ping_volume:
	get: return host.ping_volume
	set(value): host.ping_volume = value
var ping_enabled:
	get: return host.ping_enabled
	set(value): host.ping_enabled = value
var effects_volume:
	get: return host.effects_volume
	set(value): host.effects_volume = value
var effects_enabled:
	get: return host.effects_enabled
	set(value): host.effects_enabled = value
var announce_amount:
	get: return host.announce_amount
	set(value): host.announce_amount = value
var brightness:
	get: return host.brightness
	set(value): host.brightness = value
var saturation:
	get: return host.saturation
	set(value): host.saturation = value
var fov:
	get: return host.fov
	set(value): host.fov = value
var text_scale:
	get: return host.text_scale
	set(value): host.text_scale = value
var camera_motion:
	get: return host.camera_motion
	set(value): host.camera_motion = value
var speech_enabled:
	get: return host.speech_enabled
	set(value): host.speech_enabled = value
var keybind_settings:
	get: return host.keybind_settings
	set(value): host.keybind_settings = value
var in_game:
	get: return host.in_game
	set(value): host.in_game = value
var inv:
	get: return host.inv
	set(value): host.inv = value
var fire:
	get: return host.fire
	set(value): host.fire = value
var selected_block:
	get: return host.selected_block
	set(value): host.selected_block = value
var audio:
	get: return host.audio
	set(value): host.audio = value
var partner_pos:
	get: return host.partner_pos
	set(value): host.partner_pos = value
var partner_known:
	get: return host.partner_known
	set(value): host.partner_known = value
var hud_label:
	get: return host.hud_label
	set(value): host.hud_label = value
var announce_label:
	get: return host.announce_label
	set(value): host.announce_label = value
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
var keybind_box:
	get: return host.keybind_box
	set(value): host.keybind_box = value
var help_menu_button:
	get: return host.help_menu_button
	set(value): host.help_menu_button = value
var stop_speech_button:
	get: return host.stop_speech_button
	set(value): host.stop_speech_button = value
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
var ip_input:
	get: return host.ip_input
	set(value): host.ip_input = value
var port_input:
	get: return host.port_input
	set(value): host.port_input = value
var join_button:
	get: return host.join_button
	set(value): host.join_button = value
var speech_toggle_button:
	get: return host.speech_toggle_button
	set(value): host.speech_toggle_button = value
var join_cancel_button:
	get: return host.join_cancel_button
	set(value): host.join_cancel_button = value
var join_status_label:
	get: return host.join_status_label
	set(value): host.join_status_label = value
var pin_input:
	get: return host.pin_input
	set(value): host.pin_input = value
var join_pin_button:
	get: return host.join_pin_button
	set(value): host.join_pin_button = value
var fire_box:
	get: return host.fire_box
	set(value): host.fire_box = value
var inv_box:
	get: return host.inv_box
	set(value): host.inv_box = value
var menu_buttons:
	get: return host.menu_buttons
	set(value): host.menu_buttons = value
var universal_toggle_button:
	get: return host.universal_toggle_button
	set(value): host.universal_toggle_button = value
var music_toggle_button:
	get: return host.music_toggle_button
	set(value): host.music_toggle_button = value
var ping_toggle_button:
	get: return host.ping_toggle_button
	set(value): host.ping_toggle_button = value
var effects_toggle_button:
	get: return host.effects_toggle_button
	set(value): host.effects_toggle_button = value
var options_return:
	get: return host.options_return
	set(value): host.options_return = value
var options_return_text:
	get: return host.options_return_text
	set(value): host.options_return_text = value
var options_return_index:
	get: return host.options_return_index
	set(value): host.options_return_index = value
var options_back_button:
	get: return host.options_back_button
	set(value): host.options_back_button = value
var help_panel:
	get: return host.help_panel
	set(value): host.help_panel = value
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
var gps_panel:
	get: return host.gps_panel
	set(value): host.gps_panel = value
var log_panel:
	get: return host.log_panel
	set(value): host.log_panel = value
var help_box:
	get: return host.help_box
	set(value): host.help_box = value
var gps_box:
	get: return host.gps_box
	set(value): host.gps_box = value
var log_box:
	get: return host.log_box
	set(value): host.log_box = value
var announcement_log:
	get: return host.announcement_log
	set(value): host.announcement_log = value
var suppress_next_button_speech:
	get: return host.suppress_next_button_speech
	set(value): host.suppress_next_button_speech = value
var last_button_spoken:
	get: return host.last_button_spoken
	set(value): host.last_button_spoken = value
var all_boxes:
	get: return host.all_boxes
	set(value): host.all_boxes = value
var focus_intended_panel:
	get: return host.focus_intended_panel
	set(value): host.focus_intended_panel = value
var focus_intended_text:
	get: return host.focus_intended_text
	set(value): host.focus_intended_text = value
var focus_intended_index:
	get: return host.focus_intended_index
	set(value): host.focus_intended_index = value
var focus_guard_recoveries:
	get: return host.focus_guard_recoveries
	set(value): host.focus_guard_recoveries = value
var activation_in_progress:
	get: return host.activation_in_progress
	set(value): host.activation_in_progress = value
var activation_lock_until_msec:
	get: return host.activation_lock_until_msec
	set(value): host.activation_lock_until_msec = value
var last_activation_msec:
	get: return host.last_activation_msec
	set(value): host.last_activation_msec = value
var last_activation_text:
	get: return host.last_activation_text
	set(value): host.last_activation_text = value
var help_return:
	get: return host.help_return
	set(value): host.help_return = value
var help_return_text:
	get: return host.help_return_text
	set(value): host.help_return_text = value
var help_return_index:
	get: return host.help_return_index
	set(value): host.help_return_index = value
var mp_test_mode:
	get: return host.mp_test_mode
	set(value): host.mp_test_mode = value
var shot_mode:
	get: return host.shot_mode
	set(value): host.shot_mode = value

func _quit_clean(...args: Array):
	return host.callv("_quit_clean", args)
func _apply_settings(...args: Array):
	return host.speech_system.callv("_apply_settings", args)
func _bound_key(...args: Array):
	return host.callv("_bound_key", args)
func _key_name(...args: Array):
	return host.callv("_key_name", args)
func _refresh_keybind_labels(...args: Array):
	return host.callv("_refresh_keybind_labels", args)
func _open_keybinds(...args: Array):
	return host.callv("_open_keybinds", args)
func _close_keybinds(...args: Array):
	return host.callv("_close_keybinds", args)
func speak(...args: Array):
	return host.speech_system.callv("speak", args)
func stop_current_speech(...args: Array):
	return host.speech_system.callv("stop_current_speech", args)
func speech_toggle_label(...args: Array):
	return host.speech_system.callv("speech_toggle_label", args)
func set_speech_enabled(...args: Array):
	return host.speech_system.callv("set_speech_enabled", args)
func start_host(...args: Array):
	return host.network_system.callv("start_host", args)
func cancel_join(...args: Array):
	return host.network_system.callv("cancel_join", args)
func start_pin_search(...args: Array):
	return host.network_system.callv("start_pin_search", args)
func start_join(...args: Array):
	return host.network_system.callv("start_join", args)
func save_game_only(...args: Array):
	return host.network_system.callv("save_game_only", args)
func exit_to_menu(...args: Array):
	return host.network_system.callv("exit_to_menu", args)
func request_action(...args: Array):
	return host.network_system.callv("request_action", args)
func _sync_cooking_sound(...args: Array):
	return host.network_system.callv("_sync_cooking_sound", args)
func _on_chat_submitted(...args: Array):
	return host.network_system.callv("_on_chat_submitted", args)
func describe_target(...args: Array):
	return host.input_system.callv("describe_target", args)

func _panel(title: String, scene_path: String, node_name: String) -> Array:
	# Every menu is a separate scene/node/script under scenes/menus/.
	var layer = CanvasLayer.new()
	layer.name = node_name + "Layer"
	add_child(layer)
	var panel: Control = load(scene_path).instantiate()
	panel.name = node_name
	layer.add_child(panel)
	panel.set_title(title)
	panel.clip_contents = true
	var panel_container = panel.get_node_or_null("Center/Panel") as PanelContainer
	if panel_container:
		panel_container.clip_contents = true
		panel_container.custom_minimum_size = Vector2(720, 0)
	var scroll_container = panel.get_node_or_null("Center/Panel/Scroll") as ScrollContainer
	if scroll_container:
		scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		scroll_container.clip_contents = true
	var title_label = panel.get_node_or_null("Center/Panel/Scroll/Box/Title") as Label
	if title_label:
		title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_label.custom_minimum_size.x = 0
	var box: VBoxContainer = panel.box
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.clip_contents = true
	all_boxes.append(box)
	panel.visible = false
	return [panel, box]

func _fit_panel(box: VBoxContainer) -> void:
	var scroll = box.get_parent() as ScrollContainer
	if not scroll:
		return
	var viewport_size = get_viewport().get_visible_rect().size
	if viewport_size.x <= 0:
		viewport_size = Vector2(1280, 720)
	var panel_width = clampf(viewport_size.x - 64.0, 320.0, 720.0)
	var scroll_width = panel_width - 56.0
	var center = scroll.get_parent().get_parent() as Control
	if center:
		center.offset_top = 0
		center.offset_bottom = -110
	var panel_container = scroll.get_parent() as PanelContainer
	if panel_container:
		panel_container.custom_minimum_size = Vector2(panel_width, 0)
		panel_container.clip_contents = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.custom_minimum_size.x = scroll_width
	for title_child in box.get_children():
		if title_child is Label:
			(title_child as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(title_child as Label).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			(title_child as Label).custom_minimum_size.x = 0
	var total = 0.0
	for child in box.get_children():
		if _is_dying(child):
			continue
		if child is Control:
			var c = child as Control
			c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c.clip_contents = true
			if c.custom_minimum_size.x > scroll_width:
				c.custom_minimum_size.x = 0
		if child is Button:
			total += maxf(52.0, (child as Button).custom_minimum_size.y)
		elif child is HSlider:
			total += 36.0
		elif child is LineEdit:
			total += 48.0
		elif child is RichTextLabel:
			total += 220.0
		elif child is Label:
			var label = child as Label
			var font_size = label.get_theme_font_size("font_size")
			var chars = maxi(18, int(scroll_width / maxf(8.0, float(font_size) * 0.52)))
			var lines = maxi(1, int(ceil(float(label.text.length()) / float(chars))))
			total += maxf(36.0, float(lines) * float(font_size) * 1.35 + 10.0)
		else:
			total += 40.0
		total += 12.0
	var max_height = clampf(viewport_size.y - 160.0, 220.0, 560.0)
	scroll.custom_minimum_size = Vector2(scroll_width, clampf(total, 120.0, max_height))


# Princeton OIT Write Accessible Code helpers: native Godot controls
# only; every focusable control exposes AccessKit name/description
# (name/role/value for screen readers), visible high-contrast focus,
# and built-in speech speaks only the focused/selected item.
func _set_accessible(c: Control, acc_name: String, acc_desc: String, live: int = 0) -> void:
	c.accessibility_name = acc_name
	c.accessibility_description = acc_desc
	c.accessibility_live = live


func _focus_style() -> StyleBoxFlat:
	var st = StyleBoxFlat.new()
	st.bg_color = Color(0.13, 0.17, 0.15, 1.0)
	st.border_color = Color(1.0, 0.92, 0.35, 1.0)
	st.set_border_width_all(3)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(8)
	return st


func _button(parent: Control, text: String, callable: Callable, speak_record: bool = true) -> Button:
	var b = Button.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_contents = true
	var button_lines = maxi(1, int(ceil(float(text.length()) / 46.0)))
	b.custom_minimum_size = Vector2(0, clampf(30.0 + float(button_lines) * 30.0, 52.0, 190.0))
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color(0.95, 0.96, 0.9))
	b.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 0.95))
	b.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.95))
	b.add_theme_stylebox_override("focus", _focus_style())
	_set_accessible(b, text, "Button. Press Enter or Space to activate.")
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
	b.accessibility_name = b.text
	audio.play("ui_move")
	speak(b.text, true, bool(b.get_meta("speak_record", true)))


func _label(parent: Container, text: String, size: int = 20) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.93, 0.94, 0.88))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 0
	l.clip_contents = true
	_set_accessible(l, text, "Text label.")
	parent.add_child(l)
	return l


func _slider_value_text(s: HSlider) -> String:
	if str(s.get_meta("value_format", "")) == "percent":
		return "%d percent" % int(round(s.value * 100.0)) if s.max_value <= 2.0 else "%d percent" % int(round(s.value))
	if s.step >= 1.0:
		return str(int(round(s.value)))
	return "%.2f" % s.value


func _slider(parent: Container, text: String, min_v: float, max_v: float, value: float, step: float, callable: Callable, value_format: String = "") -> HSlider:
	var caption = _label(parent, text)
	var s = HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step
	s.value = value
	s.custom_minimum_size = Vector2(0, 36)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.set_meta("focus_label", text)
	s.set_meta("value_format", value_format)
	_set_accessible(s, text, "Slider. Value %s. Left and Right arrow keys adjust." % _slider_value_text(s))
	caption.accessibility_description = "Label for the %s slider." % text
	s.value_changed.connect(func(v: float) -> void:
		callable.call(v)
		s.accessibility_description = "Slider. Value %s. Left and Right arrow keys adjust." % _slider_value_text(s)
		if s.has_focus():
			speak("%s Value %s." % [text, _slider_value_text(s)]))
	s.focus_entered.connect(func() -> void:
		_record_intended(_panel_of(s), s)
		speak("%s Value %s. Left and Right arrow keys adjust." % [text, _slider_value_text(s)]))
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
		var c = child as Control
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
	var entries = _panel_entries(panel)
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
	var owner = get_viewport().gui_get_focus_owner()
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
	var entries = _panel_entries(panel)
	if entries.is_empty():
		return null
	if wanted_text != "":
		var prefix = wanted_text.split(". Needs")[0]
		for e in entries:
			if _entry_text(e) == wanted_text or _entry_text(e).begins_with(prefix):
				return e
	if wanted_index >= 0:
		return entries[clampi(wanted_index, 0, entries.size() - 1)]
	return _default_entry(panel)


func _focus_guard() -> bool:
	# Returns true when focus had to be recovered.
	var panel = _visible_panel()
	if panel == null:
		if not in_game and not shot_mode and mp_test_mode == "" and menu_panel:
			# Menu level must never be keyboard-stranded with no panel.
			show_menu()
			return true
		return false
	if _focus_owner_valid(panel):
		_record_intended(panel, get_viewport().gui_get_focus_owner())
		return false
	var wanted_text = focus_intended_text if focus_intended_panel == panel else ""
	var wanted_index = focus_intended_index if focus_intended_panel == panel else -1
	var entry = _choose_entry(panel, wanted_text, wanted_index)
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
	var now = Time.get_ticks_msec()
	if now < activation_lock_until_msec:
		return
	if now - last_activation_msec < ACTIVATION_LOCK_MSEC and last_activation_text == b.text:
		return
	activation_in_progress = true
	var panel_before = _visible_panel()
	var owner_before = get_viewport().gui_get_focus_owner()
	audio.play("ui_select")
	callable.call()
	last_activation_msec = now
	last_activation_text = b.text
	var panel_after = _visible_panel()
	var owner_after = get_viewport().gui_get_focus_owner()
	if panel_after != panel_before or owner_after != owner_before or (panel_after != null and not _focus_owner_valid(panel_after)):
		activation_lock_until_msec = now + ACTIVATION_LOCK_MSEC
	activation_in_progress = false
	if panel_after != null:
		_focus_guard()


func _tag_line_edit(le: LineEdit, label: String, instructions: String = "Type to edit. Enter submits. Escape closes this menu one level.") -> void:
	le.set_meta("focus_label", label)
	le.set_meta("focus_instructions", instructions)
	_set_accessible(le, label, "Text field. " + instructions)
	le.focus_entered.connect(func() -> void:
		_record_intended(_panel_of(le), le)
		var current = le.text.strip_edges()
		if current != "":
			speak("%s Current value: %s. %s" % [label, current, instructions])
		else:
			speak("%s Empty. %s" % [label, instructions]))


func _build_ui() -> void:
	var hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var hud_style = StyleBoxFlat.new()
	hud_style.bg_color = Color(0.05, 0.08, 0.07, 0.88)
	hud_style.set_corner_radius_all(8)
	hud_style.set_content_margin_all(10)
	hud_panel = PanelContainer.new()
	hud_panel.name = "HudPanel"
	hud_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hud_panel.position = Vector2(14, 10)
	hud_panel.size = Vector2(760, 54)
	hud_panel.custom_minimum_size = Vector2(320, 44)
	hud_panel.add_theme_stylebox_override("panel", hud_style)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(hud_panel)
	hud_label = Label.new()
	hud_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_label.clip_contents = true
	hud_label.add_theme_font_size_override("font_size", 22)
	hud_label.add_theme_color_override("font_color", Color(0.97, 0.97, 0.92))
	_set_accessible(hud_label, "Status readout.", "Current status text. Use the status key for a spoken readout.")
	hud_panel.add_child(hud_label)
	# Earlier announcement presentation restored: plain bottom-left
	# label with shadow text, no large dark backing bar.
	announce_label = Label.new()
	announce_label.name = "AnnouncementLabel"
	announce_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	announce_label.position = Vector2(18, -64)
	announce_label.size = Vector2(820, 52)
	announce_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	announce_label.add_theme_font_size_override("font_size", 24)
	announce_label.add_theme_color_override("font_color", Color(0.97, 0.96, 0.9))
	announce_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	announce_label.add_theme_constant_override("shadow_offset_x", 2)
	announce_label.add_theme_constant_override("shadow_offset_y", 2)
	announce_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	announce_label.clip_contents = false
	announce_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_accessible(announce_label, "Announcement.", "Most recent announcement. Updated once per announcement, not repeated.", 1)
	hud_layer.add_child(announce_label)
	announce_label.minimum_size_changed.connect(_fit_announcement_label)
	var m = _panel("LakeSong", "res://scenes/menus/main_menu_panel.tscn", "MainMenuPanel")
	menu_panel = m[0]
	_label(m[1], "Shared clearing for blind and visual players.")
	menu_buttons.append(_button(m[1], "New Game.", func() -> void: start_host()))
	menu_buttons.append(_button(m[1], "Join Game.", func() -> void: show_panel(join_panel)))
	menu_buttons.append(_button(m[1], "Options.", func() -> void: _open_options(menu_panel)))
	help_menu_button = _button(m[1], "Help (%s)." % _key_name(_bound_key("help")), func() -> void: _open_help(menu_panel))
	menu_buttons.append(help_menu_button)
	menu_buttons.append(_button(m[1], "Exit game.", func() -> void: _quit_clean(0)))
	_label(m[1], "Arrow keys move between buttons. Enter selects.", 17)
	# Version/build link: bottom-right of the main menu screen, outside
	# the centered panel and clear of the bottom-left announcement.
	# It is added after the centered entries so panel entry order is
	# New Game, Join Game, Options, Help, Exit game, version link:
	# Down from Exit game reaches it and Up returns to Exit game.
	version_link_button = _button(menu_panel, version_info.display_text(), func() -> void: _open_whats_new())
	version_link_button.name = "VersionLink"
	version_link_button.custom_minimum_size = Vector2(342, 46)
	version_link_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version_link_button.offset_left = -360
	version_link_button.offset_top = -64
	version_link_button.offset_right = -18
	version_link_button.offset_bottom = -18
	version_link_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version_link_button.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version_link_button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version_link_button.add_theme_font_size_override("font_size", 20)
	var link_normal = StyleBoxFlat.new()
	link_normal.bg_color = Color(0.08, 0.11, 0.1, 0.72)
	link_normal.set_corner_radius_all(6)
	link_normal.set_content_margin_all(8)
	version_link_button.add_theme_stylebox_override("normal", link_normal)
	version_link_button.add_theme_stylebox_override("hover", link_normal)
	version_link_button.add_theme_stylebox_override("pressed", link_normal)
	_set_accessible(version_link_button, version_info.accessible_name(), version_info.accessible_description())
	menu_buttons.append(version_link_button)

	var j = _panel("Join Game", "res://scenes/menus/join_panel.tscn", "JoinPanel")
	join_panel = j[0]
	_label(j[1], "Host address.")
	ip_input = LineEdit.new()
	ip_input.text = "127.0.0.1"
	ip_input.custom_minimum_size = Vector2(0, 48)
	ip_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(ip_input, "Host address.", "Type the host LAN address, for example 192.168.1.20. Enter joins by address. Escape returns to the main menu.")
	ip_input.text_submitted.connect(func(_t: String) -> void: _submit_join_address())
	j[1].add_child(ip_input)
	_label(j[1], "Port.")
	port_input = LineEdit.new()
	port_input.text = str(DEFAULT_PORT)
	port_input.custom_minimum_size = Vector2(0, 48)
	port_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(port_input, "Port.", "Type a port from 1 to 65535. The LakeSong port is 47770. Enter joins by address. Escape returns to the main menu.")
	port_input.text_submitted.connect(func(_t: String) -> void: _submit_join_address())
	j[1].add_child(port_input)
	join_status_label = _label(j[1], "Enter host PIN, then Join with PIN. Escape returns.", 17)
	join_status_label.accessibility_live = 1
	join_status_label.accessibility_name = "Join status."
	join_status_label.accessibility_description = join_status_label.text
	_label(j[1], "LAN PIN.")
	pin_input = LineEdit.new()
	pin_input.placeholder_text = "6-digit PIN"
	pin_input.max_length = 6
	pin_input.custom_minimum_size = Vector2(0, 48)
	pin_input.add_theme_font_size_override("font_size", 24)
	_tag_line_edit(pin_input, "LAN PIN.", "Type the 6-digit PIN shown by the host. Enter joins with PIN. Escape returns to the main menu.")
	pin_input.text_submitted.connect(func(_t: String) -> void: _submit_join_pin())
	j[1].add_child(pin_input)
	join_pin_button = _button(j[1], "Join with PIN.", func() -> void:
		start_pin_search(pin_input.text.strip_edges()))
	_label(j[1], "Fallback: host address, port, same PIN.", 17)
	join_button = _button(j[1], "Join by Address.", func() -> void:
		start_join(ip_input.text.strip_edges(), int(port_input.text), pin_input.text.strip_edges()))
	join_cancel_button = _button(j[1], "Cancel Join (Escape).", func() -> void: cancel_join())

	var o = _panel("Options", "res://scenes/menus/options_panel.tscn", "OptionsPanel")
	options_panel = o[0]
	_slider(o[1], "Speech rate.", 0.5, 2.0, speech_rate, 0.1, func(v: float) -> void:
		speech_rate = v
		_apply_settings())
	_slider(o[1], "Speech volume.", 0, 100, speech_volume, 5, func(v: float) -> void:
		speech_volume = v
		_apply_settings(), "percent")
	_button(o[1], "Announcement amount.", func() -> void:
		announce_amount = (announce_amount + 1) % 3
		_apply_settings()
		speak("Announcement amount: %s." % ["minimal", "normal", "verbose"][announce_amount]))
	_slider(o[1], "Universal volume.", 0.0, 1.0, universal_volume, 0.05, func(v: float) -> void:
		universal_volume = v
		_apply_settings(), "percent")
	universal_toggle_button = _button(o[1], "Universal: On." if universal_enabled else "Universal: Off.", func() -> void:
		universal_enabled = not universal_enabled
		universal_toggle_button.text = "Universal: On." if universal_enabled else "Universal: Off."
		universal_toggle_button.accessibility_name = universal_toggle_button.text
		_apply_settings()
		speak("Universal audio %s. Speech is separate." % ("on" if universal_enabled else "off")))
	_slider(o[1], "Music volume.", 0.0, 1.0, music_volume, 0.05, func(v: float) -> void:
		music_volume = v
		_apply_settings(), "percent")
	music_toggle_button = _button(o[1], "Music: On." if music_enabled else "Music: Off.", func() -> void:
		music_enabled = not music_enabled
		music_toggle_button.text = "Music: On." if music_enabled else "Music: Off."
		music_toggle_button.accessibility_name = music_toggle_button.text
		_apply_settings()
		speak("Music %s." % ("on" if music_enabled else "off")))
	_slider(o[1], "Ping volume.", 0.0, 1.0, ping_volume, 0.05, func(v: float) -> void:
		ping_volume = v
		_apply_settings(), "percent")
	ping_toggle_button = _button(o[1], "Ping: On." if ping_enabled else "Ping: Off.", func() -> void:
		ping_enabled = not ping_enabled
		ping_toggle_button.text = "Ping: On." if ping_enabled else "Ping: Off."
		ping_toggle_button.accessibility_name = ping_toggle_button.text
		_apply_settings()
		speak("Ping %s." % ("on" if ping_enabled else "off")))
	_slider(o[1], "Effects volume.", 0.0, 1.0, effects_volume, 0.05, func(v: float) -> void:
		effects_volume = v
		_apply_settings(), "percent")
	effects_toggle_button = _button(o[1], "Effects: On." if effects_enabled else "Effects: Off.", func() -> void:
		effects_enabled = not effects_enabled
		effects_toggle_button.text = "Effects: On." if effects_enabled else "Effects: Off."
		effects_toggle_button.accessibility_name = effects_toggle_button.text
		_apply_settings()
		speak("Effects %s." % ("on" if effects_enabled else "off")))
	var test_sound_button = _button(o[1], "Test sound.", func() -> void:
		audio.play("test_sound")
		speak("Test sound. Universal %d percent, Effects %d percent." % [int(round(universal_volume * 100.0)), int(round(effects_volume * 100.0))]))
	_set_accessible(test_sound_button, "Test sound.", "Button. Plays a short two-tone procedural sound through Universal and Effects volume.")
	var test_ping_button = _button(o[1], "Test ping.", func() -> void:
		audio.play("scan")
		speak("Test ping. Universal %d percent, Ping %d percent." % [int(round(universal_volume * 100.0)), int(round(ping_volume * 100.0))]))
	_set_accessible(test_ping_button, "Test ping.", "Button. Plays sonar ping through Universal and Ping volume.")
	var test_music_button = _button(o[1], "Test music.", func() -> void:
		audio.play("success", 1.0, 1.0, "Music")
		speak("Test music cue. Music loop uses Universal and Music volume."))
	_set_accessible(test_music_button, "Test music.", "Button. Music loop is playing through Universal and Music volume; this speaks current setting.")
	_slider(o[1], "Brightness.", 0.7, 1.3, brightness, 0.05, func(v: float) -> void:
		brightness = v
		_apply_settings())
	_slider(o[1], "Saturation.", 0.5, 1.3, saturation, 0.05, func(v: float) -> void:
		saturation = v
		_apply_settings())
	_slider(o[1], "Field of view.", 55, 90, fov, 1, func(v: float) -> void:
		fov = v
		_apply_settings())
	_slider(o[1], "Text size.", 0.8, 1.6, text_scale, 0.1, func(v: float) -> void:
		text_scale = v
		_apply_settings(), "percent")
	_button(o[1], "Camera motion.", func() -> void:
		camera_motion = not camera_motion
		_apply_settings()
		speak("Camera motion %s." % ("on" if camera_motion else "off")))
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
		"tag_line_edit": func(le: LineEdit, label: String, instructions: String = "Type to edit. Enter submits. Escape closes this menu one level.") -> void: _tag_line_edit(le, label, instructions),
		"speak": func(text: String) -> void: speak(text),
		"play_error": func() -> void: audio.play("error"),
	})
	keybind_panel.close_requested.connect(_close_keybinds)
	keybind_panel.bindings_changed.connect(_refresh_keybind_labels)

	var p = _panel("Paused", "res://scenes/menus/pause_panel.tscn", "PausePanel")
	pause_panel = p[0]
	_button(p[1], "Resume (Escape).", func() -> void: hide_panels())
	_button(p[1], "Options.", func() -> void: _open_options(pause_panel))
	_button(p[1], "Save game.", func() -> void: save_game_only())
	_button(p[1], "Save and exit to menu.", func() -> void: exit_to_menu())

	var f = _panel("Campfire", "res://scenes/menus/campfire_panel.tscn", "CampfirePanel")
	fire_panel = f[0]
	fire_box = f[1]

	var iv = _panel("Shared Inventory", "res://scenes/menus/inventory_panel.tscn", "InventoryPanel")
	inv_panel = iv[0]
	inv_box = iv[1]

	var c = _panel("Chat", "res://scenes/menus/chat_panel.tscn", "ChatPanel")
	chat_panel = c[0]
	chat_log = RichTextLabel.new()
	chat_log.custom_minimum_size = Vector2(0, 220)
	chat_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chat_log.clip_contents = true
	chat_log.add_theme_font_size_override("normal_font_size", 20)
	chat_log.scroll_following = true
	_set_accessible(chat_log, "Chat log.", "Recent chat messages. New messages are announced once when received.")
	c[1].add_child(chat_log)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Type a message, then Enter."
	chat_input.custom_minimum_size = Vector2(0, 48)
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.add_theme_font_size_override("font_size", 22)
	_tag_line_edit(chat_input, "Chat message.", "Type a message. Enter sends it. Escape closes chat.")
	chat_input.text_submitted.connect(_on_chat_submitted)
	c[1].add_child(chat_input)
	_button(c[1], "Close chat (Escape).", func() -> void: hide_panels())

	var h = _panel("Help", "res://scenes/menus/help_panel.tscn", "HelpPanel")
	help_panel = h[0]
	help_box = h[1]
	_build_help()

	var g = _panel("GPS", "res://scenes/menus/gps_panel.tscn", "GpsPanel")
	gps_panel = g[0]
	gps_box = g[1]
	_build_gps()

	var lg = _panel("Announcement Log", "res://scenes/menus/announcement_log_panel.tscn", "AnnouncementLogPanel")
	log_panel = lg[0]
	log_box = lg[1]

	var wn = _panel(version_info.WHATS_NEW_TITLE, "res://scenes/menus/whats_new_panel.tscn", "WhatsNewPanel")
	whats_new_panel = wn[0]
	whats_new_box = wn[1]
	_build_whats_new()


func _fit_announcement_label() -> void:
	if not announce_label:
		return
	var viewport_size = get_viewport().get_visible_rect().size
	if viewport_size.x <= 0:
		return
	# Reserve bottom-right space for the version link at every text
	# size; plain announcement text wraps in the remaining width and
	# grows upward from the earlier bottom-left placement, so wrapped
	# lines are not clipped and no backing bar is drawn.
	var announce_width = clampf(viewport_size.x - 396.0, 280.0, 820.0)
	announce_label.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	announce_label.offset_left = 18
	announce_label.offset_right = 18 + announce_width
	announce_label.offset_bottom = -12
	announce_label.offset_top = -12 - maxf(52.0, announce_label.get_minimum_size().y)
	announce_label.clip_contents = false


func _fit_all_panels() -> void:
	var viewport_size = get_viewport().get_visible_rect().size
	if viewport_size.x > 0:
		if hud_panel:
			var hud_width = clampf(viewport_size.x - 28.0, 280.0, 760.0)
			hud_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
			hud_panel.offset_left = 14
			hud_panel.offset_top = 10
			hud_panel.offset_right = 14 + hud_width
			hud_panel.offset_bottom = 64
			hud_panel.clip_contents = true
		_fit_announcement_label()
	for box in all_boxes:
		_fit_panel(box)


func all_panels() -> Array:
	return [menu_panel, join_panel, options_panel, keybind_panel, pause_panel, fire_panel, inv_panel, chat_panel, help_panel, gps_panel, log_panel, whats_new_panel]


func hide_panels() -> void:
	for p in all_panels():
		if p:
			p.visible = false
	if announce_label:
		announce_label.visible = true
	if hud_panel:
		hud_panel.visible = in_game
	if in_game:
		get_viewport().gui_release_focus()


func show_panel(panel: Control) -> void:
	var suppress = suppress_next_button_speech
	suppress_next_button_speech = false
	hide_panels()
	last_button_spoken = null
	panel.visible = true
	if announce_label:
		# Announcement text never overlaps an open menu panel.
		# It remains visible on the main menu and in gameplay.
		announce_label.visible = panel == menu_panel
	if hud_panel:
		hud_panel.visible = false
	_fit_all_panels()
	_sync_panel_accessibility(panel)
	# First live button (chat: the message field). Dying buttons from a
	# just-rebuilt panel are excluded, so focus can never land on a
	# control that is about to be freed.
	_focus_entry(panel, _default_entry(panel), suppress)
	_focus_guard()


func _build_whats_new() -> void:
	_label(whats_new_box, version_info.display_text(), 20)
	for entry in version_info.whats_new_entries():
		var entry_button = _button(whats_new_box, entry, func(e: String = entry) -> void: speak(e))
		entry_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry_button.custom_minimum_size = Vector2(0, maxf(76.0, entry_button.custom_minimum_size.y))
		entry_button.add_theme_font_size_override("font_size", 20)
		_set_accessible(entry_button, entry, "What's new entry. Press Enter or Space to hear this entry.")
	var changelog_button = _button(whats_new_box, "Open all changes since last update (text document).", func() -> void: _open_changelog_document())
	changelog_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	changelog_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	changelog_button.custom_minimum_size = Vector2(0, maxf(76.0, changelog_button.custom_minimum_size.y))
	changelog_button.add_theme_font_size_override("font_size", 20)
	_set_accessible(changelog_button, changelog_button.text, "Link button. Press Enter or Space to open a plain text document listing all additions since the last update on this device.")
	var close_button = _button(whats_new_box, "Close what's new (Escape).", func() -> void: _close_whats_new())
	_set_accessible(close_button, close_button.text, "Button. Press Enter or Space to close What's new and return focus to the version link.")


func _open_changelog_document() -> void:
	var result: Dictionary = version_info.open_changelog()
	speak(str(result.get("message", "Could not open the changes document.")))
	# Focus stays on / returns to the changelog link.
	var entries = _panel_entries(whats_new_panel)
	for entry in entries:
		if _entry_text(entry).begins_with("Open all changes"):
			_focus_entry(whats_new_panel, entry, false)
			break


func _open_whats_new() -> void:
	# Announce the popup title/version only; entries are selectable
	# one at a time and are not read automatically as a whole screen.
	suppress_next_button_speech = true
	show_panel(whats_new_panel)
	speak("%s. %s" % [version_info.WHATS_NEW_TITLE, version_info.display_text()])


func _close_whats_new() -> void:
	show_panel(menu_panel)
	if version_link_button != null:
		_focus_entry(menu_panel, version_link_button, true)
		speak(version_link_button.text)


func _open_options(from_panel: Control) -> void:
	options_return = from_panel
	options_return_text = ""
	options_return_index = -1
	if from_panel != null:
		var owner = get_viewport().gui_get_focus_owner()
		if owner != null and _focus_owner_valid(from_panel):
			options_return_text = _entry_text(owner)
			options_return_index = _panel_entries(from_panel).find(owner)
	if options_back_button:
		options_back_button.text = "Back to pause menu (Escape)." if from_panel == pause_panel else "Back to main menu (Escape)."
		options_back_button.accessibility_name = options_back_button.text
	show_panel(options_panel)


func _close_options() -> void:
	var back = options_return if options_return else menu_panel
	var wanted_text = options_return_text
	var wanted_index = options_return_index
	options_return = null
	options_return_text = ""
	options_return_index = -1
	if back == menu_panel and not in_game:
		show_panel(menu_panel)
	else:
		show_panel(back)
	var entry = _choose_entry(back, wanted_text, wanted_index)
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
		var owner = get_viewport().gui_get_focus_owner()
		if owner != null and _focus_owner_valid(from_panel):
			help_return_text = _entry_text(owner)
			help_return_index = _panel_entries(from_panel).find(owner)
	show_panel(help_panel)


func close_help() -> void:
	if help_return and is_instance_valid(help_return):
		var back = help_return
		var wanted_text = help_return_text
		var wanted_index = help_return_index
		help_return = null
		help_return_text = ""
		help_return_index = -1
		show_panel(back)
		var entry = _choose_entry(back, wanted_text, wanted_index)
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
	var now = Time.get_ticks_msec()
	if now < activation_lock_until_msec:
		return
	last_activation_msec = now
	last_activation_text = "Join with PIN."
	activation_lock_until_msec = now + ACTIVATION_LOCK_MSEC
	start_pin_search(pin_input.text.strip_edges())


func _submit_join_address() -> void:
	var now = Time.get_ticks_msec()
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
	if announce_label:
		announce_label.visible = true
	if hud_panel:
		hud_panel.visible = false
	_fit_all_panels()
	if menu_buttons.size() > focus_index:
		_focus_entry(menu_panel, menu_buttons[focus_index], true)
	_focus_guard()
	speak(message)


func any_panel_open() -> bool:
	for p in all_panels():
		if p and p.visible:
			return true
	return false



func _build_help() -> void:
	var wanted = _focused_text(help_box)
	var wanted_index = _focused_entry_index(help_panel)
	_clear_box(help_box)
	var k = func(action: String) -> String: return _key_name(_bound_key(action))
	var entries = [
		"Movement: %s, %s, %s, %s keys." % [k.call("move_forward"), k.call("strafe_left"), k.call("move_back"), k.call("strafe_right")],
		"Turn: %s and %s keys, or Left and Right arrow keys. Look: %s and %s keys." % [k.call("turn_left"), k.call("turn_right"), k.call("look_up"), k.call("look_down")],
		"Jump: %s key." % k.call("jump"),
		"Interact and gather: %s key." % k.call("interact"),
		"Sonar scan: %s key or Tab key. The partner is always named first." % k.call("sonar"),
		"GPS: %s key. Choose camp, lake shore, forest edge, stone outcrop, or partner." % k.call("gps"),
		"Spoken map: %s key." % k.call("spoken_map"),
		"Announcement log: %s key. Entries are selectable one at a time." % k.call("announcement_log"),
		"Repeat last announcement: %s key." % k.call("repeat_announcement"),
		"Stop current speech: %s key. Temporary only." % k.call("stop_speech"),
		"Speech On/Off: Options, Speech: On or Off.",
		"Inventory and crafting: %s key. Crafting is done in the inventory screen." % k.call("inventory"),
		"Status readout: %s key. Camp direction: %s key. Partner direction: %s key." % [k.call("status"), k.call("camp_direction"), k.call("partner_direction")],
		"Partner beacon on or off: %s key." % k.call("partner_beacon"),
		"Place block: %s key. Remove placed block: %s key. Change selected block: %s key." % [k.call("place_block"), k.call("remove_block"), k.call("change_block")],
		"Chat: %s key opens chat in game." % k.call("chat"),
		"Enter activates selected item or submits text.",
		"Escape key closes one menu level. In game, Escape opens pause (Options, Save, exit). At main menu, Escape does nothing.",
		"Help: %s key only opens help, or closes help when help is open. In text fields, that key types its letter and does nothing else." % k.call("help"),
		"Keybinds: Options, Keybind settings. Select action, press new key. Escape cancels.",
		"Reserved keys: Escape, Enter, Space, Tab.",
		"Used key: actions swap keys; none is unbound.",
		"Save keybind settings: named profiles on this device. Load, overwrite, or delete profiles there.",
		"Reset keybinds to defaults keeps saved profiles.",
		"Accessibility: only selected item is spoken, never whole screen.",
		"Menus have titles. Controls speak name and value/state. Focus has a bright outline.",
		"Options: Text size, Speech On/Off, Camera motion. Escape returns focus.",
		"Version link: bottom right of main menu. Down from Exit game reaches it; Up returns.",
		"Tab/Shift+Tab include version link. Enter/Space opens What's new. Escape/Close returns focus.",
		"Menus: Up/Down and Tab move selection. Left/Right adjust sliders; in game they turn.",
		"Enter/Space activates selected item. Only selected item is spoken.",
		"If focus is lost, next key restores it. Recovery Enter/Space does not activate. No mouse needed.",
		"Join Game: Cancel Join or Escape cancels and returns to main menu.",
		"LAN: one instance per computer, same network.",
		"Host: New Game. Hear LAN address, port, 6-digit PIN.",
		"Partner: Join Game, enter PIN, Join with PIN. Status %s repeats address/PIN." % k.call("status"),
		"Firewall: allow LakeSong on private networks. UDP 47771 discovery; TCP 47770 game.",
		"If discovery is blocked, use Join by Address with address, port, PIN.",
		"Cooking sound: boiling water bubbles gradually faster as soup nears done, then stop.",
		"Sound volume controls boiling. Speech Off/stop does not silence it.",
		"Water: fill jug or pot at lake with %s." % k.call("interact"),
		"Full jug adds water to pot on campfire. Empty/remove pot in campfire menu.",
		"Rocks/trees are solid. Step onto low rocks/blocks; slide along solids.",
		"If overlap occurs, player is moved clear automatically. No recovery key needed.",
		"Crash log: lakesong_crash_log.txt in user folder. Action names only; no chat/PIN/addresses.",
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
	var partner_part = describe_target("Partner", partner_pos) if partner_known else "Partner not connected."
	return "Map. %s %s %s %s %s" % [
		describe_target("Camp", CAMP),
		describe_target("Lake Shore", Vector3(7, 0, 7)),
		describe_target("Forest Edge", Vector3(-11, 0, -8)),
		describe_target("Stone Outcrop", Vector3(11, 0, -11)),
		partner_part]


func _refresh_log_panel() -> void:
	var wanted = _focused_text(log_box)
	var wanted_index = _focused_entry_index(log_panel)
	_clear_box(log_box)
	if announcement_log.is_empty():
		_label(log_box, "The announcement log is empty.")
	for i in range(announcement_log.size() - 1, -1, -1):
		var entry = announcement_log[i]
		_button(log_box, entry, func(e: String = entry) -> void: speak(e, true, false), false)
	_button(log_box, "Clear log.", func() -> void:
		announcement_log.clear()
		_refresh_log_panel()
		speak("Announcement log cleared."))
	_button(log_box, "Close announcement log (Escape).", func() -> void: hide_panels())
	_restore_focus(log_box, log_panel, wanted, wanted_index)


func _focused_text(box: VBoxContainer) -> String:
	for child in box.get_children():
		if child is Control and not _is_dying(child) and (child as Control).has_focus():
			return _entry_text(child)
	return ""


func _focused_entry_index(panel: Control) -> int:
	var owner = get_viewport().gui_get_focus_owner()
	if owner == null or _is_dying(owner):
		return focus_intended_index if focus_intended_panel == panel else -1
	return _panel_entries(panel).find(owner)


func _sync_panel_accessibility(panel: Control) -> void:
	# Keep AccessKit names in sync with dynamic labels (speech toggle,
	# help/stop keys, inventory have/need, campfire state, keybinds)
	# and set a logical Tab chain in entry order, contained in panel.
	var entries = _panel_entries(panel)
	for i in entries.size():
		var e = entries[i] as Control
		if e is Button:
			e.accessibility_name = (e as Button).text
		elif e is HSlider:
			e.accessibility_name = str(e.get_meta("focus_label", e.name))
			e.accessibility_description = "Slider. Value %s. Left and Right arrow keys adjust." % _slider_value_text(e as HSlider)
		elif e is LineEdit:
			e.accessibility_name = str(e.get_meta("focus_label", e.name))
		var prev = entries[(i - 1 + entries.size()) % entries.size()] as Control
		var nxt = entries[(i + 1) % entries.size()] as Control
		e.focus_previous = e.get_path_to(prev)
		e.focus_next = e.get_path_to(nxt)
		e.focus_neighbor_top = e.get_path_to(prev)
		e.focus_neighbor_bottom = e.get_path_to(nxt)


func _restore_focus(box: VBoxContainer, panel: Control, wanted: String, wanted_index: int = -1) -> void:
	# Synchronous restore to the live replacement entry. The old
	# deferred version could grab the queued-for-deletion button with
	# the same text; when it freed a frame later, focus became null
	# and keyboard access to the menu was lost until a mouse click.
	_fit_panel(box)
	_sync_panel_accessibility(panel)
	if not panel.visible:
		return
	if wanted == "" and focus_intended_panel == panel:
		wanted = focus_intended_text
		wanted_index = focus_intended_index
	var entry = _choose_entry(panel, wanted, wanted_index)
	# Suppress entry speech here: the action feedback speaks instead.
	# Guard recovery (focus actually lost) speaks the entry once.
	_focus_entry(panel, entry, true)


func _clear_box(box: VBoxContainer, keep_title: bool = true) -> void:
	var children = box.get_children()
	for i in range(children.size() - 1, -1, -1):
		if keep_title and i == 0:
			continue
		var child = children[i]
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
	var wanted = _focused_text(fire_box)
	var wanted_index = _focused_entry_index(fire_panel)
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
	var wanted = _focused_text(inv_box)
	var wanted_index = _focused_entry_index(inv_panel)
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


