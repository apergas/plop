extends SceneTree
## Makes what the web page shows while it loads: assets/pwa/splash.png, the game's name over the
## painted CREATURE with nothing behind it (project.godot's boot splash, which the export also
## copies next to the page), and prints the page's background, the room small and out of focus, as
## the «data:» address that goes in html/head_include (export_presets.cfg), so it is there before
## anything is downloaded. Run it not headless (it draws the text), then --import:
## ./tools/godot.cmd --path . --script res://scripts/tools/splash.gd
## Excluded from the export (scripts/tools/*).

const OUT := "res://assets/pwa/splash.png"
const CREATURE := "gota"
const Shot := preload("res://scripts/tools/creature_shot.gd")
const ROOM := "res://art_inbox/habitacion.jpg"
const SIZE := Vector2i(400, 480)
## The title's own label is drawn this much bigger; the figure's side, before that.
const SCALE := 1.3
const FIGURE := 192
## The background: this small (the page stretches it), after going down to BLUR, and this dark.
const BACK := Vector2i(90, 160)
const BLUR := Vector2i(18, 32)
const DARK := 0.62
const QUALITY := 0.95


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var view := SubViewport.new()
	view.size = SIZE
	view.size_2d_override = Vector2i(SIZE / SCALE)
	view.size_2d_override_stretch = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var column := VBoxContainer.new()
	column.theme = UiTheme.build()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	view.add_child(column)
	var title := Label.new()
	title.text = "¡Plop!"
	title.theme_type_variation = UiTheme.LOGO
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var figure := TextureRect.new()
	var shot: Image = await Shot.take(self, Chain.by_id(CREATURE), 1024)
	shot = shot.get_region(shot.get_used_rect())
	shot.generate_mipmaps()
	figure.texture = ImageTexture.create_from_image(shot)
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	figure.custom_minimum_size = Vector2(FIGURE, FIGURE)
	column.add_child(figure)
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT))
	print("Portada: %s" % OUT)
	print("Fondo: data:image/jpeg;base64,%s" % Marshalls.raw_to_base64(_back()))
	quit()


func _back() -> PackedByteArray:
	var room := Image.load_from_file(ProjectSettings.globalize_path(ROOM))
	room.resize(BLUR.x, BLUR.y, Image.INTERPOLATE_LANCZOS)
	room.resize(BACK.x, BACK.y, Image.INTERPOLATE_CUBIC)
	room.adjust_bcs(DARK, 1.0, 1.0)
	return room.save_jpg_to_buffer(QUALITY)
