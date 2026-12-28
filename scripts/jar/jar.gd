class_name Jar extends Node3D
## Node: the jar of one round and its creatures as physics bodies (CreatureBody). It only reports
## what happens (released: the finger let the waiting creature go; merge_found: two equal creatures
## touch; bumped: a creature knocked, already thinned by Impact.ClackGate on the Jar's own clock;
## vanished: two of the last level burst at the top of their flight) and plays back what Game tells
## it (drop, show_waiting, merge, vanish (the Dragones' flight, FusionFx.epic()), break_creature
## (Romper), show_magnet and pull_pairs (the Imán), use_ability (a creature just made), and
## rebuild() for a kept round; snapshot() gives its creatures to RoundSnapshot; creature_at() finds
## the one under a point). Built by JarBuilder, with its backdrop and camera; its pieces are
## DropAim, MergeWatcher, DangerLine and FusionFx. Game creates a new one for every round and calls
## step() every physics frame: no piece runs its own _physics_process.

signal released(x: float)
signal merge_found(a: CreatureBody, b: CreatureBody)
signal bumped(level: int, volume_db: float)
signal vanished(top: Vector3)

var camera: Camera3D
var _bodies: Array[CreatureBody] = []
var _aim: DropAim
var _watcher: MergeWatcher
var _danger: DangerLine
var _fx: FusionFx
## The Jar's clock (step()): the clacks' limiter reads it, so it stops with the pause.
var _clock := 0.0
var _gate := Impact.ClackGate.new()


func _ready() -> void:
	JarBuilder.backdrop(self)
	JarBuilder.jar(self)
	camera = JarBuilder.camera(self)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_aim = DropAim.new()
	_aim.setup(camera)
	_aim.released.connect(released.emit)
	add_child(_aim)
	_watcher = MergeWatcher.new()
	_watcher.touched.connect(merge_found.emit)
	add_child(_watcher)
	_danger = DangerLine.new()
	add_child(_danger)
	_fx = FusionFx.new()
	add_child(_fx)


func step(delta: float) -> void:
	_clock += delta
	for body in _bodies:
		body.step(delta)
	_aim.step(delta)
	_watcher.step(_bodies)
	_danger.step(delta)


## The waiting creature falls from the top at x (kept inside the jar).
func drop(data: CreatureData, x: float) -> CreatureBody:
	_aim.hide_waiting()
	return _spawn(data, Vector3(JarSpec.clamp_x(x, data.radius), JarSpec.WAIT_Y, 0.0))


## a and b go; data's creature appears between them, with the mean of their speeds, and grows
## into its place.
func merge(a: CreatureBody, b: CreatureBody, data: CreatureData) -> CreatureBody:
	var at := (a.position + b.position) / 2.0
	var velocity := (a.linear_velocity + b.linear_velocity) / 2.0
	_remove(a)
	_remove(b)
	var body := _spawn(data, at)
	body.linear_velocity = velocity
	body.grow()
	_fx.pop(body.figure)
	_fx.burst(at, data.color)
	return body


## Two of the last level vanish: out of the physics at once (a round kept now is right), while
## their figures meet, fly up in fire and burst (FusionFx.epic()); there value rises (the
## «+500»), the screen shakes if shake, and vanished(top) is reported.
func vanish(a: CreatureBody, b: CreatureBody, value: int, shake: bool) -> void:
	var at := (a.position + b.position) / 2.0
	var radius := a.data.radius
	var colors: Array[Color] = [a.data.color, a.data.accent]
	var figures: Array[Node3D] = [_take_figure(a), _take_figure(b)]
	_remove(a)
	_remove(b)
	_fx.epic(figures, at, radius, colors, _on_soared.bind(value, shake))


## The points a merge won, rising over at.
func show_points(at: Vector3, value: int) -> void:
	_fx.points(at, value)


func show_waiting(data: CreatureData) -> void:
	_aim.show_waiting(data)


## The creatures in the jar (read only: the autoplay and Danger look at them).
func creatures() -> Array[CreatureBody]:
	return _bodies


## The highest top of the creatures that have been at least min_age in the jar; -INF for none.
func highest_top(min_age: float) -> float:
	var top := -INF
	for body in _bodies:
		if body.age >= min_age:
			top = maxf(top, body.top())
	return top


## fraction of Danger.LOSE_TIME gone (0: calm).
func show_danger(fraction: float) -> void:
	_danger.set_alert(fraction)


## The round is lost: the danger line stays red.
func show_lost() -> void:
	_danger.set_lost()


## The round is lost: every creature stops where it is and nothing more can be dropped.
func freeze_all() -> void:
	_aim.enabled = false
	_aim.hide_waiting()
	for body in _bodies:
		body.freeze = true


## Each creature as RoundSnapshot.creature(); the ones taken by a merge are about to go and are
## left out.
func snapshot() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for body in _bodies:
		if body.merged:
			continue
		list.append(RoundSnapshot.creature(body.data.level,
			Vector2(body.position.x, body.position.y), body.rotation.z,
			Vector2(body.linear_velocity.x, body.linear_velocity.y), body.angular_velocity.z,
			body.age))
	return list


## The creatures in the jar (those a merge took may still be in it, marked merged), for the QA
## bridge to read; never changed by the caller.
func bodies() -> Array[CreatureBody]:
	return _bodies


## The creatures of a kept round (RoundSnapshot.creatures_of()) back where they were, turned and
## moving as they were.
func rebuild(creatures: Array[Dictionary]) -> void:
	for item in creatures:
		var at: Vector2 = item.at
		var velocity: Vector2 = item.velocity
		var body := _spawn(Chain.data(item.level), Vector3(at.x, at.y, 0.0))
		body.rotation.z = item.angle
		body.linear_velocity = Vector3(velocity.x, velocity.y, 0.0)
		body.angular_velocity = Vector3(0.0, 0.0, item.spin)
		body.age = item.age


