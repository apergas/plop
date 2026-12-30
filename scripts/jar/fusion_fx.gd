class_name FusionFx extends Node3D
## Node, a piece of Jar: what a merge looks like. pop() gives the new creature its little jump (its
## figure from POP_FROM to POP_OVER to full size in POP_TIME; its collider grows on its own,
## CreatureBody.grow()), burst() throws particles of its colour, flash() is the bigger burst and
## glow of the two biggest vanishing, epic() their flight up in fire before it, shake() the screen's
## tremble, wave() the ring of a power, and points() shows the points won, rising and fading. All in
## front of the creatures; each effect frees itself (and stops while the tree is paused).

const POP_FROM := 0.6
const POP_OVER := 1.1
const POP_TIME := 0.2
const BURST := 14
const BURST_SPEED := 3.0
const FLASH := 40
const FLASH_SPEED := 6.0
const FLASH_TIME := 0.3
const FLASH_GROWTH := 1.6
const PARTICLE_LIFE := 0.5
const PARTICLE_SIZE := 0.07
const PARTICLE_GRAVITY := Vector3(0.0, -6.0, 0.0)
const RISE := 0.8
const RISE_TIME := 0.8
## The Label3D's metres per font pixel: title-m about as big as the HUD's text (UI_SCALE included).
const LABEL_PIXEL := 0.013
## The Dragones' flight: they meet in GATHER_TIME, rise RISE_UP in FLY_TIME with a trail of TRAIL
## particles of each colour, TRAIL_SPEED fast, TRAIL_SPREAD degrees wide.
const GATHER_TIME := 0.25
const RISE_UP := 3.0
const FLY_TIME := 0.6
const TRAIL := 24
const TRAIL_SPEED := 2.0
const TRAIL_SPREAD := 25.0
## The shake: SHAKE_STEPS jumps of up to SHAKE metres, fading, in SHAKE_TIME.
const SHAKE := 0.15
const SHAKE_STEPS := 8
const SHAKE_TIME := 0.4
## A power's ring: WAVE_RIM of its radius thick, from WAVE_FROM of its reach to the whole of it in
## WAVE_TIME. A dark edge (its colour, WAVE_DARK darker) sticks out WAVE_EDGE on each side, so it
## stands out over the wood and over any creature. Whole until WAVE_FADE of the time is left.
const WAVE_RIM := 0.08
const WAVE_EDGE := 0.025
const WAVE_DARK := 0.75
const WAVE_FROM := 0.15
const WAVE_TIME := 0.4
const WAVE_FADE := 0.35


func pop(figure: Node3D) -> void:
	figure.scale = Vector3.ONE * POP_FROM
	var tween := figure.create_tween()
	tween.tween_property(figure, "scale", Vector3.ONE * POP_OVER, POP_TIME * 0.6)
	tween.tween_property(figure, "scale", Vector3.ONE, POP_TIME * 0.4)


func burst(at: Vector3, color: Color, amount := BURST, speed := BURST_SPEED) -> void:
	var particles := _particles(amount, color)
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector3.UP
	particles.spread = 180.0
	particles.initial_velocity_min = speed * 0.5
	particles.initial_velocity_max = speed
	particles.gravity = PARTICLE_GRAVITY
	particles.position = Vector3(at.x, at.y, JarBuilder.FRONT_Z)
	add_child(particles)
	particles.emitting = true
	get_tree().create_timer(PARTICLE_LIFE + 0.2, false).timeout.connect(particles.queue_free)


## Round unlit particles of color, PARTICLE_LIFE long, not yet in the tree.
func _particles(amount: int, color: Color) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = amount
	particles.lifetime = PARTICLE_LIFE
	particles.flatness = 0.0
	particles.scale_amount_min = 0.6
	particles.scale_amount_max = 1.2
	particles.color = color
	var mesh := LowPoly.sphere(PARTICLE_SIZE)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	mesh.material = material
	particles.mesh = mesh
	return particles


## Two of the last level (radius) vanish at at: a big burst in the accent and a glow that grows
## and fades.
func flash(at: Vector3, radius: float) -> void:
	burst(at, UiTokens.color(&"text-accent"), FLASH, FLASH_SPEED)
	var glow := MeshInstance3D.new()
	glow.mesh = LowPoly.sphere(radius)
	var material := JarBuilder.unshaded(UiTokens.color(&"text-primary"))
	glow.material_override = material
	glow.position = Vector3(at.x, at.y, JarBuilder.FRONT_Z - radius)
	add_child(glow)
	var tween := glow.create_tween().set_parallel()
	tween.tween_property(glow, "scale", Vector3.ONE * FLASH_GROWTH, FLASH_TIME)
	tween.tween_property(material, "albedo_color:a", 0.0, FLASH_TIME)
	tween.chain().tween_callback(glow.queue_free)


