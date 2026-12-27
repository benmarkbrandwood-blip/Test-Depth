# A report a tester can send when something goes wrong (docs/plan-g58-report-and-journey.md): the build, the screen as it was,
# the last of the playtest log and the whole save (which holds the seed and every action in order, so a game can be replayed).
extends RefCounted

const Save = preload("save.gd")

const MARK := "----- %s -----"


static func version() -> String:
	var file := FileAccess.open("res://data/build.json", FileAccess.READ)
	if file == null:
		return "unknown"
	var parsed = JSON.parse_string(file.get_as_text())
	return String(parsed.get("version", "unknown")) if parsed is Dictionary else "unknown"


# The whole report as text. `screen` is what the player could see; `log_tail` the last lines of the playtest log.
static func text(game, screen: String, log_tail: Array, system := "") -> String:
	var out: Array = []
	out.append("TEST DEPTH FAULT REPORT")
	out.append("version: %s   save format: %d   system: %s   engine: %s" % [version(), Save.VERSION, system if system != "" else OS.get_name(), Engine.get_version_info().string])
	out.append(MARK % "what the player saw")
	out.append(screen)
	out.append(MARK % "the last of the playtest log")
	out.append("\n".join(log_tail))
	out.append(MARK % "the saved game (seed and every action are in it)")
	out.append(Save.to_text(game) if game != null else "(no game was running)")
	return "\n".join(out) + "\n"


# The save out of a report's text, for replay and for loading a tester's game.
static func save_of(report: String) -> String:
	var marker: String = MARK % "the saved game (seed and every action are in it)"
	var at := report.find(marker)
	return "" if at < 0 else report.substr(at + marker.length()).strip_edges() + "\n"
