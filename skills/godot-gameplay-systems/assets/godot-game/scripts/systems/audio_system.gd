class_name AudioSystem
extends Node
## Minimal runtime audio. Synthesizes a short pickup blip into an AudioStreamWAV at
## startup (no bundled asset needed) and varies pitch per relay. Replace the
## generated stream with imported .ogg/.wav assets from godot-audio-generator for a
## finished game; the trigger points stay the same.

const SAMPLE_RATE := 44100
const BASE_FREQUENCY := 320.0

var _player: AudioStreamPlayer

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.stream = _build_blip()
	_player.volume_db = -8.0
	add_child(_player)

func play_pickup(index: int) -> void:
	if _player.stream == null:
		return
	_player.pitch_scale = (BASE_FREQUENCY + index * 22.0) / BASE_FREQUENCY
	_player.play()

func _build_blip() -> AudioStreamWAV:
	var duration := 0.2
	var count := int(SAMPLE_RATE * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for n in count:
		var t := float(n) / SAMPLE_RATE
		var phase := BASE_FREQUENCY * t
		var triangle := 2.0 * absf(2.0 * (phase - floor(phase + 0.5))) - 1.0
		var envelope := exp(-t * 16.0)
		var sample := clampf(triangle * envelope, -1.0, 1.0)
		bytes.encode_s16(n * 2, int(sample * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav
