extends GutTest
## Impact: a soft knock does nothing, a harder one squashes the figure more (never past the cap)
## on the axis it was moving along and clacks louder; the gate keeps a settling pile quiet.


func test_a_knock_under_the_threshold_does_nothing() -> void:
	var soft := Vector2(0.0, -Impact.THRESHOLD * 0.9)
	assert_eq(Impact.strength(soft), 0.0)
	assert_eq(Impact.squash(soft), Vector3.ONE)


func test_the_squash_grows_with_the_knock_and_stops_at_its_cap() -> void:
	var last := 1.0
	for i in range(1, 11):
		var speed := Impact.THRESHOLD + (Impact.FULL - Impact.THRESHOLD) * i / 10.0
		var height := Impact.squash(Vector2(0.0, -speed)).y
		assert_lt(height, last)
		last = height
	var hardest := Impact.squash(Vector2(0.0, -Impact.FULL * 3.0))
	assert_almost_eq(hardest.y, 1.0 - Impact.MAX_SQUASH, 0.0001)


func test_the_squashed_axis_is_the_faster_one() -> void:
	var fall := Impact.squash(Vector2(1.0, -Impact.FULL))
	assert_lt(fall.y, 1.0)
	assert_eq(fall.x, 1.0, "never wider: it would cover its neighbours")
	var side := Impact.squash(Vector2(Impact.FULL, -1.0))
	assert_lt(side.x, 1.0)
	assert_eq(side.y, 1.0, "never taller: it would cover its neighbours")


func test_the_clack_is_louder_for_a_harder_knock() -> void:
	var soft := Impact.strength(Vector2(0.0, -(Impact.THRESHOLD + 0.5)))
	var hard := Impact.strength(Vector2(0.0, -Impact.FULL))
	assert_lt(Impact.volume_db(soft), Impact.volume_db(hard))
	assert_gte(Impact.volume_db(soft), Impact.QUIET_DB)
	assert_lte(Impact.volume_db(hard), Impact.LOUD_DB)


func test_the_gate_lets_no_more_than_its_rate_through_in_a_second() -> void:
	var gate := Impact.ClackGate.new()
	var allowed := 0
	for i in 40:
		if gate.allow(i * 0.02, i):
			allowed += 1
	assert_eq(allowed, Impact.ClackGate.PER_SECOND)


func test_the_gate_keeps_one_creature_from_clacking_twice_too_soon() -> void:
	var gate := Impact.ClackGate.new()
	assert_true(gate.allow(0.0, 7))
	assert_false(gate.allow(Impact.ClackGate.GAP * 0.5, 7))
	assert_true(gate.allow(Impact.ClackGate.GAP * 0.5, 8))
	assert_true(gate.allow(Impact.ClackGate.GAP * 1.01, 7))


func test_the_gate_lets_clacks_through_again_with_time() -> void:
	var gate := Impact.ClackGate.new()
	for i in Impact.ClackGate.PER_SECOND:
		assert_true(gate.allow(i * 0.01, i))
	assert_false(gate.allow(0.5, 100))
	assert_true(gate.allow(1.2, 101))


func test_the_squash_holds_for_part_of_its_time() -> void:
	assert_gt(Impact.SQUASH_HOLD, 0.0)
	assert_lt(Impact.SQUASH_HOLD, Impact.SQUASH_TIME)
