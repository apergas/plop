class_name AwayWatch extends Node
## Node, a piece of TitleScreen: tells when the player stops looking at the game and when they come
## back (away_changed), so its sound goes quiet meanwhile. On the web, the page hidden and shown
## again (visibilitychange: another app such as WhatsApp, another tab, the phone's home screen, the
## screen off); elsewhere, the window losing or getting back the focus, or the app paused and
## resumed. Keeps processing while the tree is paused (the pause, Romper's choosing).

signal away_changed(away: bool)

const AWAY := [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT,
	NOTIFICATION_APPLICATION_PAUSED]
const BACK := [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN,
	NOTIFICATION_APPLICATION_RESUMED]

var away := false
var _web := OS.has_feature("web")
var _document: JavaScriptObject
## Kept so it lives as long as the listener.
var _on_event: JavaScriptObject


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not _web:
		return
	_document = JavaScriptBridge.get_interface("document")
	_on_event = JavaScriptBridge.create_callback(_page_event)
	_document.addEventListener("visibilitychange", _on_event)


func _exit_tree() -> void:
	if _on_event == null:
		return
	_document.removeEventListener("visibilitychange", _on_event)
	_on_event = null


## Off the web only: on the web the page's visibility says it (a click outside the canvas also
## takes the focus, and that is not leaving the game).
func _notification(what: int) -> void:
	if _web:
		return
	if what in AWAY:
		_set_away(true)
	elif what in BACK:
		_set_away(false)


func _page_event(_args: Array) -> void:
	_set_away(str(_document.visibilityState) == "hidden")


func _set_away(value: bool) -> void:
	if value == away:
		return
	away = value
	away_changed.emit(value)
