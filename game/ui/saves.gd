# The Save and load screen (docs/plan-g81-save-and-load.md): save points with the Captain's own comment, the three quick saves, and the
# games the ship keeps by itself. A save point is an ordinary save file with one more key, "about": {when, comment}.
extends RefCounted

const Save = preload("res://core/save.gd")
const Num = preload("res://core/num.gd")
const Words = preload("res://ui/words.gd")
const MOST := 120              # letters in a comment

const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]

static var _read := {}         # what each file holds, by path, so that the page need not open them all each time it is drawn


static func dir(ui) -> String:
	return ui.save_dir.path_join("points")


# The local time now, as "2026-12-31 13:08:05".
static func now() -> String:
	return Time.get_datetime_string_from_system(false, true)


static func _said(when: String) -> String:
	var day: PackedStringArray = when.get_slice(" ", 0).split("-")
	if day.size() != 3 or int(day[1]) < 1 or int(day[1]) > 12:
		return "at an unknown time"
	return "%d %s %s, %s" % [int(day[2]), MONTHS[int(day[1]) - 1], day[0], when.get_slice(" ", 1).left(5)]


# When a file was last written, in local time.
static func _written(path: String) -> String:
	return Time.get_datetime_string_from_unix_time(int(FileAccess.get_modified_time(path)) + int(Time.get_time_zone_from_system().bias) * 60, true)


# {when, comment, line} for a save file, or {} if there is none. A file that can't be read says so in its line.
static func about(ui, path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var stamp: String = "%d:%d" % [FileAccess.get_modified_time(path), FileAccess.get_size(path)]
	if _read.has(path) and _read[path].stamp == stamp:
		return _read[path]
	var out := {"stamp": stamp, "when": _written(path), "comment": "", "line": "This save is damaged.", "good": false}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) == OK and json.data is Dictionary:
		var state: Dictionary = json.data
		var own: Variant = state.get("about")
		if own is Dictionary:
			out.when = str(own.get("when", out.when))
			out.comment = str(own.get("comment", ""))
		if state.has_all(["watch", "port", "cash"]) and ui.data.ports.has(state.port):
			out.line = "%s. %s. %d cr." % [Words.watch(int(state.watch)).capitalize(), _place(ui.data, state), int(state.cash)]
			out.good = true
	_read[path] = out
	return out


static func _place(data, state: Dictionary) -> String:
	var trip: Variant = state.get("voyage")
	if state.get("at", "") is String and data.stations.has(state.get("at", "")):
		return "At the " + data.stations[state.at].name.to_lower()
	if trip is Dictionary and data.ports.has(trip.get("to", "")) and trip.to != state.port:
		return "On the way to " + Words.port(data, trip.to)
	return "At " + Words.port(data, state.port)


# Every save point, newest first.
static func points(ui) -> Array:
	var out: Array = []
	if DirAccess.dir_exists_absolute(dir(ui)):
		for file in DirAccess.get_files_at(dir(ui)):
			if file.ends_with(".json"):
				out.append(dir(ui).path_join(file))
	out.sort_custom(func(a, b): return _order(ui, a) > _order(ui, b))
	return out


static func _order(ui, path: String) -> String:
	return about(ui, path).when + path


static func clean(comment: String) -> String:
	return " ".join(comment.split("\n")).strip_edges().left(MOST)


# A new save point. Nothing is ever written over: the name is the time, with a number if two are made in one second.
static func add(ui, comment: String) -> String:
	DirAccess.make_dir_recursive_absolute(dir(ui))
	var when := now()
	var name: String = "point-" + when.replace(":", "").replace("-", "").replace(" ", "-")
	var path: String = dir(ui).path_join(name + ".json")
	var n := 2
	while FileAccess.file_exists(path):
		path = dir(ui).path_join("%s-%d.json" % [name, n])
		n += 1
	return Save.write(ui.game, path, {"when": when, "comment": clean(comment)})


# The comment on a save point, changed; the game in it is left as it was.
static func note(path: String, comment: String) -> String:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return "This save is damaged."
	var state: Dictionary = Num.whole(json.data)
	var own: Dictionary = state.get("about", {"when": _written(path)})
	own["comment"] = clean(comment)
	state["about"] = own
	_read.erase(path)
	return Save.put(JSON.stringify(state, "\t", true, true) + "\n", path)


# Before a quick save is written over, the one that was there is kept beside it.
static func keep_last(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, before(path))


static func before(path: String) -> String:
	return path.trim_suffix(".json") + ".before.json"


# --- the screen ---

