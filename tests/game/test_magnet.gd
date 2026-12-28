extends GutTest
## Magnet: which creatures have a pair, where each is pulled and the seconds it lasts.


func test_a_pair_is_two_of_the_same_level() -> void:
	var none: Array[int] = []
	var different: Array[int] = [1, 2, 3]
	var some: Array[int] = [1, 1, 1, 2, 2, 8, 8]
	assert_eq(Magnet.pairs(none), 0)
	assert_eq(Magnet.pairs(different), 0)
	assert_eq(Magnet.pairs(some), 3, "the third of level 1 is left over")


func test_each_is_pulled_to_the_nearest_of_its_level() -> void:
	var centres: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(3.0, 0.0), Vector2(-1.0, 0.0),
		Vector2(0.0, 0.5)]
	var levels: Array[int] = [2, 2, 2, 5]
	var pulls := Magnet.accelerations(centres, levels)
	assert_almost_eq(pulls[0], Vector2(-Magnet.ACCEL, 0.0), Vector2.ONE * 0.001)
	assert_almost_eq(pulls[1], Vector2(-Magnet.ACCEL, 0.0), Vector2.ONE * 0.001)
	assert_almost_eq(pulls[2], Vector2(Magnet.ACCEL, 0.0), Vector2.ONE * 0.001)
	assert_eq(pulls[3], Vector2.ZERO, "alone in its level")


func test_two_centres_in_the_same_place_give_a_finite_pull() -> void:
	var centres: Array[Vector2] = [Vector2.ONE, Vector2.ONE]
	var levels: Array[int] = [1, 1]
	for pull in Magnet.accelerations(centres, levels):
		assert_true(pull.is_finite())


func test_the_count_goes_down_to_zero_and_stays() -> void:
	assert_almost_eq(Magnet.step(Magnet.TIME, 0.5), Magnet.TIME - 0.5, 0.001)
	assert_eq(Magnet.step(0.1, 0.5), 0.0)
	assert_eq(Magnet.step(0.0, 0.5), 0.0)
