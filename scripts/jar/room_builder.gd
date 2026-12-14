class_name RoomBuilder extends RefCounted
## Constructor: static; builds the boy's room around the jar, at night, and keeps no state: the
## desk the jar stands on, the window with the moon and its stars (up on the left), the shelf with
## its books (up on the right) and the jar's lid standing by them. The wall's things (desk,
## window) are flat unshaded meshes; the things in the room (the moon, the shelf, the books, the
## lid) have volume, drawn with ToonLook like the creatures. All in dim room-* tokens, between
## the wall (JarBuilder.BACKDROP_Z) and the jar's back (JarBuilder.BACK_Z), so the creatures and
## the HUD always read over it. Metres of the jar: the floor at y 0. JarBuilder.backdrop() calls
## room().

## The desk: its top is level with the jar frame's bottom; a light edge, then the dark front.
const DESK_TOP := -0.18
const DESK_EDGE := 0.14
const DESK_DEPTH := 6.0
const DESK_WIDTH := 40.0
const DESK_Z := -4.0
## The window, up on the left, over the jar's mouth (behind the HUD).
const WINDOW_AT := Vector2(-2.3, 10.0)
const WINDOW_SIZE := Vector2(2.6, 2.2)
const WINDOW_BAR := 0.1
const WINDOW_Z := -5.4
const MOON_AT := Vector2(0.55, 0.45)
const MOON_RADIUS := 0.32
const MOON_HALO := 0.55
## The moon is a ball half sunk in the window's glass, with two dark craters on its face (offset
## and radius as shares of MOON_RADIUS); the window's bars stand in front of it (BARS_Z).
const BARS_Z := 0.4
const CRATERS: Array[Vector3] = [Vector3(0.3, -0.25, 0.22), Vector3(-0.2, 0.35, 0.14)]
## Stars inside the window's glass, as offsets from its centre.
const STARS: Array[Vector2] = [Vector2(-0.85, 0.6), Vector2(-0.35, 0.25), Vector2(-0.95, -0.5),
	Vector2(0.75, -0.55), Vector2(0.15, -0.75)]
const STAR := 0.06
## The shelf, up on the right, and its books (width, height, tilt in degrees).
const SHELF_AT := Vector2(2.4, 9.2)
const SHELF_SIZE := Vector2(2.6, 0.14)
const SHELF_Z := -5.0
const BOOKS: Array[Vector3] = [Vector3(0.26, 0.82, 0.0), Vector3(0.2, 0.7, 0.0),
	Vector3(0.3, 0.9, 0.0), Vector3(0.22, 0.62, 0.0), Vector3(0.28, 0.78, 14.0)]
const BOOK_GAP := 0.04
const BOOK_COLORS: Array[StringName] = [&"room-book-1", &"room-book-2", &"room-book-3"]
## Books and shelf have depth and are turned a little, so a side and the top show.
const BOOK_DEPTH := 0.5
const BOOK_TURN := Vector2(6.0, -28.0)
## A light band near each end of a book's spine (share of its height from its middle).
const BOOK_BANDS: Array[float] = [-0.32, 0.32]
const BOOK_BAND := 0.05
const SHELF_DEPTH := 0.7
const SHELF_TURN := 10.0
const ROOM_OUTLINE := 0.02
## The lid, a short cylinder seen nearly head on, standing on the shelf right of the books,
## leaning on them and turned a little so its edge shows.
const LID_AT := Vector2(3.2, 0.0)
const LID_RADIUS := 0.4
const LID_THICK := 0.12
const LID_TILT := -8.0
const LID_TURN := -25.0
## Its rim: a darker ring on its face (inner and outer radii as a share of LID_RADIUS), and a
## small light glint up on the left.
const LID_RING := Vector2(0.7, 0.84)
const LID_GLINT_AT := Vector2(-0.6, 0.55)
const LID_GLINT_RADIUS := 0.07


static func room(root: Node3D) -> void:
	_desk(root)
	_window(root)
	_shelf(root)


static func _desk(root: Node3D) -> void:
	root.add_child(_box(Vector2(DESK_WIDTH, DESK_EDGE),
		Vector3(0.0, DESK_TOP - DESK_EDGE / 2.0, DESK_Z), &"room-wood"))
	root.add_child(_box(Vector2(DESK_WIDTH, DESK_DEPTH),
		Vector3(0.0, DESK_TOP - DESK_EDGE - DESK_DEPTH / 2.0, DESK_Z), &"room-wood-dark"))


