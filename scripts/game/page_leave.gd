class_name PageLeave extends Node
## Node, a piece of Game: on the web it reports leaving when the page is hidden (visibilitychange
## to hidden: another tab, the phone's home screen, a reload, a closed tab) or left (pagehide),
## which no Godot notification tells; Game keeps the round then. What it keeps outlives a page that
## is going away because SaveStore also writes the save to the browser's localStorage at once.
## Off the web it does nothing.

signal leaving

var _document: JavaScriptObject
var _window: JavaScriptObject
## Kept so it lives as long as the listeners.
var _on_event: JavaScriptObject


func _ready() -> void:
	if not OS.has_feature("web"):
		return
	_document = JavaScriptBridge.get_interface("document")
	_window = JavaScriptBridge.get_interface("window")
	_on_event = JavaScriptBridge.create_callback(_page_event)
	_document.addEventListener("visibilitychange", _on_event)
	_window.addEventListener("pagehide", _on_event)


## A Game is freed back at the title: its listeners go with it.
func _exit_tree() -> void:
	if _on_event == null:
		return
	_document.removeEventListener("visibilitychange", _on_event)
	_window.removeEventListener("pagehide", _on_event)
	_on_event = null


func _page_event(args: Array) -> void:
	var event: JavaScriptObject = args[0]
	if str(event.type) == "pagehide" or str(_document.visibilityState) == "hidden":
		leaving.emit()