## The waiting creature's x (kept with a round) and putting it back.
func aim_x() -> float:
	return _aim.x


func set_aim_x(value: float) -> void:
	_aim.set_x(value)


## The world point (in the jar's plane) under a point of the screen: the camera is orthographic
## and head on.
func world_point(screen: Vector2) -> Vector2:
	var origin := camera.project_ray_origin(screen)
	return Vector2(origin.x, origin.y)


## The point of the screen over a point of the jar, in the canvas units the HUD and the touches
## use (the inverse of world_point()).
func screen_point(world: Vector3) -> Vector2:
	return camera.unproject_position(world)


## The creature under point (PowerUps.hit()), or null; the ones taken by a merge don't count. A
## creature is where its body is (its figure only stays upright while the body rolls).
func creature_at(point: Vector2) -> CreatureBody:
	var free := _unmerged()
	var radii: Array[float] = []
	for body in free:
		radii.append(body.data.radius)
	var index := PowerUps.hit(point, _centres(free), radii)
	return free[index] if index >= 0 else null


## Romper: body goes at once, in a big burst of its colour.
func break_creature(body: CreatureBody) -> void:
	var at := body.position
	var color := body.data.color
	_remove(body)
	_fx.burst(at, color, FusionFx.FLASH, FusionFx.FLASH_SPEED)


## The ability (Abilities) of body, just made by a merge, with its ring: the spores break the small
## ones around it, the flap and the howl push the ones near it. Returns how many it touched. The
## ones another merge has taken are left alone.
func use_ability(body: CreatureBody) -> int:
	var level := body.data.level
	var kind := Abilities.kind_of(level)
	if kind == Abilities.Kind.NONE:
		return 0
	_fx.wave(body.position, Abilities.reach(level), body.data.color, kind == Abilities.Kind.HOWL)
	var others := _unmerged()
	others.erase(body)
	var at := Vector2(body.position.x, body.position.y)
	if kind == Abilities.Kind.SPORES:
		var broken := Abilities.broken(level, at, _centres(others), _levels(others))
		for index in broken:
			_fx.burst(others[index].position, others[index].data.color)
			_remove(others[index])
		return broken.size()
	var pushes := Abilities.pushes(level, at, _centres(others))
	var touched := 0
	for i in others.size():
		if pushes[i] == Vector2.ZERO:
			continue
		others[i].sleeping = false
		others[i].linear_velocity += Vector3(pushes[i].x, pushes[i].y, 0.0)
		touched += 1
	return touched


## The Imán starts: its ring opens from the middle of the jar.
func show_magnet() -> void:
	_fx.wave(Vector3(0.0, JarSpec.HEIGHT / 2.0, 0.0), JarSpec.WIDTH / 2.0,
		UiTokens.color(&"magnet-wave"))


## The Imán working, one physics frame: each creature is pulled to the nearest of its level
## (Magnet). GameHelps calls it before the physics step.
func pull_pairs() -> void:
	var free := _unmerged()
	var pulls := Magnet.accelerations(_centres(free), _levels(free))
	for i in free.size():
		if pulls[i] == Vector2.ZERO:
			continue
		free[i].sleeping = false
		free[i].apply_central_force(Vector3(pulls[i].x, pulls[i].y, 0.0) * free[i].mass)


## The level of each creature in the jar; the ones taken by a merge don't count.
func levels() -> Array[int]:
	return _levels(_unmerged())


func _unmerged() -> Array[CreatureBody]:
	return _bodies.filter(func(body: CreatureBody) -> bool: return not body.merged)


static func _centres(list: Array[CreatureBody]) -> Array[Vector2]:
	var centres: Array[Vector2] = []
	for body in list:
		centres.append(Vector2(body.position.x, body.position.y))
	return centres


static func _levels(list: Array[CreatureBody]) -> Array[int]:
	var found: Array[int] = []
	for body in list:
		found.append(body.data.level)
	return found


func _fit() -> void:
	JarBuilder.fit_camera(camera)


func _spawn(data: CreatureData, at: Vector3) -> CreatureBody:
	var body := CreatureBody.new(data)
	body.position = at
	body.bumped.connect(_on_bumped)
	add_child(body)
	_bodies.append(body)
	return body


## A creature knocked: its clack, unless the gate holds it back.
func _on_bumped(body: CreatureBody, strength: float) -> void:
	if _gate.allow(_clock, body.get_instance_id()):
		bumped.emit(body.data.level, Impact.volume_db(strength))


## Out of the physics space at once (the frame may still have physics steps to run). Marked
## merged (out of play) first: the bodies it touched still list it until the next physics step, and
## the MergeWatcher must not pair it in this frame (a Romper tap is followed by this frame's
## step()).
func _remove(body: CreatureBody) -> void:
	body.merged = true
	_bodies.erase(body)
	remove_child(body)
	body.queue_free()


## body's figure, moved to the FusionFx where body is, upright and at its own size.
func _take_figure(body: CreatureBody) -> Node3D:
	var figure := body.figure
	body.remove_child(figure)
	_fx.add_child(figure)
	figure.position = body.position
	figure.rotation = Vector3.ZERO
	figure.scale = Vector3.ONE
	return figure


func _on_soared(top: Vector3, value: int, shake: bool) -> void:
	_fx.points(top, value)
	if shake:
		_fx.shake(camera)
	vanished.emit(top)
