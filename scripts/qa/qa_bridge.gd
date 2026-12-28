class_name QaBridge extends Node
## Node, created by TitleScreen only with --qa (RunFlags.qa(); on the web, ?qa in the URL): every
## PERIOD seconds it writes the game's state as JSON into the page's window.plop and counts
## window.plopTick, for the QA bot of the recreo folder (recreo/plop/bot.py). Read only: it changes
## nothing, saves nothing and takes nothing from JavaScript. Off the web there is no window, so it
## publishes nothing. TitleScreen hands it each session's Game (watch()), which it only reads (its
## state and its Jar), and the open windows are looked up each time. Points are in the viewport's
## coordinates, the space of a tap (InputEvent.position, Jar.screen_point(), a Control's global
## rect), with "size" the viewport's visible size, so the bot can scale them to the canvas.

## The format of window.plop; a change that breaks its reader adds one.
const FORMAT := 1
const PERIOD := 0.1
## The pause button draws its bars and has no text: the bot finds it by this name.
const PAUSE_NAME := "Pausa"

var _profile: Profile
var _options: GameOptions
var _audio: AudioDirector
var _game: Game
var _window_js: JavaScriptObject
var _left := 0.0
var _tick := 0


## profile and options are the title's (the record, high contrast); audio says if it is away.
func setup(profile: Profile, options: GameOptions, audio: AudioDirector) -> void:
	_profile = profile
	_options = options
	_audio = audio


## The Game to read from now on; null back at the title.
func watch(game: Game) -> void:
	_game = game


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		_window_js = JavaScriptBridge.get_interface("window")


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0 or _window_js == null:
		return
	_left = PERIOD
	_tick += 1
	_window_js.set("plop", JSON.stringify(state()))
	_window_js.set("plopTick", _tick)


## What window.plop holds (see the 0.6.1 plan for the format).
func state() -> Dictionary:
	var top := _top_window()
	return {
		"v": FORMAT,
		"version": str(ProjectSettings.get_setting("application/config/version")),
		"screen": _screen(top),
		"size": _pair(get_viewport().get_visible_rect().size),
		"fps": Engine.get_frames_per_second(),
		"contrast": _options.high_contrast,
		"away": _audio.away,
		"best": _profile.best_score,
		"buttons": _buttons(top if top else get_tree().root),
		"game": _round(),
	}


## The open window on top (the pause hides itself under Opciones), or null.
func _top_window() -> ModalWindow:
	var top: ModalWindow = null
	for node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		var window := node as ModalWindow
		if window and window.visible and (top == null or window.layer >= top.layer):
			top = window
	return top


func _screen(top: ModalWindow) -> String:
	if top is EndWindow:
		return "end"
	if top is PauseWindow:
		return "pause"
	if top is OptionsWindow:
		return "options"
	if top is AlbumWindow:
		return "album"
	if top is ConfirmWindow:
		return "confirm"
	if _game == null:
		return "title"
	# The tree is paused with no window open only while Romper is choosing.
	return "picking" if get_tree().paused else "game"


func _buttons(root: Node) -> Array:
	var list := []
	for node in root.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		list.append({"text": _text_of(button), "row": _row_of(button), "on": not button.disabled,
			"x": roundi(rect.position.x), "y": roundi(rect.position.y),
			"w": roundi(rect.size.x), "h": roundi(rect.size.y)})
	return list


static func _text_of(button: BaseButton) -> String:
	if button is PauseButton:
		return PAUSE_NAME
	return (button as Button).text if button is Button else ""


## The first Label beside the button in its row (an option's name), or "".
static func _row_of(button: BaseButton) -> String:
	var row := button.get_parent() as HBoxContainer
	if row == null:
		return ""
	for child in row.get_children():
		if child is Label:
			return (child as Label).text
	return ""


## The round being played, or null with none.
func _round() -> Variant:
	if _game == null or _game.state == null or _game.jar() == null:
		return null
	var s := _game.state
	var jar := _game.jar()
	var creatures := []
	for body in jar.bodies():
		if not is_instance_valid(body) or body.merged:
			continue
		var centre := jar.screen_point(body.position)
		var edge := jar.screen_point(body.position + Vector3(body.data.radius, 0.0, 0.0))
		creatures.append({"level": body.data.level, "x": roundi(centre.x), "y": roundi(centre.y),
			"r": roundi(absf(edge.x - centre.x))})
	var half := JarSpec.WIDTH / 2.0
	var floor_left := jar.screen_point(Vector3(-half, 0.0, 0.0))
	var top_right := jar.screen_point(Vector3(half, JarSpec.HEIGHT, 0.0))
	return {
		"score": s.score, "time": snappedf(s.elapsed, 0.1), "waiting": s.current,
		"next": s.next, "can_drop": s.can_drop, "breaks": s.breaks, "swaps": s.swaps,
		"magnets": s.magnets, "magnet_left": snappedf(s.magnet_left, 0.1),
		"danger": snappedf(s.danger_time, 0.1), "biggest": s.max_level, "lost": s.over,
		"jar": {"left": roundi(floor_left.x), "right": roundi(top_right.x),
			"floor": roundi(floor_left.y), "top": roundi(top_right.y)},
		"creatures": creatures,
	}


static func _pair(v: Vector2) -> Array:
	return [roundi(v.x), roundi(v.y)]
