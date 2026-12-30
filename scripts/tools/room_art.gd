extends SceneTree
## Makes assets/room/habitacion.jpg out of the original drawing (art_inbox/habitacion.jpg): SCALE
## times bigger, so a phone's screen no longer blows it up, with its edges thinned back to what they
## were (a «warp sharp»: near an edge each pixel is taken from a little farther away from it, so the
## blur of the enlargement narrows and no halo appears). Run it again if the drawing changes, then
## --import: ./tools/godot.cmd --headless --path . --script res://scripts/tools/room_art.gd
## Excluded from the export (scripts/tools/*). To try it elsewhere: -- <out.jpg>.

const SOURCE := "res://art_inbox/habitacion.jpg"
const OUT := "res://assets/room/habitacion.jpg"
const SCALE := 2
const QUALITY := 0.9
## How strong an edge counts (the brightness step at which it is a whole one), how wide its pull
## reaches (box blurs of BLUR pixels each side) and how far it moves a pixel, at most MOST.
const EDGE := 0.35
const BLUR := 1
const PASSES := 2
const PULL := 4.0
const MOST := 0.8


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out: String = args[0] if args.size() > 0 else ProjectSettings.globalize_path(OUT)
	var image := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	image.convert(Image.FORMAT_RGB8)
	image.resize(image.get_width() * SCALE, image.get_height() * SCALE, Image.INTERPOLATE_LANCZOS)
	_sharpen(image).save_jpg(out, QUALITY)
	print("Habitación: %s, %d x %d" % [out, image.get_width(), image.get_height()])
	quit()


func _sharpen(image: Image) -> Image:
	var w := image.get_width()
	var h := image.get_height()
	var bytes := image.get_data()
	var edge := _edges(bytes, w, h)
	for pass_index in PASSES:
		edge = _blur(edge, w, h, 1, w)
		edge = _blur(edge, h, w, w, 1)
	var result := bytes.duplicate()
	for y in range(3, h - 3):
		for x in range(3, w - 3):
			var i := y * w + x
			var dx := clampf((edge[i - 1] - edge[i + 1]) * PULL, -MOST, MOST)
			var dy := clampf((edge[i - w] - edge[i + w]) * PULL, -MOST, MOST)
			if absf(dx) + absf(dy) < 0.02:
				continue
			var x0 := floori(x + dx)
			var y0 := floori(y + dy)
			var fx := x + dx - x0
			var fy := y + dy - y0
			var a := (y0 * w + x0) * 3
			var b := a + w * 3
			for c in 3:
				var top := lerpf(bytes[a + c], bytes[a + c + 3], fx)
				var bottom := lerpf(bytes[b + c], bytes[b + c + 3], fx)
				result[i * 3 + c] = roundi(lerpf(top, bottom, fy))
	return Image.create_from_data(w, h, false, Image.FORMAT_RGB8, result)


## How much of an edge each pixel is, 0 to 1 (Sobel over the brightness).
func _edges(bytes: PackedByteArray, w: int, h: int) -> PackedFloat32Array:
	var light := PackedFloat32Array()
	light.resize(w * h)
	for i in w * h:
		light[i] = (bytes[i * 3] * 0.3 + bytes[i * 3 + 1] * 0.59 + bytes[i * 3 + 2] * 0.11) / 255.0
	var edge := PackedFloat32Array()
	edge.resize(w * h)
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			var i := y * w + x
			var gx := light[i - w + 1] + 2.0 * light[i + 1] + light[i + w + 1] \
				- light[i - w - 1] - 2.0 * light[i - 1] - light[i + w - 1]
			var gy := light[i + w - 1] + 2.0 * light[i + w] + light[i + w + 1] \
				- light[i - w - 1] - 2.0 * light[i - w] - light[i - w + 1]
			edge[i] = minf(sqrt(gx * gx + gy * gy) / EDGE, 1.0)
	return edge


## A running box blur along lines of length pixels, step apart; the lines are next apart.
func _blur(values: PackedFloat32Array, length: int, lines: int, step: int,
		next: int) -> PackedFloat32Array:
	var result := values.duplicate()
	var size := BLUR * 2 + 1
	for line in lines:
		var start := line * next
		var sum := 0.0
		for k in size:
			sum += values[start + k * step]
		for k in range(BLUR, length - BLUR - 1):
			result[start + k * step] = sum / size
			sum += values[start + (k + BLUR + 1) * step] - values[start + (k - BLUR) * step]
	return result
