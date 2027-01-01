class_name UpdateNotice extends VBoxContainer
## Node, a piece of TitleScreen: on the web, «Hay una versión nueva» and its button Actualizar,
## hidden until the browser has one ready. The service worker serves the game from its cache, and a
## new one waits until every tab of the game is closed; Actualizar tells it to take over at once,
## which reloads the page (the save is not in that cache, so nothing of the player's is lost). It
## lives only on the title, so a round is never cut. check() has the browser look for a new version:
## it does by itself when the page loads, but not when an installed app comes back from behind.
## Without a connection nothing shows. Off the web it does nothing.

const NOTICE_TEXT := "Hay una versión nueva"
const UPDATE_TEXT := "Actualizar"
const UPDATING_TEXT := "Actualizando…"
## The page's own look for a new version; a failed one (no connection) is silent.
const CHECK_JS := "if ('serviceWorker' in navigator) navigator.serviceWorker.getRegistration()" \
	+ ".then((r) => r && r.update()).catch(() => {});"

var _audio: AudioDirector
var _button: Button
var _web := OS.has_feature("web")


func setup(audio: AudioDirector) -> void:
	_audio = audio


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"separation", UiTokens.SPACE_2)
	var label := Label.new()
	label.text = NOTICE_TEXT
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(UiTheme.style_label(label, &"title-m", &"text-primary", UiTokens.OUTLINE_M))
	_button = UiTheme.big_button(UPDATE_TEXT)
	_button.pressed.connect(_update)
	add_child(_button)
	if not _web:
		return
	JavaScriptBridge.pwa_update_available.connect(show)
	visible = JavaScriptBridge.pwa_needs_update()
	check()


## Looks for a new version; the notice shows itself when it is ready.
func check() -> void:
	if _web:
		JavaScriptBridge.eval(CHECK_JS)


## The page reloads by itself once the new version has taken over.
func _update() -> void:
	_audio.play_sfx(SfxLibrary.ACCEPT)
	_button.disabled = true
	_button.text = UPDATING_TEXT
	if JavaScriptBridge.pwa_update() != OK:
		hide()
