class_name Hud extends CanvasLayer
## Node, a piece of Game: the round's HUD on layer-hud. Top left the points (SCORE) and the
## record; top right «Siguiente» with the creature after the waiting one (a CreatureView) and the
## pause button; «¡Combo ×n!» centred over the mouth of the jar from a combo of 2, for as long as
## the combo can go on (Scoring.COMBO_WINDOW); at the bottom the helps' PowerButtons, Romper on the
## left, the Imán in the middle and Cambiar on the right, off when they can't be used, with their
## charge bars, glowing when one is earned (pulse_power()); while Romper chooses, its button stays
## pressed and the hint (PICK_TEXT) takes the combo's place. Game calls it; score_point() is where
## the sparks land and bump_score() makes the points jump when one does; it reports
## pause_requested, break_requested, magnet_requested and swap_requested. Everything but the buttons lets the finger
## through to the jar.

signal pause_requested
signal break_requested
signal magnet_requested
signal swap_requested

const NEXT_TEXT := "Siguiente"
const RECORD_TEXT := "Récord: %d"
const COMBO_TEXT := "¡Combo ×%d!"
const PICK_TEXT := "Toca la criatura que quieres romper"
const FADE := 0.2
const COMBO_POP := 1.2
const COMBO_POP_TIME := 0.15
## The helps, for set_help() and pulse_power(), and what their buttons say.
const BREAK := &"break"
const SWAP := &"swap"
const MAGNET := &"magnet"
const HELP_TEXTS := {BREAK: "Romper ×%d", SWAP: "Cambiar ×%d", MAGNET: "Imán ×%d"}
## A spark landing: the points grow to SCORE_BUMP and back, SCORE_BUMP_TIME each way.
const SCORE_BUMP := 1.15
const SCORE_BUMP_TIME := 0.08

var _score: Label
var _record: Label
var _next: CreatureView
var _row: HBoxContainer
var _combo: Label
var _combo_tween: Tween
## The helps' PowerButtons and whether each can be used now, by help (BREAK, SWAP, MAGNET).
var _helps := {}
var _usable := {}
var _hint: Label
var _picking := false
var _bump: Tween


func _init() -> void:
	layer = UiTokens.LAYER_HUD
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_row = HBoxContainer.new()
	_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE,
		UiTokens.SPACE_6)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", UiTokens.SPACE_4)
	root.add_child(_row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left.add_theme_constant_override(&"separation", 0)
	_row.add_child(left)
	_score = _label(left, UiTheme.SCORE, "0")
	_record = _label(left, UiTheme.OUTLINED, RECORD_TEXT % 0)
	var next_box := VBoxContainer.new()
	next_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	next_box.add_theme_constant_override(&"separation", 0)
	_row.add_child(next_box)
	_label(next_box, UiTheme.OUTLINED, NEXT_TEXT).horizontal_alignment = \
		HORIZONTAL_ALIGNMENT_CENTER
	_next = CreatureView.new(UiTokens.NEXT_VIEW)
	_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	next_box.add_child(_next)
	var pause := PauseButton.new()
	pause.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pause.pressed.connect(pause_requested.emit)
	_row.add_child(pause)
	_combo = _label(root, UiTheme.COMBO, "")
	_combo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_combo.offset_top = UiTokens.HUD_COMBO_TOP
	_combo.offset_bottom = UiTokens.HUD_COMBO_TOP
	_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo.hide()
	_hint = _label(root, UiTheme.OUTLINED, PICK_TEXT)
	_hint.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hint.offset_top = UiTokens.HUD_COMBO_TOP
	_hint.offset_bottom = UiTokens.HUD_COMBO_TOP
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.hide()
	var bottom := HBoxContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE,
		Control.PRESET_MODE_MINSIZE, UiTokens.SPACE_4)
	# Its height is not known yet: it grows upwards from the bottom edge, never past it.
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bottom)
	bottom.add_theme_constant_override(&"separation", 0)
	_add_help(bottom, BREAK, break_requested, true)
	_add_gap(bottom)
	_add_help(bottom, MAGNET, magnet_requested)
	_add_gap(bottom)
	_add_help(bottom, SWAP, swap_requested)


func set_score(score: int) -> void:
	_score.text = str(score)


func set_record(best: int) -> void:
	_record.text = RECORD_TEXT % best


## The middle of the points' digits (the Label is as wide as its column), where the sparks land.
func score_point() -> Vector2:
	var rect := _score.get_global_rect()
	return Vector2(rect.position.x + _score.get_minimum_size().x / 2.0, rect.get_center().y)


func bump_score() -> void:
	_score.pivot_offset = Vector2(_score.get_minimum_size().x / 2.0, _score.size.y / 2.0)
	if _bump:
		_bump.kill()
	_bump = create_tween()
	_bump.tween_property(_score, "scale", Vector2.ONE * SCORE_BUMP, SCORE_BUMP_TIME)
	_bump.tween_property(_score, "scale", Vector2.ONE, SCORE_BUMP_TIME)


func set_next(data: CreatureData) -> void:
	_next.show_creature(data)


## After a merge: from a combo of 2, «¡Combo ×n!» pops and stays while the combo can go on.
func show_combo(combo: int) -> void:
	if combo < 2:
		return
	_combo.text = COMBO_TEXT % combo
	_combo.show()
	_combo.modulate.a = 1.0
	_combo.pivot_offset = _combo.size / 2.0
	_combo.scale = Vector2.ONE * COMBO_POP
	if _combo_tween:
		_combo_tween.kill()
	_combo_tween = create_tween()
	_combo_tween.tween_property(_combo, "scale", Vector2.ONE, COMBO_POP_TIME)
	_combo_tween.tween_interval(Scoring.COMBO_WINDOW)
	_combo_tween.tween_property(_combo, "modulate:a", 0.0, FADE)
	_combo_tween.tween_callback(_combo.hide)


## A help's charges, whether it can be used now (a button that can't is off) and how far it is
## from its next charge (PowerUps.NO_BAR: no bar).
func set_help(which: StringName, charges: int, usable: bool, progress: float) -> void:
	var button: PowerButton = _helps[which]
	button.text = HELP_TEXTS[which] % charges
	button.set_progress(progress)
	_usable[which] = usable
	_show_usable()


## A charge earned: its button glows.
func pulse_power(which: StringName) -> void:
	(_helps[which] as PowerButton).pulse()


## Romper is choosing (on) or not: its button pressed, the hint shown and the other helps off
## (they do nothing meanwhile).
func set_picking(on: bool) -> void:
	_picking = on
	_show_usable()
	(_helps[BREAK] as PowerButton).set_pressed_no_signal(on)
	_hint.visible = on


func _show_usable() -> void:
	for which: StringName in _helps:
		(_helps[which] as PowerButton).disabled = not _usable[which] \
			or (_picking and which != BREAK)


## The button of a help in row, off and with no charges until set_help(); pressing it emits
## request.
func _add_help(row: Control, which: StringName, request: Signal, toggle := false) -> void:
	var button := PowerButton.new(toggle)
	button.pressed.connect(request.emit)
	row.add_child(button)
	_helps[which] = button
	set_help(which, 0, false, PowerUps.NO_BAR)


func _add_gap(row: Control) -> void:
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(gap)


func _label(parent: Control, variation: StringName, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = variation
	parent.add_child(label)
	return label


## Drops the combo of the round before (a new round starts clean).
func clear() -> void:
	if _combo_tween:
		_combo_tween.kill()
	_combo.hide()
	set_picking(false)
