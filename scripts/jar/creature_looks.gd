class_name CreatureLooks extends RefCounted
## Constructor: static; builds the figure of a creature from its CreatureData for its caller
## (CreatureBody, DropAim, CreatureView, the PWA icon tool) and keeps no state but caches: the
## materials and the meshes (immutable, so every figure of a size shares them). Every creature
## is a smooth round body (LowPoly.blob, its hand-made profile cut along a curve) facing the
## camera (+Z), drawn with ToonLook (two tones, a highlight, a rim of
## light) and a dark outline, with two eyes, plus the one or two features of its look
## (data.look), in data.accent:
## - gota: a drop, its tip up;
## - slime: a squashed ball with a mouth; slime_mejillas: the same with pink cheeks;
## - seta: a cream ball (accent) under a red cap (color) with cream dots;
## - murcielago: two big dark wings, thin slabs, rising in a V from the shoulders;
## - lobo: two ears and a light snout with a dark nose;
## - golem: a lumpy stone (fixed lumps) with moss on top;
## - dragon: two small horns between two big darker wings rising in a V from the shoulders.
## Sizes are fractions of the radius, so a figure reads the same at any size. Seen head on, from
## far and on a small screen. silhouette paints every part in creature-silhouette, flat, unlit
## and without outline (the album's empty slot). A creature with a drawing (CreatureData.art) is the
## same figure painted with it (CreatureArt).

const SEGMENTS := 28
## How far the golem's lumps push its stone in and out, as a share of its radius.
const LUMP := 0.07
const RINGS := 14
## How wide the seta's head is, as a share of its ball: narrower than the cap, which covers it.
const SETA_HEAD := 0.9
## Each step of a hand-made profile (drop, slime, dome) is cut in this many, along a smooth curve.
const PROFILE_SUBDIVISIONS := 4
## The primitives' sides (eyes, cheeks, dots, snout, ears, horns).
const PART_SIDES := 20
## The dark line around each body and ear (ToonLook), in metres plus a share of the radius.
const OUTLINE_WIDTH := 0.025
const OUTLINE_SHARE := 0.03
const EYE_COLOR := Color("#1a1020")
const SHINE_COLOR := Color.WHITE
## A wing's outline, from the shoulder round to its tip and down its scalloped edge.
const WING_EDGE: Array[Vector2] = [Vector2(0.0, 0.95), Vector2(0.9, 1.85), Vector2(0.9, 1.4),
		Vector2(0.75, 1.5), Vector2(0.72, 1.2), Vector2(0.52, 1.3), Vector2(0.4, 1.0)]
## How thick a wing is, in radii: enough for its light and its outline to read.
const WING_THICK := 0.08

static var _materials := {}
## The built meshes by part and size ("ball:0.600"): a figure is built at every drop and merge.
static var _meshes := {}


static func build(data: CreatureData, silhouette := false) -> Node3D:
	var root := Node3D.new()
	var r := data.radius
	var main := _paint(data.color, silhouette)
	var main_color := data.color
	var second := _paint(data.accent, silhouette)
	var eye_y := 0.12
	match data.look:
		"gota":
			_outlined(r, silhouette, _add(root, _drop_mesh(r), main))
		"slime", "slime_mejillas":
			_outlined(r, silhouette, _add(root, _slime_mesh(r), main))
			_add(root, LowPoly.sphere(0.12 * r, PART_SIDES), _paint(EYE_COLOR, silhouette),
				Vector3(0.0, -0.3 * r, 0.9 * r), Vector3.ZERO, Vector3(1.6, 0.6, 0.5))
			if data.look == "slime_mejillas":
				for side: float in [-1.0, 1.0]:
					_add(root, LowPoly.sphere(0.13 * r, PART_SIDES), second,
						Vector3(side * 0.58 * r, -0.12 * r, 0.78 * r), Vector3.ZERO,
						Vector3(1.3, 0.7, 0.4))
		"seta":
			eye_y = -0.05
			_outlined(r, silhouette, _add(root, _ball_mesh(r), second, Vector3.ZERO, Vector3.ZERO,
				Vector3(SETA_HEAD, 1.0, 1.0)))
			_outlined(r, silhouette, _add(root, _dome_mesh(1.0 * r, 0.75 * r), main,
				Vector3(0.0, 0.2 * r, 0.0)))
			for dot: Vector3 in [Vector3(0.0, 0.82, 0.66), Vector3(-0.55, 0.52, 0.78),
					Vector3(0.55, 0.52, 0.78), Vector3(-0.84, 0.3, 0.45),
					Vector3(0.84, 0.3, 0.45)]:
				_add(root, LowPoly.sphere(0.12 * r, PART_SIDES), second, dot * r, Vector3.ZERO,
					Vector3(1.0, 0.8, 0.5))
		"murcielago":
			_outlined(r, silhouette, _add(root, _ball_mesh(r), main))
			_wings(root, r, _paint(main_color.darkened(0.2), silhouette), silhouette)
		"lobo":
			eye_y = 0.22
			_outlined(r, silhouette, _add(root, _ball_mesh(r), main))
			_ears(root, r, 0.24, 0.6, 0.4, 8.0, main, silhouette)
			_add(root, LowPoly.sphere(0.34 * r, PART_SIDES), second, Vector3(0.0, -0.18 * r, 0.82 * r),
				Vector3.ZERO, Vector3(1.2, 0.85, 1.0))
			_add(root, LowPoly.sphere(0.1 * r, PART_SIDES), _paint(EYE_COLOR, silhouette),
				Vector3(0.0, -0.08 * r, 1.13 * r))
		"golem":
			eye_y = 0.1
			_outlined(r, silhouette, _add(root, _golem_mesh(r), main))
			_outlined(r, silhouette, _add(root, _dome_mesh(0.85 * r, 0.4 * r), second,
				Vector3(0.0, 0.62 * r, 0.0)))
		"dragon":
			_outlined(r, silhouette, _add(root, _ball_mesh(r), main))
			_ears(root, r, 0.18, 0.95, 0.17, 6.0, second, silhouette)
			_wings(root, r, _paint(main_color.darkened(0.25), silhouette), silhouette)
		_:
			_outlined(r, silhouette, _add(root, _ball_mesh(r), main))
	_eyes(root, r, eye_y, silhouette)
	if data.art and not silhouette:
		CreatureArt.paint(root, data.art, r)
	return root


