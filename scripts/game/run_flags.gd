class_name RunFlags extends RefCounted
## The flags given after `--` on the command line (`godot --path . -- --autoplay ...`), read
## once from OS.get_cmdline_user_args() and kept in a static var. On the web there is no command
## line: the page's query becomes the flags instead (from_query(): `?qa&seed=5` is `--qa
## --seed=5`), and only qa, touch and seed can come from it, never the autoplay. The only script
## of the game that reads flags (the offline tools of scripts/tools/ read their own). The
## autoplay sub-flags (games, save, menu, resume) only count with --autoplay. Copied from
## Villaclaro's scripts/game/run_flags.gd, with this game's flags.

const AUTOPLAY := "--autoplay"
const AUTOPLAY_GAMES := "--autoplay-games="
const AUTOPLAY_SAVE := "--autoplay-save"
const AUTOPLAY_MENU := "--autoplay-menu"
const AUTOPLAY_RESUME := "--autoplay-resume"
const SEED := "--seed="
const TOUCH := "--touch"
const QA := "--qa"
## The words of a web page's query that become flags (from_query()); seed comes apart, with its
## number. Nothing else does, so a link can never start the autoplay.
const QUERY_FLAGS := {"qa": QA, "touch": TOUCH}
const QUERY_SEED := "seed"

static var _args := PackedStringArray()
static var _read := false


## --autoplay: rounds that play by themselves (no title menu, their own save file).
static func autoplay() -> bool:
	return _has(AUTOPLAY)


## --autoplay-games=N (with --autoplay): how many rounds to play before quitting (at least 1).
static func autoplay_games() -> int:
	if not autoplay():
		return 1
	return maxi(1, _value(AUTOPLAY_GAMES).to_int())


## --autoplay-save (with --autoplay): after each round, prints the save written and read back.
static func autoplay_save() -> bool:
	return autoplay() and _has(AUTOPLAY_SAVE)


## --autoplay-menu (with --autoplay): tours the title, the album, the options and the pause.
static func autoplay_menu() -> bool:
	return autoplay() and _has(AUTOPLAY_MENU)


## --autoplay-resume (with --autoplay): GameAutoplay.RESUME_AT seconds into the first round, the
## round is kept as if the player left, read back from the file and played on from there.
static func autoplay_resume() -> bool:
	return autoplay() and _has(AUTOPLAY_RESUME)


## --seed=<n>: the seed of the first round's Spawner (each next round adds 1); -1 when absent.
static func seed() -> int:
	var text := _value(SEED)
	return text.to_int() if text.is_valid_int() else -1


## --touch: the desktop fakes a phone (Device.is_touch()), the mouse acting as a finger.
static func touch() -> bool:
	return _has(TOUCH)


## --qa (on the web, ?qa): the QA bridge (QaBridge) publishes the game's state in window.plop.
static func qa() -> bool:
	return _has(QA)


## The flags of a web page's query: "?qa&seed=5" gives --qa and --seed=5. Only QUERY_FLAGS'
## words (any value after them is ignored) and seed with a whole number count; the rest is
## dropped.
static func from_query(query: String) -> PackedStringArray:
	var flags := PackedStringArray()
	for part in query.trim_prefix("?").split("&", false):
		var key := part.get_slice("=", 0)
		var value := part.get_slice("=", 1) if part.contains("=") else ""
		if QUERY_FLAGS.has(key):
			flags.append(QUERY_FLAGS[key])
		elif key == QUERY_SEED and value.is_valid_int():
			flags.append(SEED + value)
	return flags


## Whether args holds flag as a whole word.
static func has_flag(args: PackedStringArray, flag: String) -> bool:
	return args.has(flag)


static func _all() -> PackedStringArray:
	if not _read:
		if OS.has_feature("web"):
			_args = from_query(str(JavaScriptBridge.eval("window.location.search", true)))
		else:
			_args = OS.get_cmdline_user_args()
		_read = true
	return _args


static func _has(flag: String) -> bool:
	return has_flag(_all(), flag)


## The text after prefix of the first argument that starts with it, or "".
static func _value(prefix: String) -> String:
	for arg in _all():
		if arg.begins_with(prefix):
			return arg.trim_prefix(prefix)
	return ""
