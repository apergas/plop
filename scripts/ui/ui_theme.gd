class_name UiTheme extends DsTheme
## Constructor: static; the game's theme: the design system core's DsTheme plus the game's own
## part (the wood of the windows, the buttons, the selectors and the sliders, WoodStyle's; the
## points, the combo and the logo labels, the helps' charge bar, the album's paper and ink) and its
## big buttons.
## Its only state is DsTheme's: the fonts and the theme applied, and DsTheme.touch, which it
## writes. The screens call everything through UiTheme (UiTheme.big_button(), UiTheme.CAPTION...):
## the generic part comes from DsTheme. apply(), ensure() and build() keep DsTheme's signatures
## (GDScript checks a redefined static function against its parent's) and hand it _extend().
## Pattern taken from Villaclaro's scripts/ui/ui_theme.gd.

## The points in the HUD and in the end window: display-m, text-accent, outline-m.
const SCORE := &"ScoreLabel"
## «¡Combo ×n!»: title-l, text-accent, outline-l.
const COMBO := &"ComboLabel"
## The game's name on the title, display-xl, and its second line, title-l.
const LOGO := &"LogoLabel"
const LOGO_SUB := &"LogoSubLabel"
## A help's charge bar (PowerButton): surface-track empty, text-accent full, rounded RADIUS_S.
const POWER_BAR := &"PowerBar"
## The album: its cream page, the printed slot of each card, a card found (PanelContainers), and
## the ink on them (Labels): a number (label), a name (body) and the boy's note (caption, softer,
## only on a card).
const ALBUM_PAGE := &"AlbumPage"
const ALBUM_SLOT := &"AlbumSlot"
const ALBUM_CARD := &"AlbumCard"
const ALBUM_NUMBER := &"AlbumNumberLabel"
const ALBUM_NAME := &"AlbumNameLabel"
const ALBUM_NOTE := &"AlbumNoteLabel"


## Puts the theme on (again only if high_contrast changed). DisplaySettings.apply() calls it.
static func apply(window: Window, high_contrast := false, extend := Callable()) -> void:
	DsTheme.touch = Device.is_touch()
	DsTheme.apply(window, high_contrast, _extend if extend.is_null() else extend)


## The scenes that run on their own (no title before them) put the theme on once.
static func ensure(window: Window, extend := Callable()) -> void:
	DsTheme.touch = Device.is_touch()
	DsTheme.ensure(window, _extend if extend.is_null() else extend)


## DsTheme's Theme with the game's part.
static func build(extend := Callable()) -> Theme:
	return DsTheme.build(_extend if extend.is_null() else extend)


## A big plank (the core's ACTION_BUTTON) of at least button-big-w × button-big-h, more than a
## finger: every button of the title and of the windows. The finger never leaves a focus mark.
static func big_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.theme_type_variation = ACTION_BUTTON
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(UiTokens.BUTTON_BIG_W, UiTokens.BUTTON_BIG_H)
	return button


## The game's version ("v0.1.0") in caption, text-primary with the outline, added to parent (a
## full-screen Control) in its bottom right corner, SPACE_3 in. A Label never takes the mouse.
static func version_label(parent: Control) -> Label:
	var label := Label.new()
	label.text = "v%s" % ProjectSettings.get_setting("application/config/version")
	style_label(label, &"caption", &"text-primary", UiTokens.OUTLINE_S)
	parent.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT,
		Control.PRESET_MODE_MINSIZE, UiTokens.SPACE_3)
	return label


## The game's part of the Theme; DsTheme.build() calls it with the Theme it builds.
static func _extend(theme: Theme) -> void:
	_wood(theme)
	_label(theme, SCORE, &"display-m", &"text-accent", UiTokens.OUTLINE_M)
	_label(theme, COMBO, &"title-l", &"text-accent", UiTokens.OUTLINE_L)
	_label(theme, LOGO, &"display-xl", &"text-accent", UiTokens.OUTLINE_XL)
	_label(theme, LOGO_SUB, &"title-l", &"text-primary", UiTokens.OUTLINE_L)
	_power_bar(theme)
	_album(theme)


## The wood over the core's windows and buttons: a plank, sunk while pressed (or while its help is
## being used), and a hole when it can't be used.
static func _wood(theme: Theme) -> void:
	theme.set_stylebox(&"panel", &"PanelContainer", WoodStyle.window())
	theme.set_stylebox(&"panel", CARD, WoodStyle.window())
	for type: StringName in [ACTION_BUTTON, MENU_BUTTON]:
		theme.set_stylebox(&"normal", type, WoodStyle.plank())
		theme.set_stylebox(&"hover", type, WoodStyle.plank())
		theme.set_stylebox(&"pressed", type, WoodStyle.plank(true))
		theme.set_stylebox(&"hover_pressed", type, WoodStyle.plank(true))
		theme.set_stylebox(&"disabled", type, WoodStyle.hole())
		for color: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
			theme.set_color(color, type, UiTokens.color(&"text-on-wood"))
		theme.set_color(&"font_outline_color", type, UiTokens.color(&"wood-outline"))
		theme.set_constant(&"outline_size", type, UiTokens.OUTLINE_S)
	for state: StringName in [&"normal", &"hover", &"disabled"]:
		theme.set_stylebox(state, SELECTOR, WoodStyle.hole())
	for state: StringName in [&"pressed", &"hover_pressed"]:
		theme.set_stylebox(state, SELECTOR, WoodStyle.chosen())
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_disabled"]:
		theme.set_icon(state, &"HSlider", WoodStyle.knob())


static func _power_bar(theme: Theme) -> void:
	theme.set_type_variation(POWER_BAR, &"ProgressBar")
	var track := StyleBoxFlat.new()
	track.bg_color = UiTokens.color(&"surface-track")
	track.set_corner_radius_all(UiTokens.RADIUS_S)
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = UiTokens.color(&"text-accent")
	theme.set_stylebox(&"background", POWER_BAR, track)
	theme.set_stylebox(&"fill", POWER_BAR, fill)


static func _album(theme: Theme) -> void:
	_paper(theme, ALBUM_PAGE, &"album-page", UiTokens.RADIUS_M, UiTokens.SPACE_4)
	_paper(theme, ALBUM_SLOT, &"album-slot", UiTokens.RADIUS_S, UiTokens.SPACE_2)
	_paper(theme, ALBUM_CARD, &"album-card", UiTokens.RADIUS_S, UiTokens.SPACE_2)
	_label(theme, ALBUM_NUMBER, &"label", &"album-ink")
	_label(theme, ALBUM_NAME, &"body", &"album-ink")
	_label(theme, ALBUM_NOTE, &"caption", &"album-ink-soft")


## A PanelContainer variation of flat paper in color, with radius corners and margin inside.
static func _paper(theme: Theme, type: StringName, color: StringName, radius: int,
		margin: int) -> void:
	theme.set_type_variation(type, &"PanelContainer")
	var style := StyleBoxFlat.new()
	style.bg_color = UiTokens.color(color)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(margin)
	theme.set_stylebox(&"panel", type, style)
