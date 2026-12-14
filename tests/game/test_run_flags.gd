extends GutTest
## RunFlags.from_query(): which words of a web page's query become flags (only qa, touch and a
## whole-number seed; never the autoplay), and has_flag() on a given list.


func test_qa_alone_gives_the_qa_flag() -> void:
	assert_eq(RunFlags.from_query("?qa"), PackedStringArray([RunFlags.QA]))


func test_qa_and_seed_give_both_flags() -> void:
	assert_eq(RunFlags.from_query("?qa&seed=5"),
		PackedStringArray([RunFlags.QA, RunFlags.SEED + "5"]))


func test_touch_comes_from_the_query() -> void:
	assert_eq(RunFlags.from_query("?touch"), PackedStringArray([RunFlags.TOUCH]))


func test_a_value_after_qa_is_ignored() -> void:
	assert_eq(RunFlags.from_query("?qa=1"), PackedStringArray([RunFlags.QA]))


func test_autoplay_never_comes_from_a_link() -> void:
	assert_eq(RunFlags.from_query("?autoplay&autoplay-games=3&autoplay-menu"),
		PackedStringArray())


func test_seed_without_a_whole_number_is_dropped() -> void:
	assert_eq(RunFlags.from_query("?seed=abc&seed="), PackedStringArray())


func test_an_empty_query_gives_nothing() -> void:
	assert_eq(RunFlags.from_query(""), PackedStringArray())
	assert_eq(RunFlags.from_query("?"), PackedStringArray())


func test_has_flag_reads_the_given_list() -> void:
	assert_true(RunFlags.has_flag(RunFlags.from_query("?qa"), RunFlags.QA))
	assert_false(RunFlags.has_flag(PackedStringArray(), RunFlags.QA))
	assert_false(RunFlags.has_flag(RunFlags.from_query("?touch"), RunFlags.QA))
