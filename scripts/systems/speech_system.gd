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
var camera_motion:
	get: return host.camera_motion
	set(value): host.camera_motion = value
var speech_voice_id:
	get: return host.speech_voice_id
	set(value): host.speech_voice_id = value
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
var _tts_voices_cache:
	get: return host._tts_voices_cache
	set(value): host._tts_voices_cache = value
var speech_spoken_count:
	get: return host.speech_spoken_count
	set(value): host.speech_spoken_count = value

func _load_settings() -> void:
	var cfg = ConfigFile.new()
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
	var cfg = ConfigFile.new()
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
	var now = Time.get_ticks_msec()
	if text == last_announce_text and now - last_announce_msec < 4000:
		return
	last_announce_text = text
	last_announce_msec = now
	speak(text, interrupt)