## Two of the last level (radius) vanish in style. Their figures, already out of their bodies and
## children of this piece, meet at at (in front of the other creatures), fly RISE_UP higher
## leaving a trail of colors, then burst there (flash()) and go; done.call(top) then, with the
## top point in the jar's plane.
func epic(figures: Array[Node3D], at: Vector3, radius: float, colors: Array[Color],
		done: Callable) -> void:
	var meet := Vector3(at.x, at.y, JarBuilder.FRONT_Z - radius)
	var top := meet + Vector3.UP * RISE_UP
	var tween := create_tween().set_parallel()
	for figure in figures:
		tween.tween_property(figure, "position", meet, GATHER_TIME).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_callback(_take_off.bind(figures, colors, radius))
	for figure in figures:
		tween.tween_property(figure, "position", top, FLY_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(_burst_top.bind(figures, top, radius, done))


## The screen trembles SHAKE_TIME, softly and fading: camera's offsets, not its framing.
func shake(camera: Camera3D) -> void:
	var tween := create_tween()
	var step := SHAKE_TIME / (SHAKE_STEPS + 1)
	for i in SHAKE_STEPS:
		var push := Vector2.from_angle(randf() * TAU) * SHAKE * (1.0 - float(i) / SHAKE_STEPS)
		tween.tween_property(camera, "h_offset", push.x, step)
		tween.parallel().tween_property(camera, "v_offset", push.y, step)
	tween.tween_property(camera, "h_offset", 0.0, step)
	tween.parallel().tween_property(camera, "v_offset", 0.0, step)


## A power's ring around at, up to reach metres, in color, opening.
func wave(at: Vector3, reach: float, color: Color) -> void:
	var ring := _ring(1.0, 1.0 - WAVE_RIM, color)
	var edge := _ring(1.0 + WAVE_EDGE, 1.0 - WAVE_RIM - WAVE_EDGE, color.darkened(WAVE_DARK))
	(ring.material_override as StandardMaterial3D).render_priority = 1
	ring.add_child(edge)
	# The torus lies flat: it stands up to face the camera.
	ring.rotation.x = PI / 2.0
	ring.position = Vector3(at.x, at.y, JarBuilder.FRONT_Z)
	var small := Vector3.ONE * reach * WAVE_FROM
	var whole := Vector3.ONE * reach
	ring.scale = small
	add_child(ring)
	var tween := ring.create_tween().set_parallel()
	tween.tween_property(ring, "scale", whole, WAVE_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for part: MeshInstance3D in [ring, edge]:
		tween.tween_property(part.material_override, "albedo_color:a", 0.0, WAVE_TIME * WAVE_FADE) \
			.set_delay(WAVE_TIME * (1.0 - WAVE_FADE))
	tween.chain().tween_callback(ring.queue_free)


## A flat ring of radius outer with a hole of radius inner, for wave().
func _ring(outer: float, inner: float, color: Color) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.outer_radius = outer
	torus.inner_radius = inner
	var ring := MeshInstance3D.new()
	ring.mesh = torus
	ring.material_override = JarBuilder.unshaded(color)
	return ring


## Each figure gets a trail of each colour, falling behind it as it rises.
func _take_off(figures: Array[Node3D], colors: Array[Color], radius: float) -> void:
	for figure in figures:
		for color in colors:
			var trail := _particles(TRAIL, color)
			trail.local_coords = false
			trail.direction = Vector3.DOWN
			trail.spread = TRAIL_SPREAD
			trail.initial_velocity_min = TRAIL_SPEED * 0.5
			trail.initial_velocity_max = TRAIL_SPEED
			trail.gravity = Vector3.ZERO
			trail.position = Vector3.DOWN * radius * 0.6
			figure.add_child(trail)
			trail.emitting = true


func _burst_top(figures: Array[Node3D], top: Vector3, radius: float, done: Callable) -> void:
	for figure in figures:
		figure.queue_free()
	flash(top, radius)
	done.call(Vector3(top.x, top.y, 0.0))


## "+30" over at, rising RISE in RISE_TIME and fading.
func points(at: Vector3, value: int) -> void:
	var label := Label3D.new()
	label.text = "+%d" % value
	UiTheme.style_3d(label, &"title-m", &"text-accent", UiTokens.OUTLINE_M)
	label.pixel_size = LABEL_PIXEL
	label.no_depth_test = true
	label.position = Vector3(at.x, at.y, JarBuilder.FRONT_Z + 0.1)
	add_child(label)
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", at.y + RISE, RISE_TIME)
	tween.tween_property(label, "modulate:a", 0.0, RISE_TIME).set_ease(Tween.EASE_IN)
	tween.tween_property(label, "outline_modulate:a", 0.0, RISE_TIME).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(label.queue_free)
