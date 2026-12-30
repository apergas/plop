class_name CreatureArt extends RefCounted
## Constructor: static; paints a creature's figure (CreatureLooks) with its drawing
## (CreatureData.art), and keeps no state but its cache of materials. The figure stays the one built
## in code, with its shape, its outline and its depth: the drawing is laid over it from the front,
## unshaded, so only its colours change, never its silhouette nor what it covers. The parts without
## an outline (the eyes, the cheeks, the snout...) are taken out: the drawing has its own face.
## The drawing is a square with no transparency, its rim past the silhouette in the creature's
## line colour, made by scripts/tools/creature_skins.gd to fit the figure exactly: CENTRE is where
## the middle of the body sits in it and RADIUS how big the body's radius is, both as shares of
## its side, the same for every creature.

const CENTRE := Vector2(0.5, 0.599)
const RADIUS := 0.3125
const SHADER := """
shader_type spatial;
render_mode unshaded, %s;
uniform sampler2D art : source_color, filter_linear_mipmap;
uniform mat4 to_figure;
uniform vec2 centre;
uniform float share;
uniform float width = 0.0;
varying vec2 place;
void vertex() {
	VERTEX += NORMAL * width;
	vec3 at = (to_figure * vec4(VERTEX, 1.0)).xyz;
	place = centre + vec2(at.x, -at.y) * share;
}
void fragment() {
	ALBEDO = texture(art, place).rgb;
}
"""

static var _shaders := {}
static var _materials := {}


## Paints figure (of radius metres) with art; returns figure.
static func paint(figure: Node3D, art: Texture2D, radius: float) -> Node3D:
	for part: MeshInstance3D in figure.get_children():
		var outline := part.material_overlay as ShaderMaterial
		if outline == null:
			figure.remove_child(part)
			part.free()
			continue
		var width: float = outline.get_shader_parameter("width")
		part.material_override = _material(art, part.transform, radius, 0.0)
		part.material_overlay = _material(art, part.transform, radius, width)
	return figure


## The drawing laid over a part placed at place in its figure; with width, over its outline.
static func _material(art: Texture2D, place: Transform3D, radius: float,
		width: float) -> ShaderMaterial:
	var key := "%s:%s:%.3f:%.3f" % [art.resource_path, place, radius, width]
	if not _materials.has(key):
		var material := ShaderMaterial.new()
		material.shader = _shader("cull_front" if width > 0.0 else "cull_back")
		material.set_shader_parameter("art", art)
		material.set_shader_parameter("to_figure", place)
		material.set_shader_parameter("centre", CENTRE)
		material.set_shader_parameter("share", RADIUS / radius)
		material.set_shader_parameter("width", width)
		_materials[key] = material
	return _materials[key]


static func _shader(cull: String) -> Shader:
	if not _shaders.has(cull):
		var shader := Shader.new()
		shader.code = SHADER % cull
		_shaders[cull] = shader
	return _shaders[cull]
