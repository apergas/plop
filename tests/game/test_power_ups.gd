extends GutTest
## PowerUps: the helps a round starts with, how they are earned (never past MAX), what each
## needs and spends, and which creature is under the finger.


## A round on, with a creature waiting and the helps of a start.
func _round() -> GameState:
	var state := GameState.new(3)
	Spawner.start(state)
	PowerUps.start(state)
	state.can_drop = true
	return state


func test_a_round_starts_with_one_of_each() -> void:
	var state := _round()
	assert_eq(state.breaks, PowerUps.START)
	assert_eq(state.swaps, PowerUps.START)
	assert_eq(state.magnets, PowerUps.START)
	assert_eq(state.magnet_left, 0.0)


func test_cambiar_is_earned_each_time_the_score_crosses_a_step() -> void:
	var state := _round()
	state.score = PowerUps.SWAP_EVERY - 1
	assert_eq(PowerUps.earn(state, 0, 0).swaps, 0)
	state.score = PowerUps.SWAP_EVERY
	assert_eq(PowerUps.earn(state, PowerUps.SWAP_EVERY - 1, 0).swaps, 1)
	state.swaps = 0
	state.score = PowerUps.SWAP_EVERY * 2 + floori(PowerUps.SWAP_EVERY / 2.0)
	assert_eq(PowerUps.earn(state, floori(PowerUps.SWAP_EVERY / 2.0), 0).swaps, 2)
	assert_eq(state.swaps, 2)


func test_romper_is_earned_by_each_new_biggest_from_its_level() -> void:
	var state := _round()
	var from := PowerUps.BREAK_FROM_LEVEL
	state.max_level = from - 1
	assert_eq(PowerUps.earn(state, 0, from - 2).breaks, 0)
	state.max_level = from
	assert_eq(PowerUps.earn(state, 0, from - 1).breaks, 1)
	state.breaks = 0
	state.max_level = Chain.MAX_LEVEL
	assert_eq(PowerUps.earn(state, 0, from).breaks, Chain.MAX_LEVEL - from)
	assert_eq(PowerUps.earn(state, 0, Chain.MAX_LEVEL).breaks, 0, "the same biggest again")


func test_no_help_ever_goes_past_max() -> void:
	var state := _round()
	state.score = maxi(PowerUps.SWAP_EVERY, PowerUps.MAGNET_EVERY) * 10
	state.max_level = Chain.MAX_LEVEL
	var earned := PowerUps.earn(state, 0, 0)
	assert_eq(state.swaps, PowerUps.MAX)
	assert_eq(state.breaks, PowerUps.MAX)
	assert_eq(earned.swaps, PowerUps.MAX - PowerUps.START)
	assert_eq(earned.breaks, PowerUps.MAX - PowerUps.START)
	assert_eq(state.magnets, PowerUps.MAX)
	assert_eq(earned.magnets, PowerUps.MAX - PowerUps.START)


func test_cambiar_swaps_the_waiting_creature_with_the_next_and_spends_one() -> void:
	var state := _round()
	state.current = 1
	state.next = 3
	assert_true(PowerUps.can_swap(state))
	assert_true(PowerUps.swap(state))
	assert_eq(state.current, 3)
	assert_eq(state.next, 1)
	assert_eq(state.swaps, PowerUps.START - 1)


func test_cambiar_needs_a_charge_two_different_creatures_and_a_round_on() -> void:
	var cases := {"no charge": "swaps", "the same two": "next", "the round is over": "over"}
	for why: String in cases:
		var state := _round()
		state.current = 2
		state.next = 4
		match cases[why]:
			"swaps":
				state.swaps = 0
			"next":
				state.next = 2
			"over":
				state.over = true
		var before := [state.current, state.next, state.swaps]
		assert_false(PowerUps.can_swap(state), why)
		assert_false(PowerUps.swap(state), why)
		assert_eq([state.current, state.next, state.swaps], before, why)


func test_cambiar_works_during_the_wait_after_a_drop() -> void:
	var state := _round()
	state.current = 1
	state.next = 3
	state.can_drop = false
	assert_true(PowerUps.can_swap(state))
	assert_true(PowerUps.swap(state))
	assert_eq([state.current, state.next], [3, 1])


func test_romper_spends_one_and_needs_a_charge_creatures_and_a_round_on() -> void:
	var state := _round()
	assert_true(PowerUps.can_break(state, 3))
	assert_false(PowerUps.can_break(state, 0), "an empty jar")
	assert_true(PowerUps.use_break(state))
	assert_eq(state.breaks, PowerUps.START - 1)
	state.breaks = 0
	assert_false(PowerUps.can_break(state, 3))
	assert_false(PowerUps.use_break(state))
	assert_eq(state.breaks, 0)
	state.breaks = 1
	state.over = true
	assert_false(PowerUps.can_break(state, 3))
	assert_false(PowerUps.use_break(state))
	assert_eq(state.breaks, 1)


func test_hit_finds_the_creature_under_the_finger() -> void:
	var centres: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(5.0, 5.0)]
	var radii: Array[float] = [0.8, 0.8, 0.3]
	assert_eq(PowerUps.hit(Vector2(-0.5, 0.0), centres, radii), 0)
	assert_eq(PowerUps.hit(Vector2(0.7, 0.0), centres, radii), 1, "inside both: the nearer")
	assert_eq(PowerUps.hit(Vector2(5.0, 5.2), centres, radii), 2)
	assert_eq(PowerUps.hit(Vector2(3.0, 3.0), centres, radii), -1)
	var none_c: Array[Vector2] = []
	var none_r: Array[float] = []
	assert_eq(PowerUps.hit(Vector2.ZERO, none_c, none_r), -1)


