class_name SfxLibrary extends RefCounted
## Sound effects in the style of sfxr, synthesized in code. Copied from Villaclaro's
## scripts/audio/sfx_library.gd, trimmed to this game's effects, with the 16-bit stream writer of
## Villaclaro's MusicLibrary, which this game's MusicLibrary also uses (to_stream()).
## Each effect is a Dictionary of parameters:
## wave ("square", "triangle" or "noise"), "from" and "to" (pitch in Hz at the start and at the
## end, slid linearly; for noise, how many new random values per second), "time" (seconds),
## "volume", "decay" (power of the fade-out: 1 is linear, higher fades sooner) and optional
## "notes" (pitches played one after the other, each "time" long, instead of the slide). The
## «¡plop!» of a merge has one effect per level made (plop_id()) and the «clack» of a knock one
## per level of the creature (clack_id()): the bigger the creature, the lower they sound. The coin
## of each spark reaching the score (coin_id()) climbs a little with each one. build() caches each
## stream.

const CURSOR := "cursor"
const ACCEPT := "accept"
const CANCEL := "cancel"
const DROP := "drop"
const PRIZE := "prize"
const LOSE := "lose"
const SWAP := "swap"
const BREAK := "break"
const EARN := "earn"
const WHOOSH := "whoosh"
const MAGNET := "magnet"
const SPORES := "spores"
const FLAP := "flap"
const HOWL := "howl"
const RATE := 22050
const NOISE_SEED := 4321
## Samples of fade-in at the start of every sound (no click).
const FADE_IN := 40
## The plop of level 2 starts here; each level up is PLOP_STEP times lower.
const PLOP_BASE_HZ := 760.0
const PLOP_STEP := 0.84
const PLOP_PREFIX := "plop_"
## The clack of a level-1 creature; each level up is PLOP_STEP times lower.
const CLACK_BASE_HZ := 1500.0
const CLACK_PREFIX := "clack_"
## The coin of the first spark; each next one is COIN_STEP times higher.
const COIN_LOW_HZ := 987.77
const COIN_HIGH_HZ := 1318.51
const COIN_STEP := 1.06
const COIN_PREFIX := "coin_"
const SOUNDS := {
	CURSOR: {"wave": "square", "from": 880.0, "to": 880.0, "time": 0.04, "volume": 0.25,
		"decay": 1.0},
	ACCEPT: {"wave": "square", "notes": [660.0, 990.0], "time": 0.06, "volume": 0.3,
		"decay": 1.0},
	CANCEL: {"wave": "square", "from": 440.0, "to": 220.0, "time": 0.09, "volume": 0.3,
		"decay": 1.0},
	# A soft tick: the creature lets go.
	DROP: {"wave": "triangle", "from": 520.0, "to": 380.0, "time": 0.05, "volume": 0.25,
		"decay": 1.0},
	# Two dragons vanish: a bright arpeggio.
	PRIZE: {"wave": "triangle", "notes": [783.99, 987.77, 1174.66, 1567.98, 1975.53],
		"time": 0.06, "volume": 0.5, "decay": 0.5},
	# The jar overflows: a long fall, low.
	LOSE: {"wave": "square", "from": 330.0, "to": 70.0, "time": 0.9, "volume": 0.35,
		"decay": 0.8},
	# Cambiar: two quick notes up.
	SWAP: {"wave": "triangle", "notes": [523.25, 659.25], "time": 0.05, "volume": 0.3,
		"decay": 1.0},
	# Romper: a dry burst of noise, falling.
	BREAK: {"wave": "noise", "from": 3000.0, "to": 600.0, "time": 0.18, "volume": 0.35,
		"decay": 1.5},
	# A help earns a charge: a bright ding, brighter and longer than a coin.
	EARN: {"wave": "triangle", "notes": [1318.51, 2637.02], "time": 0.08, "volume": 0.4,
		"decay": 0.6},
	# The Seta's spores: a soft puff.
	SPORES: {"wave": "noise", "from": 1800.0, "to": 300.0, "time": 0.22, "volume": 0.25,
		"decay": 2.0},
	# The Murciélago's flap: two low beats of air.
	FLAP: {"wave": "noise", "notes": [700.0, 500.0], "time": 0.1, "volume": 0.3, "decay": 1.2},
	# The Lobo's howl: up and held.
	HOWL: {"wave": "triangle", "from": 280.0, "to": 520.0, "time": 0.5, "volume": 0.35,
		"decay": 0.6},
	# The Imán: a hum that climbs.
	MAGNET: {"wave": "triangle", "from": 180.0, "to": 720.0, "time": 0.45, "volume": 0.4,
		"decay": 0.7},
	# Two dragons take off: noise rising.
	WHOOSH: {"wave": "noise", "from": 500.0, "to": 5000.0, "time": 0.55, "volume": 0.3,
		"decay": 0.7},
}

