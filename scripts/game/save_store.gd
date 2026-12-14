class_name SaveStore extends RefCounted
## Reads and writes the one save file, user://save.json: the record, the bestiary, the options and
## the round in progress the player left (SaveData). On the web Godot keeps user:// in the browser
## (IndexedDB), but writes it there only on the next frame and asynchronously, which a page being
## reloaded or closed never finishes; so on the web every save also goes, as the same text, to the
## browser's localStorage (synchronous), and that copy, never older than the file, is read first.
## Runs with --autoplay use their own file,
## save_autoplay.json, so they never touch the player's. Copied from Villaclaro's
## scripts/game/save_store.gd, without its slots and its separate options file.

const PATH := "user://save.json"
const AUTOPLAY_PATH := "user://save_autoplay.json"


static func path() -> String:
	return AUTOPLAY_PATH if RunFlags.autoplay() else PATH


## Writes the profile and the options; returns what was written, or {} if the file could not be.
static func save(profile: Profile, options: GameOptions) -> Dictionary:
	var data := SaveData.from(profile, options)
	var text := JSON.stringify(data, "\t")
	_web_set(path(), text)
	return data if _write(path(), text) else {}


## Reads the save into profile and options; false (and nothing changed) if there is none or it is
## damaged or of an unknown version (a rejected file is first kept as <file>.bak).
static func load_into(profile: Profile, options: GameOptions) -> bool:
	var file_path := path()
	var text := _text(file_path)
	if SaveData.apply(_parse(text), profile, options):
		return true
	if not text.is_empty():
		_keep_backup(file_path, text)
	return false


## A file that exists but was rejected would be overwritten by the next save: keep its text once
## as <file>.bak (an older .bak is replaced). Write of the text, so it works on the web.
static func _keep_backup(file_path: String, text: String) -> void:
	var backup := file_path + ".bak"
	var file := FileAccess.open(backup, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar la copia %s (error %d)" % [backup, FileAccess.get_open_error()])
		return
	file.store_string(text)
	file.close()
	push_warning("Partida rechazada: %s se guarda en %s" % [file_path, backup])


static func _write(file_path: String, text: String) -> bool:
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		push_warning("No se pudo guardar %s (error %d)" % [file_path, FileAccess.get_open_error()])
		return false
	var ok := file.store_string(text)
	file.close()
	return ok


## The save's text: on the web its localStorage copy if there is one, else the file; "" if none.
static func _text(file_path: String) -> String:
	var web := _web_get(file_path)
	if not web.is_empty():
		return web
	if not FileAccess.file_exists(file_path):
		return ""
	return FileAccess.get_file_as_string(file_path)


static func _parse(text: String) -> Dictionary:
	var json := JSON.new()
	if text.is_empty() or json.parse(text) != OK:
		return {}
	return json.data if json.data is Dictionary else {}


## The web's localStorage (null off the web, or if the browser refuses it); its key is the file's
## path.
static func _local_storage() -> JavaScriptObject:
	if not OS.has_feature("web"):
		return null
	return JavaScriptBridge.get_interface("localStorage")


static func _web_get(file_path: String) -> String:
	var storage := _local_storage()
	if storage == null:
		return ""
	var text: Variant = storage.getItem(file_path)
	return text if text is String else ""


static func _web_set(file_path: String, text: String) -> void:
	var storage := _local_storage()
	if storage != null:
		storage.setItem(file_path, text)
