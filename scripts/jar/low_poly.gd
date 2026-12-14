class_name LowPoly extends RefCounted
## Constructor: static; builds simple meshes for its caller and keeps no state. A blob is a lathe
## of rings taken from a side profile: smooth (shared normals, the rings aligned), it is a round
## body (the creatures' bodies, the seta's cap, the golem's moss); faceted (one normal per face,
## every other ring turned half a segment), a cut gem. The primitives (sphere, cone, cylinder)
## are the creatures' eyes, ears and horns and the room's moon and lid; rounded_box is a block
## with rounded edges (the room's wood and books, the jar's frame). First copied from
## Villaclaro's scripts/battle/low_poly.gd.


## Lathe of profile (x = radius, y = height, bottom to top) around +Y with segments sides and
## flat normals; smooth shares the normals instead and keeps the rings aligned (a round body).
static func blob(profile: Array[Vector2], segments: int, smooth := false) -> ArrayMesh:
	var rings: Array[PackedVector3Array] = []
	for i in profile.size():
		var ring := PackedVector3Array()
		var offset := 0.0 if smooth else 0.5 * (i % 2)
		for s in segments:
			var angle := TAU * (s + offset) / segments
			ring.append(Vector3(sin(angle) * profile[i].x, profile[i].y,
				cos(angle) * profile[i].x))
		rings.append(ring)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Smooth group 0xFFFFFFFF: no vertex is shared, every face keeps its own normal.
	st.set_smooth_group(1 if smooth else 0xFFFFFFFF)
	for i in rings.size() - 1:
		var lo := rings[i]
		var hi := rings[i + 1]
		for s in segments:
			var n := (s + 1) % segments
			_triangle(st, lo[s], hi[s], lo[n])
			_triangle(st, lo[n], hi[s], hi[n])
	st.generate_normals()
	return st.commit()


## A sphere of radius with sides sides and half as many rings.
static func sphere(radius: float, sides := 10) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = sides
	mesh.rings = sides / 2
	return mesh


## A cylinder of radius and height with sides sides, centred on its middle.
static func cylinder(radius: float, height: float, sides := 8) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	return mesh


## A cone pointing up +Y: a cylinder whose top radius is 0.
static func cone(radius: float, height: float, sides := 8) -> CylinderMesh:
	var mesh := cylinder(radius, height, sides)
	mesh.top_radius = 0.0
	return mesh


## Skips triangles that collapse at the profile's tips (radius 0).
static func _triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	if a.is_equal_approx(b) or b.is_equal_approx(c) or a.is_equal_approx(c):
		return
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


## A box of size with its edges and corners rounded to radius (each curve cut in steps), smooth
## normals: a rounded block for the room's wood, books and the jar's frame.
static func rounded_box(size: Vector3, radius: float, steps := 4) -> ArrayMesh:
	var half := size / 2.0
	var r := minf(radius, minf(half.x, minf(half.y, half.z)) * 0.99)
	var inner := half - Vector3.ONE * r
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Each face: its normal axis, then the two axes it spans.
	for face: Vector3i in [Vector3i(0, 1, 2), Vector3i(1, 2, 0), Vector3i(2, 0, 1)]:
		for sign: float in [-1.0, 1.0]:
			var us := _band(half[face.y], r, steps)
			var vs := _band(half[face.z], r, steps)
			for i in us.size() - 1:
				for j in vs.size() - 1:
					var quad: Array[Vector3] = []
					for corner: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j),
							Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
						var p := Vector3.ZERO
						p[face.x] = sign * half[face.x]
						p[face.y] = us[corner.x]
						p[face.z] = vs[corner.y]
						quad.append(p)
					var out := Vector3.ZERO
					out[face.x] = sign
					_rounded_triangle(st, inner, r, out, quad[0], quad[1], quad[2])
					_rounded_triangle(st, inner, r, out, quad[0], quad[2], quad[3])
	return st.commit()


## The positions along one axis of a face: a band of steps at each end (where the edge curves)
## and nothing between them.
static func _band(half: float, r: float, steps: int) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	for k in steps + 1:
		result.append(-half + r * k / steps)
	for k in steps + 1:
		result.append(half - r + r * k / steps)
	return result


static func _rounded_triangle(st: SurfaceTool, inner: Vector3, r: float, out: Vector3,
		a: Vector3, b: Vector3, c: Vector3) -> void:
	var points: Array[Vector3] = []
	var normals: Array[Vector3] = []
	for p: Vector3 in [a, b, c]:
		var core := p.clamp(-inner, inner)
		var normal := (p - core).normalized()
		points.append(core + normal * r)
		normals.append(normal)
	# Godot draws clockwise faces as front faces.
	if (points[1] - points[0]).cross(points[2] - points[0]).dot(out) > 0.0:
		points.reverse()
		normals.reverse()
	for k in 3:
		st.set_normal(normals[k])
		st.add_vertex(points[k])


## A slab thick metres deep from outline (a polygon in the XY plane, either winding, may be
## concave), centred on z 0: flat front and back, sides that share their normals, so an outline
## grown along them runs round it unbroken. The creatures' wings.
static func slab(outline: PackedVector2Array, thick: float) -> ArrayMesh:
	var half := thick / 2.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Front and back: one flat normal each.
	st.set_smooth_group(0xFFFFFFFF)
	var triangles := Geometry2D.triangulate_polygon(outline)
	for face: float in [1.0, -1.0]:
		for i in range(0, triangles.size(), 3):
			var a := outline[triangles[i]]
			var b := outline[triangles[i + 1]]
			var c := outline[triangles[i + 2]]
			_facing(st, Vector3(a.x, a.y, face * half), Vector3(b.x, b.y, face * half),
				Vector3(c.x, c.y, face * half), Vector3(0.0, 0.0, face))
	# The sides: shared normals, each quad facing out of the polygon.
	st.set_smooth_group(1)
	for i in outline.size():
		var p := outline[i]
		var q := outline[(i + 1) % outline.size()]
		var side := Vector2((q - p).y, -(q - p).x).normalized()
		if Geometry2D.is_point_in_polygon((p + q) / 2.0 + side * 0.001, outline):
			side = -side
		var out := Vector3(side.x, side.y, 0.0)
		_facing(st, Vector3(p.x, p.y, half), Vector3(q.x, q.y, half), Vector3(q.x, q.y, -half), out)
		_facing(st, Vector3(p.x, p.y, half), Vector3(q.x, q.y, -half), Vector3(p.x, p.y, -half), out)
	st.generate_normals()
	return st.commit()


## Adds the triangle a, b, c wound so its front faces out.
static func _facing(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3) -> void:
	# Godot draws clockwise faces as front faces.
	if (b - a).cross(c - a).dot(out) > 0.0:
		var swap := b
		b = c
		c = swap
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
