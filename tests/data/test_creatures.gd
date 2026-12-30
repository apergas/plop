extends GutTest
## data/creatures: the eight files agree with the chain (ids, levels, radii) and each has its
## name and its note in the album, the boy's, in the first person. Nothing loaded is changed.


func _files() -> Array:
	var names := []
	for file in DirAccess.get_files_at("res://data/creatures"):
		if file.ends_with(".tres"):
			names.append(file.get_basename())
	names.sort()
	return names


func test_there_is_one_file_per_link_of_the_chain() -> void:
	var expected := Chain.IDS.duplicate()
	expected.sort()
	assert_eq(_files().size(), 8)
	assert_eq(_files(), expected)


func test_each_file_matches_its_place_in_the_chain() -> void:
	for i in Chain.IDS.size():
		var data := Chain.data(i + 1)
		assert_not_null(data)
		assert_eq(data.id, Chain.IDS[i])
		assert_eq(data.level, i + 1)


func test_the_radii_strictly_increase() -> void:
	for level in range(2, Chain.MAX_LEVEL + 1):
		assert_gt(Chain.data(level).radius, Chain.data(level - 1).radius)
	assert_gt(Chain.data(1).radius, 0.0)


func test_every_creature_has_a_name_a_look_and_its_lore() -> void:
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level)
		assert_ne(data.display_name.strip_edges(), "", data.id)
		assert_ne(data.lore.strip_edges(), "", data.id)
		assert_ne(data.look, "", data.id)
		assert_ne(data.lore, data.display_name, data.id)


## Each has its drawing, a square with no transparency (CreatureArt cuts it with the figure), and its
## radius, the one the game is balanced with.
func test_every_creature_is_drawn_and_keeps_its_size() -> void:
	var radii := [0.3, 0.4, 0.52, 0.66, 0.82, 1.0, 1.22, 1.48]
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level)
		assert_almost_eq(data.radius, radii[level - 1], 0.0001, data.id)
		assert_not_null(data.art, data.id)
		assert_eq(data.art.get_width(), data.art.get_height(), data.id)
		assert_false(data.art.has_alpha(), data.id)


## The notes are the boy's: each says «I» somewhere (a verb in the first person, «mío» or «yo»).
func test_every_note_is_written_by_the_boy() -> void:
	var first_person := ["cacé", "encontré", "miro", "probé", "mío", "yo "]
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level)
		var note := data.lore.to_lower()
		assert_true(first_person.any(func(word: String) -> bool: return note.contains(word)),
			data.id)
