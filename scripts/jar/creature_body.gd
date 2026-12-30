class_name CreatureBody extends RigidBody3D
## Node: one creature in the jar, a RigidBody3D with a sphere of its radius and its figure
## (CreatureLooks). Locked on the Z axis (depth) and turning only around it, so it rolls without
## leaving the plane; mass, friction, bounce and damping are JarSpec's. It reports its contacts
## (contact monitor) for MergeWatcher. Its figure never rolls with it: _process keeps it upright,
## so the faces and the wings always read the same way up. age counts the seconds it has been in
## the jar and last_velocity is its speed before this physics step (both kept by step(), which
## Jar.step() calls before the physics step); merged marks it taken by a merge (it is about to go).
## A knock (body_entered) squashes its figure (Impact: only the figure, the collider stays a
## sphere) and springs back; of two creatures knocking, the one with the lower instance id reports
## it (bumped), so the Jar clacks once. Younger than JarSpec.GROW_TIME it does not squash: it is
## still growing out of a merge.

signal bumped(body: CreatureBody, strength: float)

const MAX_CONTACTS := 8

var data: CreatureData
var age := 0.0
var merged := false
var figure: Node3D
var last_velocity := Vector2.ZERO
var _squash: Tween
var _sphere: SphereShape3D


func _init(creature: CreatureData) -> void:
	data = creature
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	mass = JarSpec.mass(data.radius)
	angular_damp = JarSpec.ANGULAR_DAMP
	physics_material_override = JarBuilder.physics_material()
	continuous_cd = true
	contact_monitor = true
	max_contacts_reported = MAX_CONTACTS
	_sphere = SphereShape3D.new()
	_sphere.radius = data.radius
	var shape := CollisionShape3D.new()
	shape.shape = _sphere
	add_child(shape)
	figure = CreatureLooks.build(data)
	add_child(figure)
	body_entered.connect(_on_body_entered)


func _process(_delta: float) -> void:
	figure.global_rotation = Vector3.ZERO


## Every physics frame, before the physics step (Jar.step()): its age and its speed before any
## knock of this step.
func step(delta: float) -> void:
	age += delta
	last_velocity = Vector2(linear_velocity.x, linear_velocity.y)


func _on_body_entered(other: Node) -> void:
	if merged or age < JarSpec.GROW_TIME:
		return
	var mate := other as CreatureBody
	var knock := last_velocity - (mate.last_velocity if mate else Vector2.ZERO)
	var strength := Impact.strength(knock)
	if strength <= 0.0:
		return
	_squash_figure(Impact.squash(knock))
	if mate == null or get_instance_id() < mate.get_instance_id():
		bumped.emit(self, strength)


## The figure at scale, held there for Impact.SQUASH_HOLD, then springing back to its own size
## with a small overshoot, all in Impact.SQUASH_TIME.
func _squash_figure(scale_now: Vector3) -> void:
	if _squash:
		_squash.kill()
	figure.scale = scale_now
	_squash = create_tween()
	_squash.tween_interval(Impact.SQUASH_HOLD)
	_squash.tween_property(figure, "scale", Vector3.ONE, Impact.SQUASH_TIME - Impact.SQUASH_HOLD) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The height of its top: what Danger compares with the line.
func top() -> float:
	return position.y + data.radius


## A creature just made by a merge grows into its place: its collider from JarSpec.GROW_FROM
## times its radius to the whole of it in JarSpec.GROW_TIME, so it pushes its neighbours aside
## instead of kicking them. Its figure is always as big as its collider: it never covers them.
func grow() -> void:
	_grow_to(JarSpec.GROW_FROM)
	create_tween().tween_method(_grow_to, JarSpec.GROW_FROM, 1.0, JarSpec.GROW_TIME)


func _grow_to(share: float) -> void:
	_sphere.radius = data.radius * share
	figure.scale = Vector3.ONE * share
