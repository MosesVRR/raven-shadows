extends Node

const SAMPLE_RATE := 22050
const RUN = preload("res://assets/audio/coastal_run.wav")
const EFFECTS := {
	"cannon": preload("res://assets/audio/cannon.wav"),
	"launch": preload("res://assets/audio/launch.wav"),
	"blast": preload("res://assets/audio/blast.wav"),
	"approach": preload("res://assets/audio/approach.wav"),
	"touchdown": preload("res://assets/audio/touchdown.wav"),
	"pickup": preload("res://assets/audio/pickup.wav"),
	"alarm": preload("res://assets/audio/alarm.wav")
}
var voices := {}

var music_player: AudioStreamPlayer
var current_track := ""
var track_cache: Dictionary = {}

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -17.0
	music_player.bus = "Master"
	add_child(music_player)
	var track := RUN.duplicate() as AudioStreamWAV
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_end = roundi(track.get_length() * track.mix_rate)
	track_cache["combat"] = track
	for key in EFFECTS:
		var voice := AudioStreamPlayer.new()
		voice.stream = EFFECTS[key]
		voice.max_polyphony = 3 if key == "blast" else 1
		add_child(voice)
		voices[key] = voice


func play_effect(key: String, pitch := 1.0) -> void:
	var voice: AudioStreamPlayer = voices[key]
	voice.volume_db = -11 if key == "blast" else -7
	voice.pitch_scale = pitch
	voice.play()


func stop_all() -> void:
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()


func set_track(track_name: String) -> void:
	if current_track == track_name:
		return
	current_track = track_name
	if track_name == "landing":
		music_player.stop()
		play_effect("approach")
		return
	voices["approach"].stop()
	if not track_cache.has(track_name):
		track_cache[track_name] = _make_track(track_name)
	music_player.stream = track_cache[track_name]
	music_player.play()


func play_ui() -> void:
	_play_tone(740.0, 990.0, 0.075, 0.13)


func play_shot() -> void:
	play_effect("cannon")


func play_hit() -> void:
	_play_tone(170.0, 68.0, 0.12, 0.16)


func play_bomb() -> void:
	play_effect("blast", 0.62)


func _play_tone(start_hz: float, end_hz: float, seconds: float, volume: float) -> void:
	var player := AudioStreamPlayer.new()
	player.volume_db = -2.0
	add_child(player)
	player.stream = _make_sweep(start_hz, end_hz, seconds, volume)
	player.finished.connect(player.queue_free)
	player.play()


func _make_sweep(start_hz: float, end_hz: float, seconds: float, volume: float) -> AudioStreamWAV:
	var samples := int(SAMPLE_RATE * seconds)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	var phase := 0.0
	for i in samples:
		var t := float(i) / float(samples)
		var frequency := lerpf(start_hz, end_hz, t)
		phase += TAU * frequency / SAMPLE_RATE
		var envelope := (1.0 - t) * (1.0 - t)
		var sample := int(clampf(sin(phase) * envelope * volume, -1.0, 1.0) * 32767.0)
		bytes[i * 2] = sample & 0xff
		bytes[i * 2 + 1] = (sample >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = bytes
	return stream


func _make_track(track_name: String) -> AudioStreamWAV:
	var menu_notes: Array[float] = [110.0, 164.8, 220.0, 164.8, 130.8, 196.0, 261.6, 196.0, 98.0, 146.8, 196.0, 146.8, 110.0, 164.8, 220.0, 164.8]
	var hangar_notes: Array[float] = [82.4, 123.5, 164.8, 123.5, 73.4, 110.0, 146.8, 110.0, 87.3, 130.8, 174.6, 130.8, 65.4, 98.0, 130.8, 98.0]
	var combat_notes: Array[float] = [146.8, 220.0, 293.7, 220.0, 164.8, 246.9, 329.6, 246.9, 130.8, 196.0, 261.6, 196.0, 174.6, 261.6, 349.2, 261.6]
	var notes := combat_notes if track_name == "combat" else hangar_notes if track_name == "hangar" else menu_notes
	var beat_seconds := 0.22 if track_name == "combat" else 0.34
	var seconds := beat_seconds * 16.0
	var samples := int(SAMPLE_RATE * seconds)
	var bytes := PackedByteArray()
	bytes.resize(samples * 2)
	for i in samples:
		var t := float(i) / SAMPLE_RATE
		var step := int(t / beat_seconds) % notes.size()
		var note_age := fposmod(t, beat_seconds) / beat_seconds
		var melody_hz: float = notes[step]
		var bass_hz: float = notes[int(step / 4) * 4] * 0.5
		var melody := (1.0 if sin(TAU * melody_hz * t) >= 0.0 else -1.0) * (1.0 - note_age) * 0.085
		var bass := sin(TAU * bass_hz * t) * 0.10
		var pad := sin(TAU * (melody_hz * 0.5) * t) * 0.035
		var sample := int(clampf(melody + bass + pad, -0.85, 0.85) * 32767.0)
		bytes[i * 2] = sample & 0xff
		bytes[i * 2 + 1] = (sample >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = samples
	stream.data = bytes
	return stream
