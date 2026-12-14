class_name LakeAudio
extends Node
## Procedural sound effects synthesized in code. No audio assets.
## Distinct cues: footsteps per surface, collision, success, gather,
## splash, fire crackle, boiling progress loop, cooking complete, beacon,
## UI move. All procedural coded tones/noise; no recorded/generated assets.

const RATE := 22050

var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var next_player := 0
var volume_db := -2.0
var play_count := 0
var last_play_name := ""
var last_player: AudioStreamPlayer
# One reused positional player for the cooking boil. It is never created
# per state change, so repeated cooking/sync cycles cannot accumulate
# audio players or orphan nodes.
var boiling_player: AudioStreamPlayer3D
var music_player: AudioStreamPlayer
var boiling_active := false
var boiling_progress := 0.0
var boiling_start_count := 0
var boiling_stop_count := 0
const BOILING_BASE_BUBBLES_PER_SECOND := 7.0


func _ready() -> void:
	_ensure_ready()

func _ensure_ready() -> void:
	if not players.is_empty() and not streams.is_empty():
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	var master_bus = AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, false)
		AudioServer.set_bus_volume_db(master_bus, 0.0)
	for bus_name in ["Music", "Ping", "Effects"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var bus_index = AudioServer.bus_count - 1
			AudioServer.set_bus_name(bus_index, bus_name)
			AudioServer.set_bus_send(bus_index, "Master")
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "Effects"
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		p.volume_db = volume_db
		add_child(p)
		players.append(p)
	boiling_player = AudioStreamPlayer3D.new()
	boiling_player.bus = "Effects"
	boiling_player.process_mode = Node.PROCESS_MODE_ALWAYS
	boiling_player.unit_size = 3.0
	boiling_player.max_distance = 24.0
	boiling_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	boiling_player.panning_strength = 1.0
	add_child(boiling_player)
	_build()
	boiling_player.stream = streams["boiling_loop"]
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	music_player.bus = "Music"
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.volume_db = -18.0
	music_player.stream = streams["music_loop"]
	add_child(music_player)
	music_player.play()


func shutdown() -> void:
	# Stop every player and drop stream references before exit.
	# A player still playing at quit keeps its AudioStreamPlaybackWAV
	# (and the AudioStreamWAV it references) alive past ObjectDB
	# cleanup: exactly the 2 leaked instances seen on Windows exit.
	stop_boiling()
	for p in players:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	if is_instance_valid(boiling_player):
		boiling_player.stop()
		boiling_player.stream = null
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.stream = null
	streams.clear()


func _exit_tree() -> void:
	shutdown()


func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v := clampf(samples[i], -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w


func _tone(freq: float, dur: float, vol: float, slide_to: float = 0.0, harmonics: float = 0.3) -> AudioStreamWAV:
	var n := int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / RATE
		var f := freq if slide_to <= 0.0 else lerpf(freq, slide_to, float(i) / n)
		phase += TAU * f / RATE
		var env := sin(PI * float(i) / n)
		s[i] = vol * env * (sin(phase) + harmonics * sin(phase * 2.0)) / (1.0 + harmonics)
	return _wav(s)


func _noise(dur: float, vol: float, lowpass: float, seed_value: int = 7) -> AudioStreamWAV:
	# lowpass 0..1: lower is duller (stone/wood), higher is brighter (grass).
	var n := int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var last := 0.0
	for i in n:
		var white := rng.randf_range(-1.0, 1.0)
		last = lerpf(last, white, lowpass)
		var env := 1.0 - float(i) / n
		s[i] = vol * env * env * last
	return _wav(s)


func _mix(parts: Array) -> AudioStreamWAV:
	# parts: Array of [start_seconds, AudioStreamWAV]
	var total := 0
	for part in parts:
		total = maxi(total, int(part[0] * RATE) + part[1].data.size() / 2)
	var s := PackedFloat32Array()
	s.resize(total)
	for part in parts:
		var off := int(part[0] * RATE)
		var d: PackedByteArray = part[1].data
		for i in d.size() / 2:
			s[off + i] += d.decode_s16(i * 2) / 30000.0
	return _wav(s)


func _boiling_loop() -> AudioStreamWAV:
	# Four-second seamless procedural boil: low filtered-noise wash plus
	# deterministic bubble chirps. Playback pitch_scale is the loading
	# cue: raising it speeds the bubble rate and pitch together.
	var dur := 4.0
	var n := int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 47770
	var last := 0.0
	for i in n:
		var white := rng.randf_range(-1.0, 1.0)
		last = lerpf(last, white, 0.16)
		# Gentle slow swell; integer cycles keep the loop seamless.
		var swell := 0.82 + 0.18 * sin(TAU * 2.0 * float(i) / n)
		s[i] = 0.16 * swell * last
	var bubble_count := int(BOILING_BASE_BUBBLES_PER_SECOND * dur)
	for b in bubble_count:
		var start := int(rng.randf_range(0.0, dur) * RATE)
		var blen := int(rng.randf_range(0.045, 0.11) * RATE)
		var f0 := rng.randf_range(260.0, 620.0)
		var f1 := f0 * rng.randf_range(0.55, 0.8)
		var amp := rng.randf_range(0.12, 0.28)
		var phase := 0.0
		for j in blen:
			var frac := float(j) / maxf(float(blen), 1.0)
			var freq := lerpf(f0, f1, frac)
			phase += TAU * freq / RATE
			var env := sin(PI * frac)
			# Wrap into the loop instead of clipping at the seam.
			s[(start + j) % n] += amp * env * env * sin(phase)
	# Crossfade the tail into the head so the noise wash has no click.
	var fade := int(RATE * 0.2)
	for i in fade:
		var frac := float(i) / fade
		var tail := n - fade + i
		s[tail] = lerpf(s[tail], s[i], frac)
	var w := _wav(s)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w


static func boiling_pitch(progress: float) -> float:
	# Slow simmer to rapid boil. Smoothstep keeps the change gradual
	# early and clearly faster near completion; strictly monotonic.
	var p := clampf(progress, 0.0, 1.0)
	var eased := p * p * (3.0 - 2.0 * p)
	return lerpf(0.72, 1.7, eased)


static func boiling_bubble_rate(progress: float) -> float:
	return BOILING_BASE_BUBBLES_PER_SECOND * boiling_pitch(progress)


static func boiling_volume_scale(progress: float) -> float:
	var p := clampf(progress, 0.0, 1.0)
	return lerpf(0.55, 1.0, p)


func set_boiling(active: bool, progress: float = 0.0, world_pos: Vector3 = Vector3.ZERO) -> void:
	# Idempotent: state refreshes and multiplayer sync may call this
	# every frame; only a real transition starts or stops playback.
	if not active:
		stop_boiling()
		return
	boiling_progress = clampf(progress, 0.0, 1.0)
	_ensure_ready()
	if boiling_player == null:
		return
	boiling_player.global_position = world_pos
	boiling_player.pitch_scale = boiling_pitch(boiling_progress)
	boiling_player.volume_db = linear_to_db(boiling_volume_scale(boiling_progress))
	if not boiling_active:
		boiling_active = true
		boiling_start_count += 1
	if not boiling_player.playing:
		boiling_player.play()


func stop_boiling() -> void:
	if boiling_player and boiling_player.playing:
		boiling_player.stop()
	if boiling_active:
		boiling_active = false
		boiling_stop_count += 1
	boiling_progress = 0.0


func _music_loop() -> AudioStreamWAV:
	# Quiet 8-second procedural ambient pad, coded tones only.
	var dur := 8.0
	var n := int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var chords = [[220.0, 261.63, 329.63], [196.0, 246.94, 293.66], [174.61, 220.0, 261.63], [164.81, 196.0, 246.94]]
	for i in n:
		var t := float(i) / RATE
		var chord = chords[int(t / 2.0) % chords.size()]
		var fade = sin(PI * fmod(t, 2.0) / 2.0)
		var value = 0.0
		for freq in chord:
			value += sin(TAU * freq * t) + 0.25 * sin(TAU * freq * 2.0 * t)
		s[i] = 0.055 * (0.35 + 0.65 * fade) * value / 3.0
	var w := _wav(s)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w

func _build() -> void:
	streams["step_grass"] = _noise(0.16, 0.35, 0.55, 11)
	streams["step_dirt"] = _noise(0.14, 0.4, 0.3, 12)
	streams["step_stone"] = _noise(0.1, 0.45, 0.16, 13)
	streams["step_wood"] = _mix([[0.0, _tone(140.0, 0.12, 0.5)], [0.0, _noise(0.08, 0.25, 0.2, 14)]])
	streams["step_sand"] = _noise(0.2, 0.3, 0.7, 15)
	streams["splash"] = _noise(0.35, 0.4, 0.45, 16)
	streams["collision"] = _tone(90.0, 0.15, 0.55, 70.0)
	streams["success"] = _mix([[0.0, _tone(523.0, 0.14, 0.4)], [0.1, _tone(784.0, 0.2, 0.4)]])
	streams["gather"] = _mix([[0.0, _noise(0.12, 0.35, 0.6, 17)], [0.05, _tone(660.0, 0.12, 0.3)]])
	streams["place"] = _mix([[0.0, _tone(180.0, 0.12, 0.5)], [0.0, _noise(0.07, 0.3, 0.25, 18)]])
	streams["remove"] = _noise(0.18, 0.45, 0.35, 19)
	streams["ui_move"] = _tone(440.0, 0.09, 0.45)
	streams["ui_select"] = _tone(660.0, 0.14, 0.5)
	streams["error"] = _tone(196.0, 0.22, 0.4, 165.0)
	streams["beacon"] = _tone(880.0, 0.2, 0.5)
	streams["chat"] = _tone(988.0, 0.09, 0.25)
	streams["eat"] = _mix([[0.0, _noise(0.1, 0.3, 0.4, 20)], [0.16, _noise(0.1, 0.3, 0.4, 21)], [0.32, _tone(392.0, 0.18, 0.3)]])
	streams["fire_light"] = _mix([[0.0, _noise(0.5, 0.35, 0.5, 22)], [0.15, _tone(220.0, 0.4, 0.2, 330.0)]])
	streams["simmer"] = _mix([
		[0.0, _tone(180.0, 0.1, 0.3, 120.0)], [0.22, _tone(210.0, 0.09, 0.28, 140.0)],
		[0.45, _tone(160.0, 0.11, 0.3, 110.0)], [0.7, _noise(0.2, 0.12, 0.4, 23)]])
	streams["cook_done"] = _mix([
		[0.0, _tone(523.0, 0.16, 0.4)], [0.14, _tone(659.0, 0.16, 0.4)],
		[0.28, _tone(784.0, 0.3, 0.42)]])
	streams["scan"] = _tone(1046.0, 0.3, 0.42, 1568.0, 0.1)
	streams["test_sound"] = _mix([[0.0, _tone(523.0, 0.22, 0.65)], [0.2, _tone(784.0, 0.28, 0.65)]])
	streams["boiling_loop"] = _boiling_loop()
	streams["music_loop"] = _music_loop()


func play(name: String, vol_scale: float = 1.0, pitch: float = 1.0, bus_override: String = "") -> void:
	_ensure_ready()
	if not streams.has(name) or players.is_empty():
		return
	var p := players[next_player]
	next_player = (next_player + 1) % players.size()
	p.stream = streams[name]
	p.bus = bus_override if bus_override != "" else ("Ping" if name in ["scan", "beacon"] else "Effects")
	p.volume_db = linear_to_db(maxf(vol_scale, 0.001))
	p.pitch_scale = pitch
	last_play_name = name
	last_player = p
	play_count += 1
	p.play()
