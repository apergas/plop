class_name PatchStyle extends StyleBox
## A StyleBox that draws a texture in nine pieces, like StyleBoxTexture, but at a scale: its
## corners keep their shape at `scale` units a pixel, so a drawing with more pixels than units
## stays sharp on a phone (StyleBoxTexture draws a corner's pixel as one unit). With a fill, a flat
## rect under it, `inset` units in from each edge. WoodStyle makes them.

var _texture: Texture2D
## The corners in the texture, in pixels: left, top, right, bottom.
var _patch: Vector4
var _scale := 1.0
var _fill := Color.TRANSPARENT
var _inset := 0.0


static func make(texture: Texture2D, patch: Vector4, scale: float,
		fill := Color.TRANSPARENT, inset := 0.0) -> PatchStyle:
	var style := PatchStyle.new()
	style._texture = texture
	style._patch = patch
	style._scale = scale
	style._fill = fill
	style._inset = inset
	return style


func _draw(item: RID, rect: Rect2) -> void:
	if _fill.a > 0.0:
		RenderingServer.canvas_item_add_rect(item, rect.grow(-_inset), _fill)
	var size := _texture.get_size()
	var from_x := [0.0, _patch.x, size.x - _patch.z, size.x]
	var from_y := [0.0, _patch.y, size.y - _patch.w, size.y]
	var to_x := _stops(rect.position.x, rect.size.x, _patch.x, _patch.z)
	var to_y := _stops(rect.position.y, rect.size.y, _patch.y, _patch.w)
	for row in 3:
		for column in 3:
			var to := Rect2(to_x[column], to_y[row], to_x[column + 1] - to_x[column],
				to_y[row + 1] - to_y[row])
			if not to.has_area():
				continue
			RenderingServer.canvas_item_add_texture_rect_region(item, to, _texture.get_rid(),
				Rect2(from_x[column], from_y[row], from_x[column + 1] - from_x[column],
					from_y[row + 1] - from_y[row]))


## Where the pieces end along one side: the corners at scale, squeezed if they don't fit.
func _stops(start: float, length: float, first: float, last: float) -> Array[float]:
	var scale := minf(_scale, length / (first + last))
	return [start, start + first * scale, start + length - last * scale, start + length]
