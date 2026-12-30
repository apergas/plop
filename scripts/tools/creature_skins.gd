extends SceneTree
## Makes the creatures' drawings, assets/creatures/<id>.webp, out of the painted originals of
## art_inbox/: each original is bent until it fills exactly the silhouette of the figure built in
## code (CreatureLooks), which CreatureArt then paints with it. So a new drawing never changes a
## creature's shape. Run it not headless (it draws the figures to know their silhouettes), then
## --import: ./tools/godot.cmd --path . --script res://scripts/tools/creature_skins.gd
## Excluded from the export (scripts/tools/*).
## How it bends one: along each ray from the middle of the body, the original's edge goes to the
## figure's edge, and the closer to the middle the less it moves, so the face stays as painted.
## The Seta goes by rows instead (its cap, then its stem). The wings, the ears and the horns are
## pieces of the original taken point by point to the figure's (PARTS). Points are in radii from
## the middle of the body, y up.

const Shot := preload("res://scripts/tools/creature_shot.gd")
const SOURCE := "res://art_inbox/%s.webp"
const OUT := "res://assets/creatures/%s.webp"
const SIDE := 768
const QUALITY := 0.92
const PIXELS := SIDE * CreatureArt.RADIUS
const RAYS := 720
const CLEAR := Color(0.0, 0.0, 0.0, 0.0)
## The round body in each original: its centre and its radius, as shares of its side.
const BODY := {"gota": Vector3(0.5006, 0.5797, 0.4033), "slime_verde": Vector3(0.5, 0.6031, 0.3849),
	"slime_azul": Vector3(0.5, 0.6075, 0.3785), "seta": Vector3(0.5, 0.4942, 0.4783),
	"murcielago": Vector3(0.4451, 0.5549, 0.4226), "lobo": Vector3(0.4464, 0.5433, 0.4167),
	"golem": Vector3(0.5026, 0.5720, 0.4126), "dragon": Vector3(0.4661, 0.5548, 0.4230),
	"alas/murcielago": Vector3(0.4990, 0.5664, 0.3145), "alas/lobo": Vector3(0.4980, 0.5664, 0.2832),
	"alas/dragon": Vector3(0.4980, 0.5488, 0.3369)}
## Nothing of the original farther than this is used: it leaves out the tails, the butterfly...
const REACH := {"gota": 1.2, "slime_verde": 1.12, "slime_azul": 1.12, "murcielago": 0.99,
	"lobo": 1.03, "golem": 1.04, "dragon": 0.99}
## The colour of each outline.
const LINE := {"gota": "#3f86a3", "slime_verde": "#1d6a26", "slime_azul": "#143a74",
	"seta": "#7a3a18", "murcielago": "#33194f", "lobo": "#23262b", "golem": "#2b2a1c",
	"dragon": "#5c0f12"}
## The pieces out of the body, on the right side (the left one is its mirror), the front one last:
## the original they come from, their points in the figure (empty: a wing, CreatureLooks.WING_EDGE)
## and the same points in the original.
const PARTS := {
	"murcielago": [["alas/murcielago", [], [Vector2(0.70, 0.66), Vector2(0.90, 1.00),
		Vector2(1.40, 0.46), Vector2(1.27, 0.49), Vector2(1.10, 0.33), Vector2(1.03, 0.42),
		Vector2(0.88, 0.42)]]],
	"dragon": [["alas/dragon", [], [Vector2(0.66, 0.78), Vector2(0.81, 1.15), Vector2(1.36, 1.00),
		Vector2(1.21, 0.94), Vector2(1.18, 0.73), Vector2(1.02, 0.72), Vector2(0.92, 0.60)]],
		["dragon", [Vector2(-0.03, 0.80), Vector2(0.36, 0.80), Vector2(0.13, 1.395)],
		[Vector2(0.40, 0.84), Vector2(0.65, 0.90), Vector2(0.565, 1.20)]]],
	"lobo": [["alas/lobo", [Vector2(0.13, 0.70), Vector2(0.68, 0.70), Vector2(0.36, 1.22)],
		[Vector2(0.30, 1.06), Vector2(0.84, 0.66), Vector2(0.72, 1.41)]]],
}
## The Gota's tip leans in the original: this many radians straighten it.
const TIP_LEAN := {"gota": -0.1}
## The widest line drawn, in radii.
const LINE_MAX := 0.075
## The Seta: where its cap ends in the figure and its top, the half width of the original's stem.
const BRIM := 0.13
const CAP_TOP := 1.07
## The original's brim: its height in the middle and how much lower its ends are.
const BRIM_MIDDLE := 0.02
const BRIM_DROP := 0.16
const STEM := 0.6
const STEM_COLOR := Color("#e9cfa4")
const STEM_SHADE := Color("#8a4a1c")

