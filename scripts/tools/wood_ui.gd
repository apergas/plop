extends SceneTree
## Cuts the interface's wood out of the jar's front drawing (art_inbox/tarro_delante.webp) into
## assets/ui/: marco.webp (the window's frame, hollow) and tabla.webp and tabla_pulsada.webp (a
## button's plank, up and pressed). WoodStyle draws them. Run it again if the drawing changes, then
## --import: ./tools/godot.cmd --headless --path . --script res://scripts/tools/wood_ui.gd
## Excluded from the export (scripts/tools/*).

const SOURCE := "res://art_inbox/tarro_delante.webp"
const OUT := "res://assets/ui/"
const QUALITY := 0.9

## The frame in the drawing; in the frame, the glass to take out, and the rows where the rope
## handles touch its sides (SIDE pixels in from each edge).
const FRAME := Rect2i(72, 562, 613, 634)
const GLASS := Rect2i(56, 69, 500, 502)
const ROPE := Vector2i(98, 548)
const SIDE := 7

## A clean strip of the frame's lower beam, and the plank made of it: PER_UNIT pixels a unit.
const STRIP := Rect2i(160, 1141, 440, 42)
const PER_UNIT := 2.0
const PLANK := Vector2i(800, 160)
const RADIUS := 10.0
const BORDER := 2.5
## How far the plank stands over the wood (its shadow), and sinks when pressed.
const RISE := 4.0
const OUTLINE := Color("3b1a0a")
const SHADOW := Color("2a1206b0")
const PRESSED := 0.72


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var source := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	source.convert(Image.FORMAT_RGBA8)
	_save(_frame(source), "marco")
	var strip := source.get_region(STRIP)
	strip.resize(PLANK.x, PLANK.y, Image.INTERPOLATE_LANCZOS)
	_save(_plank(strip, false), "tabla")
	_save(_plank(strip, true), "tabla_pulsada")
	quit()


func _save(image: Image, name: String) -> void:
	image.save_webp(OUT + name + ".webp", true, QUALITY)
	print("%s: %d x %d" % [name, image.get_width(), image.get_height()])


func _frame(source: Image) -> Image:
	var frame := source.get_region(FRAME)
	frame.fill_rect(GLASS, Color.TRANSPARENT)
	var rows := ROPE.y - ROPE.x
	frame.fill_rect(Rect2i(0, ROPE.x, SIDE, rows), Color.TRANSPARENT)
	frame.fill_rect(Rect2i(FRAME.size.x - SIDE, ROPE.x, SIDE, rows), Color.TRANSPARENT)
	return frame


func _plank(strip: Image, pressed: bool) -> Image:
	var rise := RISE * PER_UNIT
	var size := Vector2(PLANK.x, PLANK.y - rise)
	var top := rise if pressed else 0.0
	var image := Image.create(PLANK.x, PLANK.y, false, Image.FORMAT_RGBA8)
	for y in PLANK.y:
		for x in PLANK.x:
			var at := Vector2(x + 0.5, y + 0.5)
			var inside := -_box(at - Vector2(0.0, top), size)
			var wood := strip.get_pixel(x, clampi(roundi((y - top) * PLANK.y / size.y), 0,
				PLANK.y - 1))
			wood.a = 1.0
			if pressed:
				wood = Color(wood.r * PRESSED, wood.g * PRESSED, wood.b * PRESSED)
			var color := OUTLINE.lerp(wood, clampf(inside - BORDER * PER_UNIT + 0.5, 0.0, 1.0))
			color.a = clampf(inside + 0.5, 0.0, 1.0)
			if not pressed:
				var under := SHADOW
				under.a *= clampf(0.5 - _box(at - Vector2(0.0, rise), size), 0.0, 1.0)
				color = under.blend(color)
			image.set_pixel(x, y, color)
	return image


## The distance from at to the edge of a rounded box of size at the origin; negative inside.
func _box(at: Vector2, size: Vector2) -> float:
	var radius := RADIUS * PER_UNIT
	var q := (at - size / 2.0).abs() - size / 2.0 + Vector2.ONE * radius
	return q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - radius