func test_one_big_step_earns_every_cambiar_it_crosses() -> void:
	var state := _round()
	state.swaps = 0
	state.score = PowerUps.SWAP_EVERY * 2
	assert_eq(PowerUps.earn(state, PowerUps.SWAP_EVERY - 1, 0).swaps, 2)
	assert_eq(state.swaps, 2)


func test_the_gain_returned_is_the_real_one_after_the_cap() -> void:
	var state := _round()
	state.score = PowerUps.SWAP_EVERY * 2
	state.swaps = PowerUps.MAX
	assert_eq(PowerUps.earn(state, 0, 0).swaps, 0, "already at the cap")
	assert_eq(state.swaps, PowerUps.MAX)
	state.swaps = PowerUps.MAX - 1
	assert_eq(PowerUps.earn(state, 0, 0).swaps, 1, "two earned, room for one")
	assert_eq(state.swaps, PowerUps.MAX)


func test_romper_counts_only_levels_from_its_own_threshold() -> void:
	var state := _round()
	state.breaks = 0
	state.max_level = PowerUps.BREAK_FROM_LEVEL + 1
	assert_eq(PowerUps.earn(state, 0, PowerUps.BREAK_FROM_LEVEL - 3).breaks, 2)


func test_cambiar_fills_with_the_points_towards_its_next_charge() -> void:
	var state := _round()
	state.score = 0
	assert_eq(PowerUps.swap_progress(state), 0.0)
	state.score = floori(PowerUps.SWAP_EVERY / 2.0)
	assert_almost_eq(PowerUps.swap_progress(state), 0.5, 0.001)
	state.score = PowerUps.SWAP_EVERY - 1
	assert_gt(PowerUps.swap_progress(state), 0.99)
	assert_lt(PowerUps.swap_progress(state), 1.0)
	state.score = PowerUps.SWAP_EVERY
	assert_eq(PowerUps.swap_progress(state), 0.0)
	state.score = PowerUps.SWAP_EVERY + floori(PowerUps.SWAP_EVERY / 5.0)
	assert_almost_eq(PowerUps.swap_progress(state), 0.2, 0.001)


func test_romper_fills_by_levels_then_waits_for_each_whole_level() -> void:
	var state := _round()
	var last := -1.0
	for level in range(0, PowerUps.BREAK_FROM_LEVEL):
		state.max_level = level
		assert_gt(PowerUps.break_progress(state), last)
		assert_lt(PowerUps.break_progress(state), 1.0)
		last = PowerUps.break_progress(state)
	for level in range(PowerUps.BREAK_FROM_LEVEL, Chain.MAX_LEVEL):
		state.max_level = level
		assert_eq(PowerUps.break_progress(state), 0.0)
	state.max_level = Chain.MAX_LEVEL
	assert_eq(PowerUps.break_progress(state), PowerUps.NO_BAR)


func test_a_full_help_has_no_bar() -> void:
	var state := _round()
	state.breaks = PowerUps.MAX
	state.swaps = PowerUps.MAX
	assert_eq(PowerUps.break_progress(state), PowerUps.NO_BAR)
	assert_eq(PowerUps.swap_progress(state), PowerUps.NO_BAR)
	state.breaks = PowerUps.MAX - 1
	state.swaps = PowerUps.MAX - 1
	assert_ne(PowerUps.break_progress(state), PowerUps.NO_BAR)
	assert_ne(PowerUps.swap_progress(state), PowerUps.NO_BAR)


func test_the_iman_is_earned_each_time_the_score_crosses_its_step() -> void:
	var state := _round()
	state.score = PowerUps.MAGNET_EVERY - 1
	assert_eq(PowerUps.earn(state, 0, 0).magnets, 0)
	state.score = PowerUps.MAGNET_EVERY
	assert_eq(PowerUps.earn(state, PowerUps.MAGNET_EVERY - 1, 0).magnets, 1)
	assert_eq(state.magnets, PowerUps.START + 1)


func test_the_iman_spends_one_and_starts_working() -> void:
	var state := _round()
	assert_true(PowerUps.use_magnet(state, 1))
	assert_eq(state.magnets, PowerUps.START - 1)
	assert_eq(state.magnet_left, Magnet.TIME)


func test_the_iman_needs_a_charge_a_pair_none_working_and_a_round_on() -> void:
	for why: String in ["no charge", "no pair", "one working", "the round is over"]:
		var state := _round()
		var pairs := 2
		match why:
			"no charge":
				state.magnets = 0
			"no pair":
				pairs = 0
			"one working":
				state.magnet_left = 0.5
			"the round is over":
				state.over = true
		var before := [state.magnets, state.magnet_left]
		assert_false(PowerUps.can_magnet(state, pairs), why)
		assert_false(PowerUps.use_magnet(state, pairs), why)
		assert_eq([state.magnets, state.magnet_left], before, why)


func test_the_iman_fills_with_the_points_towards_its_next_charge() -> void:
	var state := _round()
	state.score = PowerUps.MAGNET_EVERY + floori(PowerUps.MAGNET_EVERY / 2.0)
	assert_almost_eq(PowerUps.magnet_progress(state), 0.5, 0.001)
	state.magnets = PowerUps.MAX
	assert_eq(PowerUps.magnet_progress(state), PowerUps.NO_BAR)