var _originals := {}
var _mask: Image
var _rows := {}
var _drawn_rows := {}


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	for level in range(1, Chain.MAX_LEVEL + 1):
		var data := Chain.data(level).duplicate() as CreatureData
		data.art = null
		_mask = await Shot.take(self, data, SIDE)
		_rows.clear()
		var path := OUT % data.id
		_skin(data).save_webp(ProjectSettings.globalize_path(path), true, QUALITY)
		print("Dibujo: %s" % path)
	quit()


func _skin(data: CreatureData) -> Image:
	var id := data.id
	var line := Color(LINE[id])
	var width := CreatureLooks.OUTLINE_SHARE + CreatureLooks.OUTLINE_WIDTH / data.radius
	var parts := _parts(id, width)
	var to := PackedFloat32Array()
	if parts.is_empty():
		to = _rays(_covered, 1.7, 1)
	else:
		to.resize(RAYS)
		to.fill(1.0 + width)
	var soft := 6 if not parts.is_empty() or id == "golem" else 14
	var from := _rays(func(p: Vector2) -> float: return _pixel(id, p).a, REACH.get(id, 1.7), soft)
	var result := Image.create_empty(SIDE, SIDE, false, Image.FORMAT_RGB8)
	for y in SIDE:
		for x in SIDE:
			var p := (Vector2(x + 0.5, y + 0.5) - CreatureArt.CENTRE * SIDE) / PIXELS
			p.y = -p.y
			var color := line
			if id == "seta":
				color = _seta(p, line)
			elif p.length() <= _at(to, p.angle()):
				color = _body(id, p, to, from, minf(width, LINE_MAX), line)
			else:
				var right := Vector2(absf(p.x), p.y)
				for part: Dictionary in parts:
					if Geometry2D.is_point_in_polygon(right, part.around):
						color = _part(right, part, line)
			result.set_pixel(x, y, color)
	return result


## The colour of a point of the body: the original's, brought along its ray, and the line at its
## edge.
func _body(id: String, p: Vector2, to: PackedFloat32Array, from: PackedFloat32Array, width: float,
		line: Color) -> Color:
	var r := p.length()
	var angle := p.angle()
	var edge := _at(to, angle)
	var off := angle_difference(PI / 2.0, angle)
	angle += TIP_LEAN.get(id, 0.0) * exp(-pow(off / 0.45, 2.0)) * smoothstep(0.2, 0.9, r / edge)
	var reach := _at(from, angle)
	var bent := r + (reach - edge) * pow(r / edge, 2.0 if reach > edge * 0.55 else 3.0)
	var color := _over(_pixel(id, Vector2.from_angle(angle) * bent), line)
	if id == "gota" and p.x > 0.0:
		# Its tip curls to the right: up there the right side and its rim are the left's mirror.
		var mirror := _body(id, Vector2(-p.x, p.y), to, from, width, line)
		var rim := smoothstep(0.35, 0.6, p.y) * smoothstep(0.82, 0.9, r / edge)
		color = color.lerp(mirror, maxf(rim, smoothstep(0.85, 1.0, p.y)))
	return color.lerp(line, smoothstep(edge - width * 1.15, edge - width * 0.55, r))