static var _cache := {}


## The plop of a merge that makes a creature of level.
static func plop_id(level: int) -> String:
	return "%s%d" % [PLOP_PREFIX, level]


## The clack of a creature of level knocking.
static func clack_id(level: int) -> String:
	return "%s%d" % [CLACK_PREFIX, level]


## The coin of the spark number index (from 0) reaching the score.
static func coin_id(index: int) -> String:
	return "%s%d" % [COIN_PREFIX, index]


## Drops the cached streams, so none is left at exit (AudioDirector._exit_tree()).
static func clear_cache() -> void:
	_cache.clear()


static func build(id: String) -> AudioStreamWAV:
	if _cache.has(id):
		return _cache[id]
	var sound := _sound(id)
	var samples := PackedFloat32Array()
	if sound.has("notes"):
		for pitch: float in sound.notes:
			samples.append_array(_render(sound, pitch, pitch))
	else:
		samples = _render(sound, sound.from, sound.to)
	var stream := to_stream(samples)
	_cache[id] = stream
	return stream


## 16-bit mono stream at rate from samples in -1..1 (clipped).
static func to_stream(samples: PackedFloat32Array, rate := RATE) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = data
	return stream


## The parameters of id: a plop, a clack and a coin are made for their number, the rest are in
## SOUNDS.
static func _sound(id: String) -> Dictionary:
	if id.begins_with(PLOP_PREFIX):
		var level := id.trim_prefix(PLOP_PREFIX).to_int()
		var base := PLOP_BASE_HZ * pow(PLOP_STEP, level - 2)
		return {"wave": "triangle", "from": base * 0.7, "to": base * 1.5,
			"time": 0.08 + 0.012 * level, "volume": 0.5, "decay": 1.6}
	if id.begins_with(CLACK_PREFIX):
		var size := id.trim_prefix(CLACK_PREFIX).to_int()
		var pitch := CLACK_BASE_HZ * pow(PLOP_STEP, size - 1)
		return {"wave": "triangle", "from": pitch, "to": pitch * 0.6, "time": 0.035,
			"volume": 0.45, "decay": 3.0}
	if id.begins_with(COIN_PREFIX):
		var step := pow(COIN_STEP, id.trim_prefix(COIN_PREFIX).to_int())
		return {"wave": "square", "notes": [COIN_LOW_HZ * step, COIN_HIGH_HZ * step],
			"time": 0.045, "volume": 0.2, "decay": 1.0}
	return SOUNDS[id]


## One slide from pitch_from to pitch_to, sound.time long, fading out.
static func _render(sound: Dictionary, pitch_from: float, pitch_to: float) -> PackedFloat32Array:
	var count := int(float(sound.time) * RATE)
	var volume: float = sound.volume
	var decay: float = sound.decay
	var wave: String = sound.wave
	var rng := RandomNumberGenerator.new()
	rng.seed = NOISE_SEED
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var held := 0.0
	for i in count:
		var t := float(i) / count
		var pitch := lerpf(pitch_from, pitch_to, t)
		phase += pitch / RATE
		var wrapped := phase >= 1.0
		if wrapped:
			phase -= floorf(phase)
		var value: float
		match wave:
			"noise":
				if wrapped:
					held = rng.randf_range(-1.0, 1.0)
				value = held
			"triangle":
				value = 4.0 * absf(phase - 0.5) - 1.0
			_:
				value = 1.0 if phase < 0.5 else -1.0
		var env := pow(1.0 - t, decay)
		if i < FADE_IN:
			env *= float(i) / FADE_IN
		samples[i] = value * volume * env
	return samples
