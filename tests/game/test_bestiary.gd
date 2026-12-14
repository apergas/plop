extends GutTest
## Bestiary: a creature is discovered once, and the profile remembers it.


func test_a_creature_is_discovered_the_first_time_only() -> void:
	var profile := Profile.new()
	assert_false(Bestiary.is_discovered(profile, "gota"))
	assert_true(Bestiary.discover(profile, "gota"))
	assert_false(Bestiary.discover(profile, "gota"))
	assert_true(Bestiary.is_discovered(profile, "gota"))
	assert_eq(profile.discovered.size(), 1)


func test_the_ones_not_found_stay_unknown_in_the_order_found() -> void:
	var profile := Profile.new()
	Bestiary.discover(profile, "seta")
	Bestiary.discover(profile, "gota")
	assert_false(Bestiary.is_discovered(profile, "lobo"))
	assert_eq(Array(profile.discovered), ["seta", "gota"])


func test_the_count_starts_at_zero_and_grows_with_each_creature_found() -> void:
	var profile := Profile.new()
	assert_eq(Bestiary.count(profile), 0)
	Bestiary.discover(profile, "gota")
	assert_eq(Bestiary.count(profile), 1)
	Bestiary.discover(profile, "lobo")
	assert_eq(Bestiary.count(profile), 2)


func test_the_count_takes_each_creature_once_and_only_the_chain() -> void:
	var profile := Profile.new()
	Bestiary.discover(profile, "gota")
	profile.discovered.append("gota")
	profile.discovered.append("quimera")
	assert_eq(Bestiary.count(profile), 1)


func test_the_whole_chain_counts_all_of_it() -> void:
	var profile := Profile.new()
	for level in range(1, Chain.MAX_LEVEL + 1):
		Bestiary.discover(profile, Chain.data(level).id)
	assert_eq(Bestiary.count(profile), Chain.MAX_LEVEL)