static func page(ui, box: Node) -> void:
	var Pages = load("res://ui/pages.gd")
	var row: Node = Pages._row(box)
	Pages._button(row, "Back", ui.look_at.bind("saves", false)).name = "SavesBack"
	var scroll := ScrollContainer.new()
	scroll.name = "SavesPage"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	Pages._text(list, "SAVE AND LOAD" if ui.game != null else "LOAD A GAME", true)
	if ui.saves_said != "":
		Pages._text(list, ui.saves_said, true).name = "SavesSaid"
	if ui.game != null:
		_new_point(ui, Pages, list)
	Pages._text(list, "Save points", true)
	var all: Array = points(ui)
	if all.is_empty():
		Pages._text(list, "You haven't made any yet." + (" They're kept until you delete them." if ui.game != null else ""))
	for path in all:
		_point(ui, Pages, list, path)
	Pages._text(list, "Quick saves", true)
	for slot in range(1, ui.SLOTS + 1):
		var path: String = ui.save_path(slot)
		var line: Node = _line(ui, Pages, list, "Quick save %d" % slot, path, "LoadQuick%d" % slot)
		if ui.game != null:
			Pages._button(line, "Save here", func(): ui.save_slot(slot); ui.saves_said = "Saved in quick save %d." % slot; ui.refresh(), not ui.can_save()).name = "SaveQuick%d" % slot
		if FileAccess.file_exists(before(path)):
			_line(ui, Pages, list, "What was in quick save %d before that" % slot, before(path), "LoadBefore%d" % slot)
	Pages._text(list, "Saved by the ship", true)
	Pages._text(list, "The game saves by itself at each new place and day, and keeps the last %d." % ui.AUTOSAVES)
	for n in range(1, ui.AUTOSAVES + 1):
		if FileAccess.file_exists(ui.auto_path(n)):
			_line(ui, Pages, list, "Newest" if n == 1 else "%d before that" % (n - 1), ui.auto_path(n), "LoadAuto%d" % n)


static func _new_point(ui, Pages, list: Node) -> void:
	Pages._text(list, "Save the game now", true)
	if not ui.can_save():
		Pages._text(list, "You can't save in the middle of this. Finish it first.").name = "CantSave"
		return
	var row: Node = Pages._row(list)
	var line := LineEdit.new()
	line.name = "SaveComment"
	line.placeholder_text = "A comment, if you want one"
	line.max_length = MOST
	line.custom_minimum_size.x = 560
	line.text = ui.saves_draft
	line.text_changed.connect(func(t): ui.saves_draft = t)
	line.text_submitted.connect(func(_t): ui.add_point())
	row.add_child(line)
	Pages._button(row, "Make a save point", ui.add_point).name = "AddPoint"


# One saved game: what it is, and the button that loads it. Gives the row, for more buttons.
static func _line(ui, Pages, list: Node, name: String, path: String, id: String) -> Node:
	var what: Dictionary = about(ui, path)
	var row: Node = Pages._row(list)
	Pages._button(row, "Load", ui.load_path.bind(path, name), what.is_empty() or not what.good).name = id
	Pages._text(row, name + ": " + ("empty" if what.is_empty() else "%s. %s" % [_said(what.when), what.line])).name = id + "Text"
	return row


static func _point(ui, Pages, list: Node, path: String) -> void:
	var what: Dictionary = about(ui, path)
	var row: Node = Pages._row(list)
	Pages._button(row, "Load", ui.load_path.bind(path, "Save point"), not what.good).set_meta("point", path)
	if ui.saves_edit == path:
		var line := LineEdit.new()
		line.name = "EditComment"
		line.max_length = MOST
		line.custom_minimum_size.x = 480
		line.text = what.comment
		row.add_child(line)
		var done := func(_t := ""):
			ui.saves_said = note(path, line.text)
			ui.look_at("saves_edit", "")
		line.text_submitted.connect(done)
		Pages._button(row, "Keep this comment", done).name = "KeepComment"
		return
	if ui.saves_delete == path:
		Pages._text(row, "Delete this save point? You can't get it back.")
		Pages._button(row, "Delete it", func():
			DirAccess.remove_absolute(path)
			ui.saves_said = "Deleted."
			ui.look_at("saves_delete", "")).name = "DeleteYes"
		Pages._button(row, "Keep it", ui.look_at.bind("saves_delete", "")).name = "DeleteNo"
		return
	Pages._button(row, "Comment", ui.look_at.bind("saves_edit", path), not what.good)
	Pages._button(row, "Delete", ui.look_at.bind("saves_delete", path))
	Pages._text(row, "%s. %s%s" % [_said(what.when), what.line, "\n\"%s\"" % what.comment if what.comment != "" else ""])