static func _window(root: Node3D) -> void:
	var at := Vector3(WINDOW_AT.x, WINDOW_AT.y, WINDOW_Z)
	root.add_child(_box(WINDOW_SIZE, at, &"room-wood"))
	var glass := WINDOW_SIZE - Vector2.ONE * 2.0 * WINDOW_BAR
	root.add_child(_box(glass, at + Vector3(0.0, 0.0, 0.02), &"room-window"))
	var moon := at + Vector3(MOON_AT.x, MOON_AT.y, 0.03)
	root.add_child(_disc(MOON_HALO, moon, &"room-moon-halo"))
	var moon_color := UiTokens.color(&"room-moon")
	root.add_child(_ball(MOON_RADIUS, moon, moon_color))
	for crater: Vector3 in CRATERS:
		var face := Vector2(crater.x, crater.y) * MOON_RADIUS
		var depth := sqrt(MOON_RADIUS * MOON_RADIUS - face.length_squared())
		root.add_child(_ball(crater.z * MOON_RADIUS, moon + Vector3(face.x, face.y,
			depth - crater.z * MOON_RADIUS * 0.6), moon_color.darkened(0.14)))
	for star: Vector2 in STARS:
		root.add_child(_box(Vector2.ONE * STAR, at + Vector3(star.x, star.y, 0.04),
			&"room-moon"))
	root.add_child(_box(Vector2(WINDOW_BAR, glass.y), at + Vector3(0.0, 0.0, BARS_Z),
		&"room-wood"))
	root.add_child(_box(Vector2(glass.x, WINDOW_BAR), at + Vector3(0.0, 0.0, BARS_Z),
		&"room-wood"))


static func _shelf(root: Node3D) -> void:
	var board := _solid(Vector3(SHELF_SIZE.x, SHELF_SIZE.y, SHELF_DEPTH),
		Vector3(SHELF_AT.x, SHELF_AT.y, SHELF_Z - 0.1), UiTokens.color(&"room-wood"))
	board.rotation_degrees.x = SHELF_TURN
	root.add_child(board)
	var top := SHELF_AT.y + SHELF_SIZE.y / 2.0
	var x := SHELF_AT.x - SHELF_SIZE.x / 2.0 + 0.2
	for i in BOOKS.size():
		var book := BOOKS[i]
		var color := UiTokens.color(BOOK_COLORS[i % BOOK_COLORS.size()])
		var node := _solid(Vector3(book.x, book.y, BOOK_DEPTH),
			Vector3(x + book.x / 2.0, top + book.y / 2.0, SHELF_Z + 0.02), color)
		node.rotation_degrees = Vector3(BOOK_TURN.x, BOOK_TURN.y, book.z)
		for band: float in BOOK_BANDS:
			var stripe := _solid(Vector3(book.x + 0.01, BOOK_BAND, BOOK_DEPTH + 0.01),
				Vector3(0.0, band * book.y, 0.0), color.lightened(0.3))
			stripe.material_overlay = null
			node.add_child(stripe)
		root.add_child(node)
		x += book.x + BOOK_GAP
	var lid := Node3D.new()
	lid.position = Vector3(LID_AT.x, top + LID_RADIUS, SHELF_Z + 0.1)
	lid.rotation_degrees = Vector3(0.0, LID_TURN, LID_TILT)
	var body := CylinderMesh.new()
	body.top_radius = LID_RADIUS
	body.bottom_radius = LID_RADIUS
	body.height = LID_THICK
	body.radial_segments = 40
	var cap := ToonLook.outlined(_mesh(body, UiTokens.color(&"room-lid")), ROOM_OUTLINE)
	cap.rotation_degrees.x = 90.0
	lid.add_child(cap)
	var ring := TorusMesh.new()
	ring.inner_radius = LID_RADIUS * LID_RING.x
	ring.outer_radius = LID_RADIUS * LID_RING.y
	ring.rings = 40
	var ridge := _mesh(ring, UiTokens.color(&"room-lid-dark"))
	ridge.rotation_degrees.x = 90.0
	ridge.position.z = LID_THICK / 2.0
	ridge.scale.y = 0.4
	lid.add_child(ridge)
	lid.add_child(_disc(LID_GLINT_RADIUS, Vector3(LID_GLINT_AT.x * LID_RADIUS,
		LID_GLINT_AT.y * LID_RADIUS, LID_THICK / 2.0 + 0.03), &"room-lid-shine"))
	root.add_child(lid)


## A box with depth, toon-shaded in color with an outline.
static func _solid(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := ToonLook.outlined(_mesh(mesh, color), ROOM_OUTLINE)
	node.position = at
	return node


## A ball of radius, toon-shaded without a rim.
static func _ball(radius: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 32
	mesh.rings = 16
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = ToonLook.material(color, 0.0)
	node.position = at
	return node


static func _mesh(mesh: Mesh, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = ToonLook.material(color, 0.0)
	return node


## A flat box of size (width × height) facing the camera, unshaded in the token's colour.
static func _box(size: Vector2, at: Vector3, token: StringName) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, 0.02)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = JarBuilder.unshaded(UiTokens.color(token))
	node.position = at
	return node


## A flat round disc facing the camera (a cylinder turned towards it).
static func _disc(radius: float, at: Vector3, token: StringName) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.02
	mesh.radial_segments = 32
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = JarBuilder.unshaded(UiTokens.color(token))
	node.rotation_degrees.x = 90.0
	node.position = at
	return node
