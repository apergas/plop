class_name GameHelps extends Node
## Node, a piece of Game: the helps of the round (PowerUps decides, this plays it). Cambiar
## (swap_waiting()) swaps the waiting creature with «Siguiente»: its figure on top is replaced only
## if one is shown; in the wait after a drop, the next one to appear is the swapped one. Romper
## (toggle_break()) pauses the tree while its BreakPicker takes the tap, then break_creature(). The
## Imán (use_magnet()) pulls the pairs together for Magnet.TIME seconds, counted by step().
## earn() gives the charges a merge won, with the glow and the ding, and refresh() shows the
## buttons as they are now. It takes the Hud's requests itself; Game and the autoplay call the
## rest. state_of and jar_of return the current GameState and Jar (both change every round).

## blocked.call() -> bool: the pause window is open (Romper can't start choosing).
var blocked: Callable
var _state_of: Callable
var _jar_of: Callable
var _hud: Hud
var _audio: AudioDirector
var _picker: BreakPicker


func setup(state_of: Callable, jar_of: Callable, hud: Hud, audio: AudioDirector) -> void:
	_state_of = state_of
	_jar_of = jar_of
	_hud = hud
	_audio = audio


func _ready() -> void:
	_hud.swap_requested.connect(swap_waiting)
	_hud.break_requested.connect(toggle_break)
	_hud.magnet_requested.connect(use_magnet)
	_picker = BreakPicker.new()
	_picker.picked.connect(_on_picked)
	_picker.cancelled.connect(stop_picking)
	add_child(_picker)


## Cambiar: false (nothing changed) if it can't be used now.
func swap_waiting() -> bool:
	var state: GameState = _state_of.call()
	if _picker.active or not PowerUps.swap(state):
		return false
	if state.can_drop:
		(_jar_of.call() as Jar).show_waiting(Chain.data(state.current))
	_hud.set_next(Chain.data(state.next))
	_audio.play_sfx(SfxLibrary.SWAP)
	refresh()
	return true


## The Imán: a charge goes and it starts pulling; false (nothing changed) if it can't be used now.
func use_magnet() -> bool:
	var jar: Jar = _jar_of.call()
	if _picker.active or not PowerUps.use_magnet(_state_of.call(), Magnet.pairs(jar.levels())):
		return false
	jar.show_magnet()
	_audio.play_sfx(SfxLibrary.MAGNET)
	refresh()
	return true


## Every physics frame of a round on, before the Jar's step: the working Imán pulls and its time
## runs.
func step(delta: float) -> void:
	var state: GameState = _state_of.call()
	if state.magnet_left <= 0.0:
		return
	(_jar_of.call() as Jar).pull_pairs()
	state.magnet_left = Magnet.step(state.magnet_left, delta)
	if state.magnet_left <= 0.0:
		refresh()


## Romper's button: starts choosing (the tree pauses, the hint shows) or, while choosing, stops
## without spending anything.
func toggle_break() -> void:
	if _picker.active:
		stop_picking()
		return
	var jar: Jar = _jar_of.call()
	if blocked.call() or not PowerUps.can_break(_state_of.call(), jar.creatures().size()):
		_hud.set_picking(false)
		return
	_picker.start()
	get_tree().paused = true
	_hud.set_picking(true)


## Romper on body: it goes in a burst of its colour, with its sound, and gives nothing (a charge
## goes); false if it can't be used. The picker and the autoplay call it.
func break_creature(body: CreatureBody) -> bool:
	if body == null or body.merged or not PowerUps.use_break(_state_of.call()):
		return false
	(_jar_of.call() as Jar).break_creature(body)
	_audio.play_sfx(SfxLibrary.BREAK)
	refresh()
	return true


## Romper stops choosing, if it was (Game calls it before the pause opens).
func stop_picking() -> void:
	if not _picker.active:
		return
	_picker.stop()
	_hud.set_picking(false)
	get_tree().paused = false


## After a merge, with the score and the biggest before it: the charges really won (none past the
## cap) make their buttons glow, with a ding.
func earn(old_score: int, old_max: int) -> void:
	var earned := PowerUps.earn(_state_of.call(), old_score, old_max)
	if earned.breaks > 0:
		_hud.pulse_power(Hud.BREAK)
	if earned.swaps > 0:
		_hud.pulse_power(Hud.SWAP)
	if earned.magnets > 0:
		_hud.pulse_power(Hud.MAGNET)
	if earned.breaks > 0 or earned.swaps > 0 or earned.magnets > 0:
		_audio.play_sfx(SfxLibrary.EARN)
	refresh()


## The buttons: their charges, whether they can be used now and their bars.
func refresh() -> void:
	var state: GameState = _state_of.call()
	var jar: Jar = _jar_of.call()
	_hud.set_help(Hud.BREAK, state.breaks, PowerUps.can_break(state, jar.creatures().size()),
		PowerUps.break_progress(state))
	_hud.set_help(Hud.SWAP, state.swaps, PowerUps.can_swap(state), PowerUps.swap_progress(state))
	_hud.set_help(Hud.MAGNET, state.magnets,
		PowerUps.can_magnet(state, Magnet.pairs(jar.levels())), PowerUps.magnet_progress(state))


## A tap while choosing: the creature under it breaks; none there, it keeps choosing.
func _on_picked(screen: Vector2) -> void:
	var jar: Jar = _jar_of.call()
	var body := jar.creature_at(jar.world_point(screen))
	if body == null:
		return
	stop_picking()
	break_creature(body)
