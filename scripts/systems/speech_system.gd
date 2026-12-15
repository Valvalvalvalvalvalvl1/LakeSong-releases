extends Node
## Speech/settings system: persisted settings, built-in speech, announcements.
## Separate Godot node; host is the LakeSong coordinator (scripts/main.gd).
## State remains on the host and is forwarded through the proxies below,
## so behavior is identical to the pre-refactor monolith.

var host: Node

const SETTINGS_PATH := "user://lakesong_settings.cfg"
const LOG_MAX := 50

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
var camera:
	get: return host.camera
	set(value): host.camera = value
var env:
	get: return host.env
	set(value): host.env = value
var audio:
	get: return host.audio
	set(value): host.audio = value
var announce_label:
	get: return host.announce_label
	set(value): host.announce_label = value
var speech_toggle_button:
	get: return host.speech_toggle_button
	set(value): host.speech_toggle_button = value
var announcement_log:
	get: return host.announcement_log
	set(value): host.announcement_log = value
var last_spoken:
	get: return host.last_spoken
	set(value): host.last_spoken = value
var last_announce_text:
	get: return host.last_announce_text
	set(value): host.last_announce_text = value
var last_announce_msec:
	get: return host.last_announce_msec
	set(value): host.last_announce_msec = value
var speech_spoken_count:
	get: return host.speech_spoken_count
	set(value): host.speech_spoken_count = value

func _load_settings() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		speech_rate = float(cfg.get_value("s", "speech_rate", speech_rate))
		speech_volume = float(cfg.get_value("s", "speech_volume", speech_volume))
		sound_volume = clampf(float(cfg.get_value("s", "sound_volume", sound_volume)), 0.0, 1.0) if is_finite(float(cfg.get_value("s", "sound_volume", sound_volume))) else 0.8
		universal_volume = clampf(float(cfg.get_value("s", "universal_volume", sound_volume)), 0.0, 1.0) if is_finite(float(cfg.get_value("s", "universal_volume", sound_volume))) else 0.8
		universal_enabled = bool(cfg.get_value("s", "universal_enabled", true))
		music_volume = clampf(float(cfg.get_value("s", "music_volume", 0.5)), 0.0, 1.0) if is_finite(float(cfg.get_value("s", "music_volume", 0.5))) else 0.5
		music_enabled = bool(cfg.get_value("s", "music_enabled", true))
		ping_volume = clampf(float(cfg.get_value("s", "ping_volume", 0.8)), 0.0, 1.0) if is_finite(float(cfg.get_value("s", "ping_volume", 0.8))) else 0.8
		ping_enabled = bool(cfg.get_value("s", "ping_enabled", true))
		effects_volume = clampf(float(cfg.get_value("s", "effects_volume", 1.0)), 0.0, 1.0) if is_finite(float(cfg.get_value("s", "effects_volume", 1.0))) else 1.0
		effects_enabled = bool(cfg.get_value("s", "effects_enabled", true))
		announce_amount = int(cfg.get_value("s", "announce_amount", announce_amount))
		brightness = float(cfg.get_value("s", "brightness", brightness))
		saturation = float(cfg.get_value("s", "saturation", saturation))
		fov = float(cfg.get_value("s", "fov", fov))
		text_scale = clampf(float(cfg.get_value("s", "text_scale", text_scale)), 0.8, 1.6)
		camera_motion = bool(cfg.get_value("s", "camera_motion", camera_motion))
		if cfg.has_section_key("s", "speech_voice_id"): cfg.erase_section_key("s", "speech_voice_id")  # removed Speech Voice selection; sanitize old settings
		speech_enabled = bool(cfg.get_value("s", "speech_enabled", speech_enabled))
	if speech_toggle_button:
		speech_toggle_button.text = speech_toggle_label()
		speech_toggle_button.accessibility_name = speech_toggle_button.text
		speech_toggle_button.accessibility_description = "Toggle button. Speech is currently %s. Press Enter or Space to turn speech %s." % ["on" if speech_enabled else "off", "off" if speech_enabled else "on"]


