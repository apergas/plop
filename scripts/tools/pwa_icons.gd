extends SceneTree
## Composes the web build's icons, assets/pwa/icon_512.png, icon_180.png and icon_144.png: one
## creature (CREATURE, its figure as in the game) over the wood of the jar's back wall, lit behind it and dark at the
## corners. It fills ICON_FILL of the square, so a phone that cuts the icon to a circle keeps it
## whole. Run it not headless (it draws the figure):
## ./tools/godot.cmd --path . --script res://scripts/tools/pwa_icons.gd then --import. Excluded from the export (scripts/tools/*). To try another creature without
## touching the icons: -- <id> <folder>.

const SIZES: Array[int] = [512, 180, 144]
const CREATURE := "gota"
const ICON_FILL := 0.74
const OUT := "res://assets/pwa"
const Shot := preload("res://scripts/tools/creature_shot.gd")
## A clean square of the jar's back wall.
const WALL := "res://assets/room/tarro_detras.webp"
const WALL_AT := Rect2i(228, 680, 300, 300)
## How light the wall is behind the creature and at the corners, and the creature's soft shadow.
const LIGHT := 1.35
const DARK := 0.45
const SHADOW := Color(0.08, 0.03, 0.01, 0.55)
const SHADOW_DROP := 0.03


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var id: String = args[0] if args.size() > 0 else CREATURE
	var folder: String = args[1] if args.size() > 1 else ProjectSettings.globalize_path(OUT)
	var side := SIZES[0]
	var icon := _wall(side)
	var figure: Image = await Shot.take(self, Chain.by_id(id), 2 * side)
	figure.convert(Image.FORMAT_RGBA8)
	figure = figure.get_region(figure.get_used_rect())
	var fit := side * ICON_FILL / maxf(figure.get_width(), figure.get_height())
	figure.resize(roundi(figure.get_width() * fit), roundi(figure.get_height() * fit),
		Image.INTERPOLATE_LANCZOS)
	var at := (Vector2i(side, side) - figure.get_size()) / 2
	icon.blend_rect(_shadow(figure), Rect2i(Vector2i.ZERO, figure.get_size()),
		at + Vector2i(0, roundi(side * SHADOW_DROP)))
	icon.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), at)
	icon.convert(Image.FORMAT_RGB8)
	for size in SIZES:
		var copy := icon.duplicate() as Image
		if size != side:
			copy.resize(size, size, Image.INTERPOLATE_LANCZOS)
		var path := folder.path_join("icon_%d.png" % size)
		copy.save_png(path)
		print("Icono: %s" % path)
	quit()


func _load(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


func _wall(side: int) -> Image:
	var wall := _load(WALL).get_region(WALL_AT)
	wall.resize(side, side, Image.INTERPOLATE_LANCZOS)
	var middle := Vector2.ONE * side / 2.0
	for y in side:
		for x in side:
			var far := Vector2(x, y).distance_to(middle) / middle.length()
			var light := lerpf(LIGHT, DARK, smoothstep(0.1, 1.0, far))
			var wood := wall.get_pixel(x, y)
			wall.set_pixel(x, y, Color(wood.r * light, wood.g * light, wood.b * light))
	return wall


func _shadow(figure: Image) -> Image:
	var shadow := figure.duplicate() as Image
	for y in shadow.get_height():
		for x in shadow.get_width():
			shadow.set_pixel(x, y, Color(SHADOW, SHADOW.a * figure.get_pixel(x, y).a))
	return shadow
