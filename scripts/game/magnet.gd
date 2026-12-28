class_name Magnet extends RefCounted
## The Imán's pull: for TIME seconds each creature speeds up towards the nearest one of its own
## level, ACCEL m/s² whatever it weighs. Pure: works on centres and levels; the Jar turns it into
## forces, so what lies between two of them is in the way. Its charges are PowerUps'; the seconds
## it has left are GameState.magnet_left, counted by step().

const TIME := 2.0
const ACCEL := 15.0


## How many pairs of the same level there are.
static func pairs(levels: Array[int]) -> int:
	var counts := {}
	for level in levels:
		counts[level] = counts.get(level, 0) + 1
	var total := 0
	for level: int in counts:
		total += floori(counts[level] / 2.0)
	return total


## The acceleration of each creature; ZERO for one with no other of its level.
static func accelerations(centres: Array[Vector2], levels: Array[int]) -> Array[Vector2]:
	var list: Array[Vector2] = []
	for i in centres.size():
		var nearest := -1
		var shortest := INF
		for j in centres.size():
			if i == j or levels[i] != levels[j]:
				continue
			var distance := centres[i].distance_squared_to(centres[j])
			if distance < shortest:
				nearest = j
				shortest = distance
		if nearest < 0:
			list.append(Vector2.ZERO)
		else:
			list.append((centres[nearest] - centres[i]).normalized() * ACCEL)
	return list


## The seconds left after delta.
static func step(left: float, delta: float) -> float:
	return maxf(0.0, left - delta)
