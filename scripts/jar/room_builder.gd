class_name RoomBuilder extends RefCounted
## Constructor: static; builds the boy's room around the jar, at night, and keeps no state: the
## desk the jar stands on, the window with the moon and its stars (up on the left), the shelf with
## its books (up on the right) and the jar's lid standing by them. Every piece is an
## unshaded mesh in a dim room-* token, between the wall (JarBuilder.BACKDROP_Z) and the jar's
## back (JarBuilder.BACK_Z), so the creatures and the HUD always read over it. Metres of the jar:
## the floor at y 0. JarBuilder.backdrop() calls room().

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
## The lid, a disc seen head on, standing on the shelf right of the books, leaning on them.
const LID_AT := Vector2(3.2, 0.0)
const LID_RADIUS := 0.4
const LID_TILT := -8.0
## Its rim: a darker disc, then the lid's again on top, so a ring shows (radii as a share of
## LID_RADIUS), and a small light glint up on the left.
const LID_RING := Vector2(0.84, 0.7)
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
	var moon := at + Vector3(MOON_AT.x, MOON_AT.y, 0.04)
	root.add_child(_disc(MOON_HALO, moon, &"room-moon-halo"))
	root.add_child(_disc(MOON_RADIUS, moon + Vector3(0.0, 0.0, 0.01), &"room-moon"))
	for star: Vector2 in STARS:
		root.add_child(_box(Vector2.ONE * STAR, at + Vector3(star.x, star.y, 0.04),
			&"room-moon"))
	root.add_child(_box(Vector2(WINDOW_BAR, glass.y), at + Vector3(0.0, 0.0, 0.06),
		&"room-wood"))
	root.add_child(_box(Vector2(glass.x, WINDOW_BAR), at + Vector3(0.0, 0.0, 0.06),
		&"room-wood"))


static func _shelf(root: Node3D) -> void:
	root.add_child(_box(SHELF_SIZE, Vector3(SHELF_AT.x, SHELF_AT.y, SHELF_Z), &"room-wood"))
	var top := SHELF_AT.y + SHELF_SIZE.y / 2.0
	var x := SHELF_AT.x - SHELF_SIZE.x / 2.0 + 0.2
	for i in BOOKS.size():
		var book := BOOKS[i]
		var node := _box(Vector2(book.x, book.y),
			Vector3(x + book.x / 2.0, top + book.y / 2.0, SHELF_Z + 0.02),
			BOOK_COLORS[i % BOOK_COLORS.size()])
		node.rotation_degrees.z = book.z
		if book.z != 0.0:
			node.position.z += 0.005
		root.add_child(node)
		x += book.x + BOOK_GAP
	var lid := Node3D.new()
	lid.position = Vector3(LID_AT.x, top + LID_RADIUS, SHELF_Z + 0.03)
	lid.rotation_degrees.z = LID_TILT
	lid.add_child(_disc(LID_RADIUS, Vector3.ZERO, &"room-lid"))
	lid.add_child(_disc(LID_RADIUS * LID_RING.x, Vector3(0.0, 0.0, 0.01), &"room-lid-dark"))
	lid.add_child(_disc(LID_RADIUS * LID_RING.y, Vector3(0.0, 0.0, 0.02), &"room-lid"))
	lid.add_child(_disc(LID_GLINT_RADIUS,
		Vector3(LID_GLINT_AT.x, LID_GLINT_AT.y, 0.03) * LID_RADIUS, &"room-lid-shine"))
	root.add_child(lid)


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
