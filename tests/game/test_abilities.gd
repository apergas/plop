extends GutTest
## Abilities: which creatures have one, what the spores break and how the flap and the howl push.

const SETA := 4
const BAT := 5
const WOLF := 6


func test_only_the_seta_the_bat_and_the_wolf_have_an_ability() -> void:
	for level in range(1, Chain.MAX_LEVEL + 1):
		var has := level in [SETA, BAT, WOLF]
		assert_eq(Abilities.kind_of(level) != Abilities.Kind.NONE, has, "level %d" % level)
		assert_eq(Abilities.reach(level) > 0.0, has, "reach of level %d" % level)


func test_the_spores_break_only_the_small_ones_within_reach() -> void:
	var reach := Abilities.reach(SETA)
	var centres: Array[Vector2] = [Vector2(reach - 0.01, 0.0), Vector2(0.0, -reach * 0.5),
		Vector2(reach * 0.5, 0.0), Vector2(reach + 0.01, 0.0)]
	var levels: Array[int] = [1, Abilities.SPORES_UP_TO, Abilities.SPORES_UP_TO + 1, 1]
	var expected: Array[int] = [0, 1]
	assert_eq(Abilities.broken(SETA, Vector2.ZERO, centres, levels), expected)


func test_only_the_seta_breaks_and_it_does_not_push() -> void:
	var centres: Array[Vector2] = [Vector2(0.5, 0.0)]
	var levels: Array[int] = [1]
	for level in [1, BAT, WOLF, Chain.MAX_LEVEL]:
		assert_eq(Abilities.broken(level, Vector2.ZERO, centres, levels).size(), 0)
	for level in [1, SETA, Chain.MAX_LEVEL]:
		assert_eq(Abilities.pushes(level, Vector2.ZERO, centres)[0], Vector2.ZERO)


func test_the_flap_pushes_up_and_the_howl_towards_the_wolf() -> void:
	var centres: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(-0.5, -0.5)]
	for push in Abilities.pushes(BAT, Vector2.ZERO, centres):
		assert_eq(push.x, 0.0)
		assert_gt(push.y, 0.0)
	var howl := Abilities.pushes(WOLF, Vector2.ZERO, centres)
	for i in centres.size():
		assert_almost_eq(howl[i].normalized().dot(-centres[i].normalized()), 1.0, 0.001)


func test_a_push_fades_with_the_distance_to_nothing_at_the_reach() -> void:
	for level in [BAT, WOLF]:
		var reach := Abilities.reach(level)
		var centres: Array[Vector2] = [Vector2(reach * 0.25, 0.0), Vector2(reach * 0.5, 0.0),
			Vector2(reach, 0.0), Vector2(reach * 2.0, 0.0)]
		var pushes := Abilities.pushes(level, Vector2.ZERO, centres)
		assert_almost_eq(pushes[0].length(), Abilities.PUSH * 0.75, 0.001)
		assert_almost_eq(pushes[1].length(), Abilities.PUSH * 0.5, 0.001)
		assert_eq(pushes[2], Vector2.ZERO)
		assert_eq(pushes[3], Vector2.ZERO)


func test_two_centres_in_the_same_place_give_a_finite_push() -> void:
	var centres: Array[Vector2] = [Vector2.ZERO]
	for level in [BAT, WOLF]:
		assert_true(Abilities.pushes(level, Vector2.ZERO, centres)[0].is_finite())
