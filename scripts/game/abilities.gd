class_name Abilities extends RefCounted
## What three creatures do, once, when a merge makes them. The Seta's spores break the creatures of
## level 1 to SPORES_UP_TO around it; the Murciélago's flap pushes the ones around it up; the
## Lobo's howl pushes them towards it. Pure: works on centres and levels; the Jar plays it. The
## reach is measured from centre to centre. A push is a change of speed (m/s), whatever the
## creature weighs: PUSH with the two centres together, less with the distance, 0 at the reach.
## Only a merge calls it: a dropped creature or one of a kept round does nothing.

enum Kind {NONE, SPORES, FLAP, HOWL}

## Which level has which ability.
const OF := {4: Kind.SPORES, 5: Kind.FLAP, 6: Kind.HOWL}
## Metres from the creature's centre.
const REACH := {Kind.NONE: 0.0, Kind.SPORES: 1.2, Kind.FLAP: 2.0, Kind.HOWL: 2.5}
const PUSH := 3.0
const SPORES_UP_TO := 2


## The ability (Kind) of a creature of level.
static func kind_of(level: int) -> int:
	return OF.get(level, Kind.NONE)


static func reach(level: int) -> float:
	return REACH[kind_of(level)]


## The indexes of the creatures (centres and levels) that the spores of one of level at at break;
## none if it has no spores.
static func broken(level: int, at: Vector2, centres: Array[Vector2],
		levels: Array[int]) -> Array[int]:
	var found: Array[int] = []
	if kind_of(level) != Kind.SPORES:
		return found
	for i in centres.size():
		if levels[i] <= SPORES_UP_TO and at.distance_to(centres[i]) <= reach(level):
			found.append(i)
	return found


## The push of each creature (its centre) when one of level is born at at; ZERO for the ones it
## does not touch.
static func pushes(level: int, at: Vector2, centres: Array[Vector2]) -> Array[Vector2]:
	var kind := kind_of(level)
	var list: Array[Vector2] = []
	for centre in centres:
		var distance := at.distance_to(centre)
		if not kind in [Kind.FLAP, Kind.HOWL] or distance >= reach(level):
			list.append(Vector2.ZERO)
			continue
		var way := Vector2(0.0, 1.0) if kind == Kind.FLAP else (at - centre).normalized()
		list.append(way * PUSH * (1.0 - distance / reach(level)))
	return list