## The mesh cached under key, made by make the first time.
static func _cached(key: String, make: Callable) -> ArrayMesh:
	if not _meshes.has(key):
		_meshes[key] = make.call()
	return _meshes[key]


## A smooth lathe of a ball's profile, already round.
static func _ball_mesh(r: float) -> ArrayMesh:
	return _cached("ball:%.3f" % r, func() -> ArrayMesh:
		return LowPoly.blob(_ball(r), SEGMENTS))


static func _drop_mesh(r: float) -> ArrayMesh:
	return _cached("drop:%.3f" % r, func() -> ArrayMesh: return _soft_blob(_drop(r)))


static func _slime_mesh(r: float) -> ArrayMesh:
	return _cached("slime:%.3f" % r, func() -> ArrayMesh: return _soft_blob(_slime(r)))


static func _dome_mesh(radius: float, height: float) -> ArrayMesh:
	return _cached("dome:%.3f:%.3f" % [radius, height],
		func() -> ArrayMesh: return _soft_blob(_dome(radius, height)))


static func _golem_mesh(r: float) -> ArrayMesh:
	return _cached("golem:%.3f" % r, func() -> ArrayMesh: return _lumpy(_ball_mesh(r)))


## A smooth lathe of a hand-made profile, its steps first cut along a curve.
static func _soft_blob(profile: Array[Vector2]) -> ArrayMesh:
	return LowPoly.blob(_soft(profile), SEGMENTS)


