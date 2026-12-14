class_name ToonLook extends RefCounted
## Constructor: static; makes the cartoon materials the creatures (CreatureLooks) and the room's
## things (RoomBuilder) are drawn with, and keeps no state but their cache: a toon material (two
## tones, lit or in shade, a soft highlight and a rim of light at the edge, lit by one fixed light
## up on the left, so it reads the same in every world) and a dark outline put on a mesh as its
## overlay (the mesh grown along its normals and seen from behind).
## The outline's colour is the token creature-outline.

const LIGHT_DIR := Vector3(-0.45, 0.65, 0.6)
const TOON_SHADER := """
shader_type spatial;
render_mode unshaded;
uniform vec4 albedo : source_color;
uniform vec3 light_dir;
uniform vec3 shade = vec3(0.66, 0.62, 0.8);
uniform float highlight = 0.1;
uniform float rim = 0.22;
void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 l = normalize((VIEW_MATRIX * vec4(normalize(light_dir), 0.0)).xyz);
	float d = dot(n, l);
	float lit = smoothstep(-0.04, 0.1, d);
	vec3 color = mix(albedo.rgb * shade, albedo.rgb, lit);
	color += albedo.rgb * smoothstep(0.62, 0.72, d) * highlight;
	float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 3.0);
	color += vec3(rim) * edge * lit;
	ALBEDO = color;
}
"""
const OUTLINE_SHADER := """
shader_type spatial;
render_mode unshaded, cull_front;
uniform vec4 color : source_color;
uniform float width = 0.03;
void vertex() {
	VERTEX += NORMAL * width;
}
void fragment() {
	ALBEDO = color.rgb;
}
"""

static var _materials := {}
static var _toon: Shader
static var _outline: Shader


## The toon material of color (cached); rim scales the light at its edge (0 for none).
static func material(color: Color, rim := 0.22) -> ShaderMaterial:
	var key := "toon:%s:%.2f" % [color.to_html(), rim]
	if not _materials.has(key):
		if _toon == null:
			_toon = Shader.new()
			_toon.code = TOON_SHADER
		var result := ShaderMaterial.new()
		result.shader = _toon
		result.set_shader_parameter("albedo", color)
		result.set_shader_parameter("light_dir", LIGHT_DIR)
		result.set_shader_parameter("rim", rim)
		_materials[key] = result
	return _materials[key]


## Gives node a dark outline width metres wide; returns node.
static func outlined(node: MeshInstance3D, width: float) -> MeshInstance3D:
	var key := "outline:%.3f" % width
	if not _materials.has(key):
		if _outline == null:
			_outline = Shader.new()
			_outline.code = OUTLINE_SHADER
		var result := ShaderMaterial.new()
		result.shader = _outline
		result.set_shader_parameter("color", UiTokens.color(&"creature-outline"))
		result.set_shader_parameter("width", width)
		_materials[key] = result
	node.material_overlay = _materials[key]
	return node
