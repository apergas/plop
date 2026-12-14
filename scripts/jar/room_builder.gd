class_name RoomBuilder extends RefCounted
## Constructor: static; builds the boy's room around the jar, at night, and keeps no state: the
## desk the jar stands on, the window with the moon and its stars (up on the left), the shelf with
## its books (up on the right) and the jar's lid standing by them. Only the window's glass, its
## stars and the desk's front are flat; the rest is rounded blocks (LowPoly.rounded_box) and
## balls with volume, drawn with ToonLook like the creatures. All in dim room-* tokens, between
## the wall (JarBuilder.BACKDROP_Z) and the jar's back (JarBuilder.BACK_Z), so the creatures and
## the HUD always read over it. Metres of the jar: the floor at y 0. JarBuilder.backdrop() calls
## room().

## The desk: a rounded board tipped towards the camera, so its top shows behind the jar (from
## DESK_TOP down at its front edge), then the dark front.
const DESK_TOP := -0.18
const DESK_BOARD := Vector2(0.2, 1.4)
const DESK_TURN := 14.0
const DESK_DEPTH := 6.0
const DESK_WIDTH := 40.0
const DESK_Z := -4.0
## The window, up on the left, over the jar's mouth (behind the HUD): small enough that the score
## and the record above it, and the jar's rim under it, stay clear of its frame and its sill.
const WINDOW_AT := Vector2(-2.3, 9.7)
const WINDOW_SIZE := Vector2(1.71, 1.44)
## The width the moon and the stars below were placed for; they shrink with the window.
const WINDOW_DESIGN := 2.6
const WINDOW_BAR := 0.1
const WINDOW_Z := -5.4
## The frame's wood: its bars' width and depth, and the sill under it (size, how far it sticks
## out at each side, its tip towards the camera).
const FRAME_WOOD := Vector2(0.16, 0.24)
const SILL := Vector3(0.18, 0.5, 0.15)
const SILL_TURN := 18.0
## The moon sits in the window's left pane, clear of the title's tagline.
const MOON_AT := Vector2(-0.55, 0.45)
const MOON_RADIUS := 0.32
const MOON_HALO := 0.4
## The moon is a ball half sunk in the window's glass, with two dark craters on its face (offset
## and radius as shares of MOON_RADIUS); the window's bars stand in front of it (BARS_Z).
const BARS_Z := 0.4
const CRATERS: Array[Vector3] = [Vector3(0.3, -0.25, 0.22), Vector3(-0.2, 0.35, 0.14)]
## Stars inside the window's glass, as offsets from its centre.
const STARS: Array[Vector2] = [Vector2(0.85, 0.6), Vector2(0.35, 0.25), Vector2(0.95, -0.5),
	Vector2(-0.75, -0.55), Vector2(-0.15, -0.75)]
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
## How round the blocks' edges are: a share of their thinnest side, never past ROUND_MAX.
const ROUND_SHARE := 0.35
const ROUND_MAX := 0.07
## The lid, a short cylinder seen nearly head on, standing on the shelf right of the books,
## leaning on them and turned a little so its edge shows.
const LID_AT := Vector2(3.2, 0.0)
const LID_RADIUS := 0.4
const LID_THICK := 0.12
const LID_TILT := -8.0
const LID_TURN := -25.0
## The lid's rim is rounded this much (a quarter circle in LID_ROUND_STEPS), its side has LID_SIDES.
const LID_ROUND := 0.03
const LID_ROUND_STEPS := 3
const LID_SIDES := 40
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
	var tip := deg_to_rad(DESK_TURN)
	var reach := (DESK_BOARD.x * cos(tip) + DESK_BOARD.y * sin(tip)) / 2.0
	var board := _solid(Vector3(DESK_WIDTH, DESK_BOARD.x, DESK_BOARD.y),
		Vector3(0.0, DESK_TOP + reach - 2.0 * DESK_BOARD.x, DESK_Z), UiTokens.color(&"room-wood"))
	board.rotation_degrees.x = DESK_TURN
	root.add_child(board)
	var front := board.position.y - reach
	root.add_child(_box(Vector2(DESK_WIDTH, DESK_DEPTH),
		Vector3(0.0, front - DESK_DEPTH / 2.0, DESK_Z - 1.0), &"room-wood-dark"))


