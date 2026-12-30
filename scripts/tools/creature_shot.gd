extends RefCounted
## Constructor: static; one picture of a creature for the offline tools (creature_skins, pwa_icons,
## splash): its figure as in the game, head on, over nothing, in a square of side pixels placed as
## CreatureArt places its drawing. It needs the renderer (never headless). Excluded from the export.


static func take(tree: SceneTree, data: CreatureData, side: int) -> Image:
	var view := SubViewport.new()
	view.size = Vector2i(side, side)
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_8X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child(view)
	var figure := CreatureLooks.build(data)
	figure.scale = Vector3.ONE / data.radius
	view.add_child(figure)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.0 / CreatureArt.RADIUS
	camera.position = Vector3(0.0, (CreatureArt.CENTRE.y - 0.5) * camera.size, 20.0)
	view.add_child(camera)
	camera.current = true
	for frame in 4:
		await tree.process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	view.queue_free()
	return image
