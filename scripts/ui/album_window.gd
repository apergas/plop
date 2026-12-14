class_name AlbumWindow extends ModalWindow
## Node: the boy's album of cards, opened from the title, filling the screen: under its title, how
## many of the chain's 8 he has («3 de 8», Bestiary.count()), then a cream page in a scroll with a
## printed slot for each link of the chain, two to a row. An empty slot shows its number and the
## creature's silhouette; a found one has its card pasted over it, a little crooked (TILTS): the
## number, the creature turning, its name and the boy's note. Volver, the scrim or Esc close it
## (closed).

signal closed

const TITLE_TEXT := "Álbum"
const COUNT_TEXT := "%d de %d"
const NUMBER_TEXT := "Nº %d"
const BACK_TEXT := "Volver"
const COLUMNS := 2
## Each card's tilt in degrees, by its number: fixed, so a card is always as crooked.
const TILTS: Array[float] = [-3.0, 2.0, 1.0, -2.5, 3.5, -1.5, 2.5, -3.5]

## Public for the autoplay's tour (it scrolls to the end).
var scroll: ScrollContainer


func _init(profile: Profile) -> void:
	super(TITLE_TEXT, true)
	add_line(COUNT_TEXT % [Bestiary.count(profile), Chain.MAX_LEVEL], UiTheme.CAPTION)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var page := PanelContainer.new()
	page.theme_type_variation = UiTheme.ALBUM_PAGE
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(page)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", UiTokens.SPACE_4)
	grid.add_theme_constant_override(&"v_separation", UiTokens.SPACE_4)
	page.add_child(grid)
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level)
		grid.add_child(_slot(data, Bestiary.is_discovered(profile, data.id)))
	add_button(BACK_TEXT).pressed.connect(closed.emit)
	back_requested.connect(closed.emit)


## The printed slot of a creature; with known, its card pasted over it.
func _slot(data: CreatureData, known: bool) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.theme_type_variation = UiTheme.ALBUM_SLOT
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.mouse_filter = Control.MOUSE_FILTER_PASS
	if known:
		var card := _card(data)
		slot.add_child(card)
		# A container resets its children's rotation every time it sorts them: tilt after it.
		slot.sort_children.connect(func() -> void: _tilt(card, data.level))
	else:
		slot.add_child(_face(data, false))
	return slot


## A card found: lighter paper over the slot.
func _card(data: CreatureData) -> PanelContainer:
	var card := PanelContainer.new()
	card.theme_type_variation = UiTheme.ALBUM_CARD
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_child(_face(data, true))
	return card


## Crooks a card by its number's TILTS angle around its centre.
func _tilt(card: Control, level: int) -> void:
	card.pivot_offset = card.size / 2.0
	card.rotation_degrees = TILTS[level - 1]


## What is printed or drawn: the number and the creature (its silhouette in an empty slot) and,
## on a card, its name and the boy's note.
func _face(data: CreatureData, known: bool) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", UiTokens.SPACE_1)
	_ink(column, NUMBER_TEXT % data.level, UiTheme.ALBUM_NUMBER)
	var view := CreatureView.new(UiTokens.ALBUM_VIEW)
	view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	view.spin = known
	view.show_creature(data, not known)
	column.add_child(view)
	if known:
		_ink(column, data.display_name, UiTheme.ALBUM_NAME)
		_ink(column, data.lore, UiTheme.ALBUM_NOTE)
	return column


func _ink(parent: Control, text: String, variation: StringName) -> void:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
