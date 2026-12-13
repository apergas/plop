class_name Impact extends RefCounted
## A creature knocking the floor, a wall or another creature, as the toy it looks like: how much
## its figure squashes and how loud its clack is, from the knock (its speed before it, minus the
## other creature's). Only the looks and the sound: the collider stays a sphere of its radius.
## ClackGate keeps a settling pile from being noise. Pure: no nodes. THRESHOLD, FULL, MAX_SQUASH
## and the gate's limits are set by eye and ear; the tests pin their shapes, not their numbers.

## Below this speed (m/s, on the faster axis) a knock does nothing.
const THRESHOLD := 1.5
## At this speed or more a knock squashes the most and clacks the loudest.
const FULL := 7.0
## The most a figure squashes: this much shorter on the knocked axis, as much wider across it.
const MAX_SQUASH := 0.25
## How long a squashed figure takes to spring back.
const SQUASH_TIME := 0.18
## How long the figure stays squashed before it springs back (part of SQUASH_TIME).
const SQUASH_HOLD := 0.05
## The clack of the softest knock and of the hardest.
const QUIET_DB := -16.0
const LOUD_DB := 0.0


## How hard a knock is: 0 under THRESHOLD, 1 from FULL, in between linearly.
static func strength(knock: Vector2) -> float:
	var speed := maxf(absf(knock.x), absf(knock.y))
	return clampf((speed - THRESHOLD) / (FULL - THRESHOLD), 0.0, 1.0)


## The figure's scale right after the knock: shorter along the faster axis, wider across it (and
## in depth too when it fell); Vector3.ONE for a knock under THRESHOLD.
static func squash(knock: Vector2) -> Vector3:
	var amount := MAX_SQUASH * strength(knock)
	if amount <= 0.0:
		return Vector3.ONE
	if absf(knock.y) >= absf(knock.x):
		return Vector3(1.0 + amount, 1.0 - amount, 1.0 + amount)
	return Vector3(1.0 - amount, 1.0 + amount, 1.0)


## The clack's volume in decibels for a knock of strength (0..1).
static func volume_db(knock_strength: float) -> float:
	return lerpf(QUIET_DB, LOUD_DB, clampf(knock_strength, 0.0, 1.0))


## The limiter: at most PER_SECOND clacks in any second, and one creature (id) at most once every
## GAP seconds. now is the Jar's clock.
class ClackGate extends RefCounted:
	const PER_SECOND := 8
	const GAP := 0.15

	var _times: Array[float] = []
	var _last := {}

	## Whether creature id may clack at now; if it may, it counts.
	func allow(now: float, id: int) -> bool:
		while not _times.is_empty() and now - _times[0] >= 1.0:
			_times.pop_front()
		if _times.size() >= PER_SECOND:
			return false
		if _last.has(id) and now - float(_last[id]) < GAP:
			return false
		_times.append(now)
		_last[id] = now
		return true