## A mesh with every point pushed in or out by a fixed pattern of its direction (three sines), the
## normals made again: the same lumps every time, a smooth-lit stone and not a ball.
static func _lumpy(mesh: ArrayMesh) -> ArrayMesh:
	var tool := MeshDataTool.new()
	tool.create_from_surface(mesh, 0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(1)
	for face in tool.get_face_count():
		for k in 3:
			var p := tool.get_vertex(tool.get_face_vertex(face, k))
			var d := p.normalized()
			var lump := sin(5.0 * d.x + 1.3) * sin(4.0 * d.y + 0.7) * sin(5.0 * d.z + 2.1)
			st.add_vertex(p * (1.0 + LUMP * lump))
	st.generate_normals()
	return st.commit()


## Each step of profile cut in PROFILE_SUBDIVISIONS along a Catmull-Rom curve through its points
## (the ends kept): a few hand-placed rings become a round outline.
static func _soft(profile: Array[Vector2]) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var last := profile.size() - 1
	for i in last:
		var p0 := profile[maxi(i - 1, 0)]
		var p1 := profile[i]
		var p2 := profile[i + 1]
		var p3 := profile[mini(i + 2, last)]
		for k in PROFILE_SUBDIVISIONS:
			var t := float(k) / PROFILE_SUBDIVISIONS
			var point := 0.5 * ((2.0 * p1) + (p2 - p0) * t
				+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
				+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t)
			point.x = maxf(point.x, 0.0)
			result.append(point)
	result.append(profile[last])
	return result


## Gives node a dark outline (an overlay grown along its normals, seen from behind) unless the
## figure is a silhouette; returns node.
static func _outlined(r: float, silhouette: bool, node: MeshInstance3D) -> MeshInstance3D:
	if silhouette:
		return node
	return ToonLook.outlined(node, OUTLINE_WIDTH + OUTLINE_SHARE * r)


## A ball's side profile, bottom to top, RINGS + 1 rings.
static func _ball(radius: float) -> Array[Vector2]:
	var profile: Array[Vector2] = []
	for i in RINGS + 1:
		var angle := PI * i / RINGS
		profile.append(Vector2(radius * sin(angle), -radius * cos(angle)))
	return profile


## A drop: the bottom half of a ball, then narrowing to a tip 1.4 radii up.
static func _drop(r: float) -> Array[Vector2]:
	return [Vector2(0.0, -r), Vector2(0.5 * r, -0.866 * r), Vector2(0.866 * r, -0.5 * r),
		Vector2(r, 0.0), Vector2(0.8 * r, 0.55 * r), Vector2(0.45 * r, 0.95 * r),
		Vector2(0.0, 1.4 * r)]


## A slime: wide and almost flat at the bottom, lower on top.
static func _slime(r: float) -> Array[Vector2]:
	return [Vector2(0.0, -r), Vector2(0.8 * r, -0.95 * r), Vector2(r, -0.5 * r),
		Vector2(0.98 * r, 0.05 * r), Vector2(0.8 * r, 0.55 * r), Vector2(0.45 * r, 0.88 * r),
		Vector2(0.0, 0.95 * r)]


## A dome of radius and height over a flat underside (the seta's cap, the golem's moss).
static func _dome(radius: float, height: float) -> Array[Vector2]:
	return [Vector2(0.0, 0.0), Vector2(radius, 0.0), Vector2(0.9 * radius, 0.4 * height),
		Vector2(0.62 * radius, 0.8 * height), Vector2(0.0, height)]


## Two cones for ears (or horns) on top, base radius and height in radii, at ±x, leaning up and
## slightly in, each with its outline unless the figure is a silhouette.
static func _ears(root: Node3D, r: float, radius: float, height: float, x: float,
		lean: float, material: Material, silhouette: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var ear := _add(root, LowPoly.cone(radius * r, height * r, PART_SIDES), material,
			Vector3(side * x * r, 0.92 * r, 0.0), Vector3(0.0, 0.0, side * lean))
		_outlined(r, silhouette, ear)


## Two scalloped wings behind the head, each a thin slab (LowPoly.slab) with its outline: each
## rises from the upper shoulder to a tip up and out, with three scallops along its lower edge.
## WING_EDGE is the right wing's outline in radii (x out, y up), no point past 0.9 sideways
## (CreatureBody keeps the figure upright), so nothing pokes through the jar's wall.
static func _wings(root: Node3D, r: float, material: Material, silhouette: bool) -> void:
	for side: float in [-1.0, 1.0]:
		var wing := _add(root, _wing_mesh(side, r), material, Vector3(0.0, 0.0, -0.15 * r))
		_outlined(r, silhouette, wing)


## The slab of one wing (side -1 left, 1 right) of a figure of radius r.
static func _wing_mesh(side: float, r: float) -> ArrayMesh:
	return _cached("wing:%d:%.3f" % [int(side), r], func() -> ArrayMesh:
		var outline := PackedVector2Array()
		for corner: Vector2 in WING_EDGE:
			outline.append(Vector2(side * corner.x * r, corner.y * r))
		return LowPoly.slab(outline, WING_THICK * r))


## Two eyes on the front of a ball of radius r, at height y (times r), each with its shine.
static func _eyes(root: Node3D, r: float, y: float, silhouette: bool) -> void:
	for side: float in [-1.0, 1.0]:
		_add(root, LowPoly.sphere(0.14 * r, PART_SIDES), _paint(EYE_COLOR, silhouette),
			Vector3(side * 0.33 * r, y * r, 0.86 * r), Vector3.ZERO, Vector3(1.0, 1.15, 0.6))
		_add(root, LowPoly.sphere(0.05 * r, PART_SIDES), _paint(SHINE_COLOR, silhouette),
			Vector3(side * 0.33 * r + 0.04 * r, y * r + 0.06 * r, 0.95 * r))


static func _add(root: Node3D, mesh: Mesh, material: Material, at := Vector3.ZERO,
		degrees := Vector3.ZERO, scale := Vector3.ONE) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = at
	node.rotation_degrees = degrees
	node.scale = scale
	root.add_child(node)
	return node


## The lit material of color (cached), or the silhouette's.
static func _paint(color: Color, silhouette: bool) -> Material:
	if silhouette:
		return _material(UiTokens.color(&"creature-silhouette"), true)
	return _material(color, false)


static func _material(color: Color, flat: bool) -> Material:
	var key := "%s:%s" % [color.to_html(), flat]
	if not _materials.has(key):
		if flat:
			var plain := StandardMaterial3D.new()
			plain.albedo_color = color
			plain.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			_materials[key] = plain
		else:
			_materials[key] = ToonLook.material(color)
	return _materials[key]