static func _window(root: Node3D) -> void:
	var at := Vector3(WINDOW_AT.x, WINDOW_AT.y, WINDOW_Z)
	var wood := UiTokens.color(&"room-wood")
	var glass := WINDOW_SIZE - Vector2.ONE * 2.0 * WINDOW_BAR
	var fit := WINDOW_SIZE.x / WINDOW_DESIGN
	root.add_child(_box(glass, at + Vector3(0.0, 0.0, 0.02), &"room-window"))
	var moon := at + Vector3(MOON_AT.x * fit, MOON_AT.y * fit, 0.03)
	var moon_radius := MOON_RADIUS * fit
	root.add_child(_disc(MOON_HALO * fit, moon, &"room-moon-halo"))
	var moon_color := UiTokens.color(&"room-moon")
	root.add_child(_ball(moon_radius, moon, moon_color))
	for crater: Vector3 in CRATERS:
		var face := Vector2(crater.x, crater.y) * moon_radius
		var depth := sqrt(moon_radius * moon_radius - face.length_squared())
		root.add_child(_ball(crater.z * moon_radius, moon + Vector3(face.x, face.y,
			depth - crater.z * moon_radius * 0.6), moon_color.darkened(0.14)))
	for star: Vector2 in STARS:
		root.add_child(_disc(STAR * fit / 2.0, at + Vector3(star.x * fit, star.y * fit, 0.04),
			&"room-moon"))
	var half := WINDOW_SIZE / 2.0 - Vector2.ONE * FRAME_WOOD.x / 2.0
	var bars := at + Vector3(0.0, 0.0, BARS_Z)
	for side: float in [-1.0, 1.0]:
		root.add_child(_solid(Vector3(FRAME_WOOD.x, WINDOW_SIZE.y, FRAME_WOOD.y),
			bars + Vector3(side * half.x, 0.0, 0.0), wood))
		root.add_child(_solid(Vector3(WINDOW_SIZE.x, FRAME_WOOD.x, FRAME_WOOD.y),
			bars + Vector3(0.0, side * half.y, 0.0), wood))
	root.add_child(_solid(Vector3(WINDOW_BAR, glass.y, FRAME_WOOD.y * 0.8), bars, wood))
	root.add_child(_solid(Vector3(glass.x, WINDOW_BAR, FRAME_WOOD.y * 0.8), bars, wood))
	var sill := _solid(Vector3(WINDOW_SIZE.x + 2.0 * SILL.x, SILL.z, SILL.y),
		bars + Vector3(0.0, -WINDOW_SIZE.y / 2.0 - SILL.z / 2.0, 0.1), wood)
	sill.rotation_degrees.x = SILL_TURN
	root.add_child(sill)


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
			var stripe := _solid(Vector3(book.x + 0.012, BOOK_BAND, BOOK_DEPTH + 0.012),
				Vector3(0.0, band * book.y, 0.0), color.lightened(0.3), false)
			node.add_child(stripe)
		root.add_child(node)
		x += book.x + BOOK_GAP
	var lid := Node3D.new()
	lid.position = Vector3(LID_AT.x, top + LID_RADIUS, SHELF_Z + 0.1)
	lid.rotation_degrees = Vector3(0.0, LID_TURN, LID_TILT)
	var body := LowPoly.blob(_lid_profile(), LID_SIDES)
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


## The lid's side profile for LowPoly.blob: a disc LID_THICK deep, its rim rounded by LID_ROUND, so
## the smooth normals leave no crack for the outline along either edge.
static func _lid_profile() -> Array[Vector2]:
	var half := LID_THICK / 2.0
	var edge := LID_RADIUS - LID_ROUND
	var inner := half - LID_ROUND
	var profile: Array[Vector2] = [Vector2(0.0, -half)]
	for k in LID_ROUND_STEPS + 1:
		var angle := PI / 2.0 * k / LID_ROUND_STEPS
		profile.append(Vector2(edge + LID_ROUND * sin(angle), -inner - LID_ROUND * cos(angle)))
	for k in LID_ROUND_STEPS + 1:
		var angle := PI / 2.0 * k / LID_ROUND_STEPS
		profile.append(Vector2(edge + LID_ROUND * cos(angle), inner + LID_ROUND * sin(angle)))
	profile.append(Vector2(0.0, half))
	return profile


## A block with depth and rounded edges, toon-shaded in color, with an outline unless outline
## is false.
static func _solid(size: Vector3, at: Vector3, color: Color, outline := true) -> MeshInstance3D:
	var thin := minf(size.x, minf(size.y, size.z))
	var mesh := LowPoly.rounded_box(size, minf(thin * ROUND_SHARE, ROUND_MAX))
	var node := _mesh(mesh, color)
	if outline:
		node = ToonLook.outlined(node, ROOM_OUTLINE)
	node.position = at
	return node


## A ball of radius, toon-shaded without a rim.
static func _ball(radius: float, at: Vector3, color: Color) -> MeshInstance3D:
	var node := _mesh(LowPoly.sphere(radius, 32), color)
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
	var node := MeshInstance3D.new()
	node.mesh = LowPoly.cylinder(radius, 0.02, 32)
	node.material_override = JarBuilder.unshaded(UiTokens.color(token))
	node.rotation_degrees.x = 90.0
	node.position = at
	return node
