class_name PowerUps extends RefCounted
## The three helps of a round. Romper takes one creature the player taps out of the jar; Cambiar
## swaps the waiting creature with «Siguiente»; the Imán pulls the pairs together (Magnet). Pure:
## works on a GameState (breaks, swaps, magnets, magnet_left). A round starts with START of each
## (start()); Cambiar earns one every SWAP_EVERY points, the Imán one every MAGNET_EVERY and Romper
## one each time the round's biggest reaches a new level from BREAK_FROM_LEVEL on (earn(), after
## each merge); none holds more than MAX. hit() tells which creature is under the finger.
## swap_progress(), break_progress() and magnet_progress() fill the buttons' bars.

const START := 1
const MAX := 3
const SWAP_EVERY := 1000
const MAGNET_EVERY := 4000
const BREAK_FROM_LEVEL := 6
## A help with no bar: it is full (MAX) or no level is left to earn one.
const NO_BAR := -1.0


static func start(state: GameState) -> void:
	state.breaks = START
	state.swaps = START
	state.magnets = START


## After a merge that raised the score from old_score and the biggest from old_max: the helps
## earned are added (capped at MAX). Returns what was really earned: {"breaks", "swaps",
## "magnets"}.
static func earn(state: GameState, old_score: int, old_max: int) -> Dictionary:
	var swaps := _crossed(old_score, state.score, SWAP_EVERY)
	var magnets := _crossed(old_score, state.score, MAGNET_EVERY)
	var breaks := maxi(0, state.max_level - maxi(old_max, BREAK_FROM_LEVEL - 1))
	var had_breaks := state.breaks
	var had_swaps := state.swaps
	var had_magnets := state.magnets
	state.breaks = mini(MAX, state.breaks + breaks)
	state.swaps = mini(MAX, state.swaps + swaps)
	state.magnets = mini(MAX, state.magnets + magnets)
	return {"breaks": state.breaks - had_breaks, "swaps": state.swaps - had_swaps,
		"magnets": state.magnets - had_magnets}


## How many multiples of every the score crossed from old_score to score.
static func _crossed(old_score: int, score: int, every: int) -> int:
	return maxi(0, floori(score / float(every)) - floori(old_score / float(every)))


## How far Cambiar is from its next charge, 0..1: the points since the last SWAP_EVERY. NO_BAR
## with MAX charges.
static func swap_progress(state: GameState) -> float:
	if state.swaps >= MAX:
		return NO_BAR
	return float(state.score % SWAP_EVERY) / SWAP_EVERY


## The Imán's: the points since the last MAGNET_EVERY. NO_BAR with MAX charges.
static func magnet_progress(state: GameState) -> float:
	if state.magnets >= MAX:
		return NO_BAR
	return float(state.score % MAGNET_EVERY) / MAGNET_EVERY


## Romper's, by levels: before BREAK_FROM_LEVEL the round's biggest over it; from there each
## level gives its charge whole, so the bar is empty until it comes. NO_BAR with MAX charges or
## once the biggest is the last of the chain (no level is left to earn one).
static func break_progress(state: GameState) -> float:
	if state.breaks >= MAX or state.max_level >= Chain.MAX_LEVEL:
		return NO_BAR
	if state.max_level < BREAK_FROM_LEVEL:
		return float(state.max_level) / BREAK_FROM_LEVEL
	return 0.0


## Cambiar needs a charge, «Siguiente» different from the waiting creature and a round on. It works
## during the wait after a drop too: the waiting creature is then the swapped one when it appears.
static func can_swap(state: GameState) -> bool:
	return state.swaps > 0 and not state.over and state.current != state.next


## The waiting creature and «Siguiente» change places and a charge goes; false (nothing changed)
## if Cambiar can't be used.
static func swap(state: GameState) -> bool:
	if not can_swap(state):
		return false
	var waiting := state.current
	state.current = state.next
	state.next = waiting
	state.swaps -= 1
	return true


## Romper needs a charge, a creature in the jar (creatures: how many) and a round on.
static func can_break(state: GameState, creatures: int) -> bool:
	return state.breaks > 0 and not state.over and creatures > 0


## A charge of Romper goes; false (nothing changed) without one or with the round over.
static func use_break(state: GameState) -> bool:
	if state.breaks <= 0 or state.over:
		return false
	state.breaks -= 1
	return true


## The Imán needs a charge, a pair of the same level in the jar (pairs: how many, Magnet.pairs()),
## no other Imán working and a round on.
static func can_magnet(state: GameState, pairs: int) -> bool:
	return state.magnets > 0 and not state.over and pairs > 0 and state.magnet_left <= 0.0


## A charge of the Imán goes and it starts working; false (nothing changed) if it can't be used.
static func use_magnet(state: GameState, pairs: int) -> bool:
	if not can_magnet(state, pairs):
		return false
	state.magnets -= 1
	state.magnet_left = Magnet.TIME
	return true


## The index of the creature under point, among circles of centres and radii: of the ones point
## is inside, the one whose centre is nearest; -1 for none.
static func hit(point: Vector2, centres: Array[Vector2], radii: Array[float]) -> int:
	var best := -1
	var best_distance := INF
	for i in centres.size():
		var distance := point.distance_to(centres[i])
		if distance <= radii[i] and distance < best_distance:
			best = i
			best_distance = distance
	return best
