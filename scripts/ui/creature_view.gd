class_name CreatureView extends SubViewportContainer
## Node: one creature drawn in its own little 3D world, for the interface: the HUD's «Siguiente»
## and the album's cards. Orthographic and head on over a transparent background; the figure
## carries its own fixed light (ToonLook), and the world's JarBuilder.light() stays though it
## lights nothing of it. With spin it sways slowly around its vertical axis (it is a flat
## drawing: a whole turn would show it edge on). A silhouette is unlit, in creature-silhouette
## (CreatureLooks).

## The sway: how far to each side, in radians, and how fast.
const SWAY := 0.45
const SWAY_SPEED := 1.6
## The camera shows this many radii: room for the ears, the wings and the horns.
const FRAME := 3.6
## The camera looks a little above the centre (the Gota's tip, the ears).
const LOOK_UP := 0.1

var spin := false:
	set(value):
		spin = value
		set_process(spin)
var _view: SubViewport
var _camera: Camera3D
var _model: Node3D
var _time := 0.0


func _init(side: int) -> void:
	stretch = true
	custom_minimum_size = Vector2(side, side)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_view)
	JarBuilder.light(_view, true)
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.keep_aspect = Camera3D.KEEP_HEIGHT
	_camera.position = Vector3(0.0, 0.0, 10.0)
	_view.add_child(_camera)
	_camera.current = true


## Godot turns _process on by itself when the node is ready, so only now can it be turned off.
func _ready() -> void:
	set_process(spin)


func _process(delta: float) -> void:
	_time += delta
	if _model:
		_model.rotation.y = SWAY * sin(_time * SWAY_SPEED)


func show_creature(data: CreatureData, silhouette := false) -> void:
	if _model:
		_model.queue_free()
	_model = CreatureLooks.build(data, silhouette)
	_view.add_child(_model)
	_camera.size = data.radius * FRAME
	_camera.position.y = data.radius * LOOK_UP
