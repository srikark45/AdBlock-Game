extends Node
## Sound effects (F009c). Every sound is synthesised in code when the game
## starts, so there are no audio files to import or credit.
##
## Usage from anywhere: Sfx.play("jump")
## Sounds: jump, stomp, close, pad, loaded, death, victory, click

const RATE := 22050
const VOICES := 8

var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # victory jingle plays while paused
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	set_volume(SaveData.get_setting("volume", 0.8))

	_sounds["jump"] = _make([_sweep(330, 660, 0.11, "square", 0.25)])
	_sounds["stomp"] = _make([_noise(0.09, 0.35), _sweep(160, 50, 0.14, "sine", 0.6)], true)
	_sounds["close"] = _make([_sweep(700, 1300, 0.06, "square", 0.22), _sweep(1100, 1900, 0.09, "square", 0.2)])
	_sounds["pad"] = _make([_sweep(180, 900, 0.22, "square", 0.22)])
	_sounds["loaded"] = _make([_sweep(1320, 1320, 0.07, "sine", 0.35), _sweep(1760, 1760, 0.22, "sine", 0.35)])
	_sounds["death"] = _make([_sweep(440, 70, 0.55, "saw", 0.3)])
	_sounds["victory"] = _make([
		_sweep(523, 523, 0.1, "square", 0.22), _sweep(659, 659, 0.1, "square", 0.22),
		_sweep(784, 784, 0.1, "square", 0.22), _sweep(1047, 1047, 0.32, "square", 0.22)])
	_sounds["shoot"] = _make([_sweep(1400, 500, 0.1, "square", 0.16)])
	_sounds["click"] = _make([_sweep(900, 900, 0.03, "square", 0.15)])


func play(sound: String) -> void:
	if not _sounds.has(sound):
		return
	var p := _players[_next]
	_next = (_next + 1) % VOICES
	p.stream = _sounds[sound]
	p.play()


## 0.0 (mute) to 1.0 (full). Saved with the player's progress.
func set_volume(v: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(0, v <= 0.0)


# --- synthesis -------------------------------------------------------------

## One segment: a tone gliding from f0 to f1 Hz with a quick attack and decay.
func _sweep(f0: float, f1: float, dur: float, wave: String, vol: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		phase += lerpf(f0, f1, t) / RATE
		var x := fmod(phase, 1.0)
		var s := 0.0
		match wave:
			"square": s = 1.0 if x < 0.5 else -1.0
			"saw": s = 2.0 * x - 1.0
			_: s = sin(TAU * x)
		out[i] = s * vol * _envelope(t, n)
	return out


func _noise(dur: float, vol: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		out[i] = randf_range(-1.0, 1.0) * vol * _envelope(float(i) / n, n)
	return out


func _envelope(t: float, n: int) -> float:
	var attack := minf(1.0, t * n / (RATE * 0.004))  # 4 ms fade-in, avoids clicks
	return attack * (1.0 - t) * (1.0 - t)


## Joins segments one after another, or mixes them on top of each other.
func _make(parts: Array, layered := false) -> AudioStreamWAV:
	var mix := PackedFloat32Array()
	if layered:
		for part in parts:
			if part.size() > mix.size():
				mix.resize(part.size())
			for i in part.size():
				mix[i] += part[i]
	else:
		for part in parts:
			mix.append_array(part)
	var bytes := PackedByteArray()
	bytes.resize(mix.size() * 2)
	for i in mix.size():
		bytes.encode_s16(i * 2, int(clampf(mix[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	return wav
