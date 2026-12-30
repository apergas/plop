class_name JarArt extends RefCounted
## Constructor: static; builds the painted jar and the painted room behind it for
## JarBuilder, and keeps no state. The room (assets/room/habitacion.jpg) is one quad behind
## everything, centred on what the camera looks at. The jar is two drawings of the same canvas:
## its back (the back wall, the inner sides and the floor of the crate) behind every creature, and
## its front (the frame, its golden corners and its rope handles) in front of them, its middle
## clear. Each is cut into a grid of pieces (GRID_X, GRID_Y, in the drawing's pixels): the pieces
## around the inside keep the drawing's proportions (PIXEL metres a pixel), the middle ones
## stretch so that the inside of the front frame is exactly the jar's inside (JarSpec.WIDTH ×
## JarSpec.HEIGHT, the floor at y 0), and the floor of the crate keeps its depth. All unshaded:
## the drawings read as painted. The room is the original made bigger by scripts/tools/room_art.gd.
## The sides are cut once more, under the golden corners (CORNER) and around the rope handles
## (ROPE), so those keep their proportions too and only the plain wood between them stretches.

const ROOM := preload("res://assets/room/habitacion.jpg")
const BACK := preload("res://assets/room/tarro_detras.webp")
const FRONT := preload("res://assets/room/tarro_delante.webp")
## The room's height in metres (the camera shows 13.5 to 15.6 on a phone held upright).
const ROOM_HEIGHT := 16.0
const ROOM_Z := -5.5
## The jar's drawings: the columns' edges (the handles, the inner edges of the frame) and the
## rows' (the back's top rim, the frame's inner top, the crate floor's far edge, the frame's
## inner bottom, the bottom), in pixels of the 756 × 1344 canvas.
const GRID_X: Array[float] = [40.0, 129.0, 626.0, 715.0]
const GRID_Y: Array[float] = [505.0, 632.0, 1005.0, 1132.0, 1197.0]
## The row that stretches.
const ROPE_ROW := 1
## Where the top corners end and the rows the rope handles take, in the same pixels.
const CORNER := 660.0
const ROPE := Vector2(716.0, 874.0)
## Metres per pixel of the pieces that keep their proportions.
const PIXEL := 0.0085
const BACK_Z := -1.8
## In front of the creatures where they meet the frame, at its sides, and behind the lines.
const FRONT_Z := 1.2


static func room(root: Node3D) -> void:
	var size := ROOM.get_size()
	var quad := QuadMesh.new()
	quad.size = Vector2(ROOM_HEIGHT * size.x / size.y, ROOM_HEIGHT)
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = _material(ROOM)
	node.position = Vector3(0.0, JarSpec.VIEW_CENTER_Y, ROOM_Z)
	root.add_child(node)


static func jar(root: Node3D) -> void:
	for layer: Array in [[BACK, BACK_Z], [FRONT, FRONT_Z]]:
		var node := MeshInstance3D.new()
		node.mesh = _grid(layer[0])
		node.material_override = _material(layer[0])
		node.position.z = layer[1]
		root.add_child(node)


## The edges of the grid in metres: x from the left, y from the top (the floor at y 0).
static func _edges_x() -> Array[float]:
	var side := (GRID_X[1] - GRID_X[0]) * PIXEL
	var half := JarSpec.WIDTH / 2.0
	return [-half - side, -half, half, half + (GRID_X[3] - GRID_X[2]) * PIXEL]


static func _edges_y() -> Array[float]:
	var floor_depth := (GRID_Y[3] - GRID_Y[2]) * PIXEL
	return [JarSpec.HEIGHT + (GRID_Y[1] - GRID_Y[0]) * PIXEL, JarSpec.HEIGHT, floor_depth, 0.0,
		-(GRID_Y[4] - GRID_Y[3]) * PIXEL]


static func _grid(texture: Texture2D) -> ArrayMesh:
	var size := texture.get_size()
	var xs := _edges_x()
	var ys := _edges_y()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in GRID_Y.size() - 1:
		for column in GRID_X.size() - 1:
			var uv0 := Vector2(GRID_X[column] / size.x, GRID_Y[row] / size.y)
			var uv1 := Vector2(GRID_X[column + 1] / size.x, GRID_Y[row + 1] / size.y)
			var top_left := Vector3(xs[column], ys[row], 0.0)
			var bottom_right := Vector3(xs[column + 1], ys[row + 1], 0.0)
			if row == ROPE_ROW and column != 1:
				_side(surface, top_left, bottom_right, uv0, uv1, size.y)
			else:
				_quad(surface, top_left, bottom_right, uv0, uv1)
	return surface.commit()


## The stretched piece of a side, cut in four: the end of the golden corner and the handle at
## their own size, the handle as high up the side as in the drawing, and the wood around it.
static func _side(surface: SurfaceTool, a: Vector3, b: Vector3, uv_a: Vector2, uv_b: Vector2,
		pixels: float) -> void:
	var rope := ROPE / pixels
	var middle := (rope.x + rope.y) / 2.0
	var y := lerpf(a.y, b.y, (middle - uv_a.y) / (uv_b.y - uv_a.y))
	var half := (ROPE.y - ROPE.x) * PIXEL / 2.0
	var ys: Array[float] = [a.y, a.y - (CORNER / pixels - uv_a.y) * pixels * PIXEL, y + half, y - half, b.y]
	var vs: Array[float] = [uv_a.y, CORNER / pixels, rope.x, rope.y, uv_b.y]
	for i in 4:
		_quad(surface, Vector3(a.x, ys[i], 0.0), Vector3(b.x, ys[i + 1], 0.0),
			Vector2(uv_a.x, vs[i]), Vector2(uv_b.x, vs[i + 1]))


static func _quad(surface: SurfaceTool, a: Vector3, b: Vector3, uv_a: Vector2,
		uv_b: Vector2) -> void:
	var corners := [[a, uv_a], [Vector3(b.x, a.y, 0.0), Vector2(uv_b.x, uv_a.y)], [b, uv_b],
		[Vector3(a.x, b.y, 0.0), Vector2(uv_a.x, uv_b.y)]]
	for index: int in [0, 1, 2, 0, 2, 3]:
		surface.set_uv(corners[index][1])
		surface.add_vertex(corners[index][0])


static func _material(texture: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return material
