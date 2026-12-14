extends SceneTree
## Renders the chain's eight creatures in two rows of four over the game's backdrop (JarBuilder,
## without the motes), each scaled to the same size, into the PNG given after --, to compare how
## the figures look. Run it not headless (it needs the renderer):
## ./tools/godot.cmd --path . --script res://scripts/tools/creature_lineup.gd -- out.png
## Excluded from the export (scripts/tools/*).

const SIZE := Vector2i(1200, 680)
## Each figure is scaled to this radius, and the cells are this far apart.
const RADIUS := 0.8
const STEP := Vector2(2.6, 2.9)
const COLUMNS := 4


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var out := args[0] if not args.is_empty() else "user://lineup.png"
	var view := SubViewport.new()
	view.size = SIZE
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var stage := Node3D.new()
	view.add_child(stage)
	JarBuilder.backdrop(stage, false)
	var center := Vector3(0.0, JarSpec.VIEW_CENTER_Y, 0.0)
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level)
		var figure := CreatureLooks.build(data)
		var cell := Vector2((level - 1) % COLUMNS, (level - 1) / COLUMNS)
		figure.position = center + Vector3((cell.x - 1.5) * STEP.x, (0.5 - cell.y) * STEP.y, 0.0)
		figure.scale = Vector3.ONE * RADIUS / data.radius
		stage.add_child(figure)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = STEP.y * 2.0 + 0.4
	camera.position = center + Vector3(0.0, 0.2, 20.0)
	stage.add_child(camera)
	camera.current = true
	for frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(out)
	print("Lineup: %s" % out)
	quit()
