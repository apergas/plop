class_name WoodStyle extends RefCounted
## Constructor: static; the interface's wood, as styleboxes for UiTheme: a window (the jar's own
## frame with its brass corners, dark wood inside), a button's plank (up, or pressed: darker and
## sunk), the hole left by a button that can't be used, a selector's chosen option and the sliders'
## brass knob. The drawings are assets/ui/*.webp, cut out of the jar's by
## scripts/tools/wood_ui.gd. In high contrast everything is flat: no drawing, surface-window with a
## border-window frame.

const FRAME := preload("res://assets/ui/marco.webp")
const PLANK := preload("res://assets/ui/tabla.webp")
const PLANK_DOWN := preload("res://assets/ui/tabla_pulsada.webp")

## Units a pixel, the corners in pixels (left, top, right, bottom), and how thick the frame's beams
## are in units: the fill starts under them and the content after them.
const FRAME_SCALE := 0.75
const FRAME_PATCH := Vector4(86.0, 94.0, 86.0, 84.0)
const BEAM := 43
const FILL_INSET := 30.0

const PLANK_SCALE := 0.5
const PLANK_PATCH := Vector4(28.0, 44.0, 28.0, 36.0)

## The knob: KNOB units wide, painted KNOB_DETAIL times bigger.
const KNOB := 32
const KNOB_DETAIL := 3


static func window() -> StyleBox:
	if UiTokens.high_contrast:
		return DsTheme.window_style()
	var style := PatchStyle.make(FRAME, FRAME_PATCH, FRAME_SCALE,
		UiTokens.color(&"surface-window"), FILL_INSET)
	_margins(style, BEAM + UiTokens.SPACE_2, BEAM + UiTokens.SPACE_4)
	return style


static func plank(pressed := false) -> StyleBox:
	if UiTokens.high_contrast:
		return _flat(&"surface-selected" if pressed else &"surface-window", &"border-window")
	var style := PatchStyle.make(PLANK_DOWN if pressed else PLANK, PLANK_PATCH, PLANK_SCALE)
	_margins(style, UiTokens.SPACE_2, UiTokens.SPACE_1)
	return style


static func hole() -> StyleBox:
	return _flat(&"surface-hole", &"border-hole")


## The option chosen in a selector: filled, the same shape as the hole beside it.
static func chosen() -> StyleBox:
	return _flat(&"border-focus", &"border-focus")


static func knob() -> Texture2D:
	var side := KNOB * KNOB_DETAIL
	var image := Image.create(side, side, true, Image.FORMAT_RGBA8)
	var flat := UiTokens.high_contrast
	var rim := UiTokens.color(&"wood-outline")
	var metal := UiTokens.color(&"white" if flat else &"brass-400")
	var shine := UiTokens.color(&"white" if flat else &"brass-200")
	var radius := side / 2.0
	for y in side:
		for x in side:
			var at := Vector2(x + 0.5, y + 0.5) - Vector2.ONE * radius
			var inside := radius - at.length()
			var light := 1.0 - (at + Vector2.ONE * radius * 0.35).length() / radius
			var color := rim.lerp(metal.lerp(shine, clampf(light, 0.0, 1.0)),
				clampf(inside - UiTokens.BORDER_2 * KNOB_DETAIL, 0.0, 1.0))
			color.a = clampf(inside, 0.0, 1.0)
			image.set_pixel(x, y, color)
	image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	texture.set_size_override(Vector2i(KNOB, KNOB))
	return texture


static func _flat(fill: StringName, border: StringName) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = UiTokens.color(fill)
	style.border_color = UiTokens.color(border)
	style.set_border_width_all(UiTokens.BORDER_3)
	style.set_corner_radius_all(UiTokens.RADIUS_L)
	_margins(style, UiTokens.SPACE_2, UiTokens.SPACE_1)
	return style


static func _margins(style: StyleBox, side: float, above: float) -> void:
	style.content_margin_left = side
	style.content_margin_right = side
	style.content_margin_top = above
	style.content_margin_bottom = above