func _parts(id: String, width: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for part: Array in PARTS.get(id, []):
		var figure := PackedVector2Array(CreatureLooks.WING_EDGE if part[1].is_empty() else part[1])
		result.append({"id": part[0], "figure": figure, "original": PackedVector2Array(part[2]),
			"triangles": Geometry2D.triangulate_polygon(figure),
			"around": Geometry2D.offset_polygon(figure, width + 0.02)[0]})
	return result


## The colour of a point of a piece: each triangle of the figure's takes the original's; around
## them, the line.
func _part(p: Vector2, part: Dictionary, line: Color) -> Color:
	var triangles: PackedInt32Array = part.triangles
	for i in range(0, triangles.size(), 3):
		var a: Vector2 = part.figure[triangles[i]]
		var side := part.figure[triangles[i + 1]] - a as Vector2
		var other := part.figure[triangles[i + 2]] - a as Vector2
		var u := (p - a).cross(other) / side.cross(other)
		var v := side.cross(p - a) / side.cross(other)
		if u < 0.0 or v < 0.0 or u + v > 1.0:
			continue
		var b: Vector2 = part.original[triangles[i]]
		var at := b + (part.original[triangles[i + 1]] - b) * u \
			+ (part.original[triangles[i + 2]] - b) * v as Vector2
		return _over(_pixel(part.id, at), line)
	return line


## The Seta by rows: over BRIM the cap, its curved brim made level like the figure's; under it the
## stem, widened to the figure's ball.
func _seta(p: Vector2, line: Color) -> Color:
	var color: Color
	var side := signf(p.x)
	if p.y > BRIM:
		var up := (p.y - BRIM) / (CAP_TOP - BRIM)
		var rim := _drawn(lerpf(BRIM_MIDDLE - BRIM_DROP, 1.0, up))
		var x := absf(p.x) * minf(rim / _row(p.y), 1.0)
		var y := lerpf(BRIM_MIDDLE - BRIM_DROP * x * x, 1.0, up)
		color = _pixel("seta", Vector2(side * x, y))
	else:
		var low := minf((BRIM - p.y) / (BRIM + CAP_TOP), 1.0)
		var stem := _stem(lerpf(-0.05, -1.0, low))
		var t := minf(absf(p.x) / _row(p.y), 1.0)
		var x := minf(lerpf(0.95 * absf(p.x), stem * t, t * t), stem) * 0.9
		var y := lerpf(-0.07 - 0.3 * smoothstep(0.38, STEM, x), -0.97, low)
		color = _over(_pixel("seta", Vector2(side * x, y)), STEM_COLOR)
		color = color.lerp(STEM_SHADE, (1.0 - smoothstep(0.0, 0.16, BRIM - p.y)) * 0.45)
	color = _over(color, line).lerp(line, 1.0 - smoothstep(0.012, 0.03, absf(p.y - BRIM)))
	var inside := 1.0
	for i in 12:
		inside = minf(inside, _covered(p + Vector2.from_angle(TAU * i / 12.0) * 0.045))
	return line.lerp(color, inside)


## Half the width of the original's stem at y; under the cap, as wide as just below it.
func _stem(y: float) -> float:
	if y > -0.42:
		return STEM - 0.015
	return minf(_drawn(y), STEM)


## Half the width of the original Seta at y, kept for its whole row.
func _drawn(y: float) -> float:
	var key := roundi(y * PIXELS)
	if not _drawn_rows.has(key):
		_drawn_rows[key] = _wide(func(p: Vector2) -> float: return _pixel("seta", p).a, y)
	return _drawn_rows[key]


## Half the width of the figure at y, kept for its whole row.
func _row(y: float) -> float:
	var key := roundi(y * PIXELS)
	if not _rows.has(key):
		_rows[key] = _wide(_covered, y)
	return _rows[key]


func _wide(alpha: Callable, y: float) -> float:
	var x := 1.3
	while x > 0.05 and alpha.call(Vector2(x, y)) < 0.5 and alpha.call(Vector2(-x, y)) < 0.5:
		x -= 0.005
	return x


## How far each ray goes before leaving alpha for good, looking from reach inwards; each one the
## mean of its soft neighbours on each side.
func _rays(alpha: Callable, reach: float, soft: int) -> PackedFloat32Array:
	var raw := PackedFloat32Array()
	for i in RAYS:
		var way := Vector2.from_angle(TAU * i / RAYS)
		var r := reach
		while r > 0.3 and alpha.call(way * r) <= 0.5:
			r -= 0.002
		raw.append(r)
	var result := PackedFloat32Array()
	for i in RAYS:
		var sum := 0.0
		for k in range(-soft, soft + 1):
			sum += raw[posmod(i + k, RAYS)]
		result.append(sum / (2 * soft + 1))
	return result


func _at(rays: PackedFloat32Array, angle: float) -> float:
	var at := fposmod(angle / TAU, 1.0) * RAYS
	var i := int(at) % RAYS
	return lerpf(rays[i], rays[(i + 1) % RAYS], at - floorf(at))


func _covered(p: Vector2) -> float:
	var at := Vector2i(CreatureArt.CENTRE * SIDE + Vector2(p.x, -p.y) * PIXELS)
	return _mask.get_pixelv(at.clampi(0, SIDE - 1)).a


## The original's colour at p, between its pixels, its alpha multiplied in.
func _pixel(id: String, p: Vector2) -> Color:
	if not _originals.has(id):
		var image := Image.load_from_file(ProjectSettings.globalize_path(SOURCE % id))
		image.convert(Image.FORMAT_RGBA8)
		image.premultiply_alpha()
		_originals[id] = image
	var original: Image = _originals[id]
	var body: Vector3 = BODY[id]
	var side := original.get_width()
	var at := Vector2(body.x + p.x * body.z, body.y - p.y * body.z) * side - Vector2(0.5, 0.5)
	if minf(at.x, at.y) < 0.0 or maxf(at.x, at.y) >= side - 2:
		return CLEAR
	var i := Vector2i(at)
	var part := at - Vector2(i)
	var top := original.get_pixelv(i).lerp(original.get_pixel(i.x + 1, i.y), part.x)
	var low := original.get_pixel(i.x, i.y + 1).lerp(original.get_pixel(i.x + 1, i.y + 1), part.x)
	return top.lerp(low, part.y)


## A colour with its alpha multiplied in, over a solid one.
func _over(color: Color, under: Color) -> Color:
	var rest := 1.0 - color.a
	return Color(color.r + under.r * rest, color.g + under.g * rest, color.b + under.b * rest)