func _save_settings() -> void:
	var cfg = ConfigFile.new()
	cfg.load(SETTINGS_PATH)  # preserve keybinds section owned by KeybindSettings node
	cfg.set_value("s", "speech_rate", speech_rate)
	cfg.set_value("s", "speech_volume", speech_volume)
	cfg.set_value("s", "sound_volume", universal_volume)
	cfg.set_value("s", "universal_volume", universal_volume)
	cfg.set_value("s", "universal_enabled", universal_enabled)
	cfg.set_value("s", "music_volume", music_volume)
	cfg.set_value("s", "music_enabled", music_enabled)
	cfg.set_value("s", "ping_volume", ping_volume)
	cfg.set_value("s", "ping_enabled", ping_enabled)
	cfg.set_value("s", "effects_volume", effects_volume)
	cfg.set_value("s", "effects_enabled", effects_enabled)
	cfg.set_value("s", "announce_amount", announce_amount)
	cfg.set_value("s", "brightness", brightness)
	cfg.set_value("s", "saturation", saturation)
	cfg.set_value("s", "fov", fov)
	cfg.set_value("s", "text_scale", text_scale)
	cfg.set_value("s", "camera_motion", camera_motion)
	if cfg.has_section_key("s", "speech_voice_id"): cfg.erase_section_key("s", "speech_voice_id")  # removed Speech Voice selection; sanitize old settings
	cfg.set_value("s", "speech_enabled", speech_enabled)
	cfg.save(SETTINGS_PATH)


func _apply_settings() -> void:
	if camera:
		camera.fov = fov
	if env and env.environment:
		env.environment.adjustment_brightness = brightness
		env.environment.adjustment_saturation = saturation
	for pair in [["universal_volume", universal_volume, 0.8], ["music_volume", music_volume, 0.5], ["ping_volume", ping_volume, 0.8], ["effects_volume", effects_volume, 1.0]]:
		if not is_finite(float(pair[1])):
			set(pair[0], pair[2])
	universal_volume = clampf(universal_volume, 0.0, 1.0)
	music_volume = clampf(music_volume, 0.0, 1.0)
	ping_volume = clampf(ping_volume, 0.0, 1.0)
	effects_volume = clampf(effects_volume, 0.0, 1.0)
	sound_volume = universal_volume
	if audio:
		audio._ensure_ready()
		# Universal affects Music/Ping/Effects only. Speech is separate.
		for spec in [["Music", music_volume, music_enabled], ["Ping", ping_volume, ping_enabled], ["Effects", effects_volume, effects_enabled]]:
			var bus_index = AudioServer.get_bus_index(spec[0])
			if bus_index >= 0:
				var level = universal_volume * float(spec[1])
				AudioServer.set_bus_mute(bus_index, not universal_enabled or not bool(spec[2]) or level <= 0.0)
				AudioServer.set_bus_volume_db(bus_index, -80.0 if level <= 0.0 else linear_to_db(level))
		audio.volume_db = -80.0 if not universal_enabled or universal_volume <= 0.0 else linear_to_db(universal_volume)
	# Text size: scale UI content; panels scroll instead of clipping.
	get_tree().root.content_scale_factor = clampf(text_scale, 0.8, 1.6)
	_save_settings()

# ---------------------------------------------------------------- keybinds
# Architecture: KeybindSettings node (scripts/settings/) owns binding
# data, persistence, and profiles. KeybindSettingsPanel scene
# (scenes/menus/ + scripts/menus/) owns the menu and capture state.
# Main only instantiates/connects them, routes panel visibility and
# capture keys, and queries bindings for input/help/labels.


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
		announce_label.accessibility_name = text
	if not speech_enabled:
		return  # Speech: Off. Log/HUD above still record visually.
	speech_spoken_count += 1
	if DisplayServer.get_name() == "headless":
		return
	if interrupt:
		DisplayServer.tts_stop()
	# Empty voice identifier: use the default system voice. Do not
	# enumerate or select voices; the removed Speech Voice button's
	# voice-list enumeration caused a freeze and memory jump.
	DisplayServer.tts_speak(text, "", int(speech_volume), 1.0, speech_rate)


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
		speech_toggle_button.accessibility_name = speech_toggle_button.text
		speech_toggle_button.accessibility_description = "Toggle button. Speech is currently %s. Press Enter or Space to turn speech %s." % ["on" if speech_enabled else "off", "off" if speech_enabled else "on"]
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
	var now = Time.get_ticks_msec()
	if text == last_announce_text and now - last_announce_msec < 4000:
		return
	last_announce_text = text
	last_announce_msec = now
	speak(text, interrupt)


