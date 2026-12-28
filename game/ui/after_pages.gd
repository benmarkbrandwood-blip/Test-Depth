# Part 2 on the screen (docs/plan-g64-part-two.md): the question after the wave, the start page's warning, the cards,
# what waits at a dock, and the case page. It shows what the player has learned, and works nothing out for them.
extends RefCounted

const After = preload("res://core/after.gd")
const Mystery = preload("res://core/mystery.gd")
const Words = preload("res://ui/words.gd")
const AfterWords = preload("res://ui/after_words.gd")
const Work = preload("res://core/work.gd")

const CARDS := ["after_begun", "after_said", "after_failed", "after_line", "after_clue", "after_wrong", "after_right", "after_settled", "after_mended", "after_opens", "after_face", "after_way", "after_over", "after_favour",
	"after_work_opens", "after_work_turns", "after_work_done", "after_work_failed", "after_work_paid", "after_owned", "after_opened"]


static func _p():
	return load("res://ui/pages.gd")


# "Would you like to carry on?", after the wave and all that followed it.
static func question(ui, box: Node) -> void:
	var P = _p()
	var q: Dictionary = ui.data.after.question
	P._text(box, q.title, true)
	P._picture(box, "after/good-year", 330)
	for line in q.lines + [q.note]:
		P._text(box, line)
	var row = P._row(box)
	P._button(row, q.yes, func():
		ui.card = false
		ui.act({"type": "carry_on"})).name = "CarryOnYes"
	P._button(row, q.no, func(): ui.look_at("card", false)).name = "CarryOnNo"


# The start page's way straight into Part 2, with a warning that gives nothing away.
static func warning(ui, box: Node) -> void:
	var P = _p()
	var s: Dictionary = ui.data.after.start
	P._text(box, s.title, true)
	P._picture(box, "title", 330)
	for line in s.lines:
		P._text(box, line)
	var row = P._row(box)
	P._button(row, s.yes, ui.start_part_two).name = "PartTwoYes"
	P._button(row, s.no, ui.look_at.bind("part_two", false)).name = "PartTwoNo"


# What has just happened, as a card: {title, picture, lines}. {} when nothing here is worth one.
static func card_of(game) -> Dictionary:
	var a: Dictionary = game.data.after
	var out := {"title": "", "picture": "", "lines": []}
	for e in game.events:
		if not e.kind in CARDS:
			continue
		var title := ""
		var picture := ""
		match e.kind:
			"after_begun":
				title = a.opening.title
				picture = a.opening.picture
			"after_said", "after_failed":
				var s: Dictionary = AfterWords._scene(game.data, e.at, e.scene)
				title = AfterWords.paid(game.data, s.title, game.matters.after.hands.payer)
				picture = "after/watch" if s.has("choices") and s.choices[e.choice].get("key", "") == "charter" else s.picture
			"after_line", "after_clue":
				var s: Dictionary = a.incidents[e.at].scenes.filter(func(x): return x.has("puzzle") if e.kind == "after_line" else x.fact == e.fact)[0]
				title = s.title
				picture = s.picture
			"after_work_opens", "after_work_turns":
				title = game.data.work.strands[e.strand].title
				picture = game.data.work.strands[e.strand].stages[e.get("stage", 0)][0].picture
			"after_work_done", "after_work_failed", "after_owned", "after_opened":
				title = AfterWords.step(game.data, e).title
				picture = AfterWords.step(game.data, e).picture
			"after_right", "after_wrong":
				title = a.people[e.suspect].name
				picture = "face/after-" + e.suspect
			"after_settled":
				title = a.people[game.matters.after.list[-1].named].name if game.matters.after.list[-1].named != "" else a.people[game.matters.after.list[-2].named].name
				picture = "face/after-" + (game.matters.after.list[-1].named if game.matters.after.list[-1].named != "" else game.matters.after.list[-2].named)
			"after_opens":
				title = a.incidents[e.at].title
				picture = a.incidents[e.at].scenes[0].picture
			"after_face":
				title = a.friends[e.who].name
				picture = "face/after-" + e.who
			"after_favour":
				title = game.data.moons.moons[e.moon].name
				picture = "mood/moon-" + e.moon
		if out.title == "":
			out.title = title
			out.picture = picture
		elif e.kind in ["after_opens", "after_work_opens"]:        # the next one is news of its own, under what has just been settled
			out.lines.append("")
			out.lines.append(title.to_upper())
		out.lines.append(AfterWords.event(game.data, e))
	return out if not out.lines.is_empty() else {}


static func card(ui, box: Node) -> void:
	var P = _p()
	var c: Dictionary = ui.after_card
	P._text(box, c.title.to_upper(), true)
	P._picture(box, c.picture, 250)
	for line in c.lines:
		P._text(box, line)
	P._button(P._row(box), "Carry on", func():
		if After.over(ui.game) and ui.after_card.get("end", 0) == 1:
			ui.card_kind = "after_close"
			ui.look_at("card", true)
		else:
			ui.look_at("card", false)).name = "CarryOn"


# The end of Part 2. Play goes on after it.
static func close(ui, box: Node) -> void:
	var P = _p()
	P._text(box, ui.data.after.close.title, true)
	P._picture(box, ui.data.after.close.picture, 330)
	for line in close_lines(ui.game):
		P._text(box, line)
	P._text(box, ui.data.after.close.end, true)
	P._button(P._row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"


static func close_lines(game) -> Array:
	var c: Dictionary = game.data.after.close
	var s: Dictionary = After.state(game)
	var out: Array = c.lines.duplicate()
	out.append(c.weapon[s.weapon])
	out.append(AfterWords.paid(game.data, c.friend[s.friend], s.hands.payer))
	var kept: int = After.mercies(game)
	if kept > 0:
		out.append(c.mercy1 if kept == 1 else c.mercy.replace("{n}", str(kept)))
	return out + c.last


# ---- At the dock ----

static func dock(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var a: Dictionary = ui.data.after
	if After.can_ask(game):
		P._text(page, a.question.title, true)
		P._text(page, a.question.again)
		P._button(P._row(page), a.question.yes, func():
			ui.card_kind = "after_ask"
			ui.look_at("card", true)).name = "AfterAsk"
		return
	if not After.on(game):
		return
	if After.now(game).named != "" and After.now(game).settled < 0:
		_settle(ui, page)
		return
	if Work.here(game) >= 0:
		_work(ui, page)
	elif After.supper(game):
		_supper(ui, page)
	elif not After.scene(game).is_empty():
		_scene(ui, page)
	var who: String = After.suspect_here(game)
	if who != "":
		var row := _portrait(page, "face/after-" + who)
		P._text(row, "%s is here" % a.people[who].name, true)
		P._text(row, a.people[who].about)
		P._text(row, "If you think that this is who was behind it, you can say so. If you're wrong, they won't forget it, and nor will anyone who hears.")
		_chip(ui, row, {"type": "after_name", "who": who})
	var moon: String = After.favour_here(game)
	if moon != "":
		P._text(page, "A small favour for %s" % ui.data.moons.moons[moon].name, true)
		P._text(page, a.favours.list[moon].ask)
		_chip(ui, page, {"type": "after_favour", "moon": moon})
	if After.state(game).terms == "" and not After.over(game):
		P._text(page, a.terms.title, true)
		P._liaison(ui, page, "face/brandt-cover", a.terms.lines)
		for i in a.terms.choices.size():
			P._text(page, a.terms.choices[i].label2)
			_chip(ui, page, {"type": "after_terms", "choice": i})


static func _chip(ui, box: Node, action: Dictionary) -> void:
	var P = _p()
	var chip = P._chip(ui, P._row(box), Words.action(ui.game, action), action)
	chip.name = "After_" + "_".join(action.values().slice(1).map(func(v): return str(v)))


static func _portrait(page: Node, art: String) -> VBoxContainer:
	var P = _p()
	var across := HBoxContainer.new()
	page.add_child(across)
	P._picture(across, art, 190, 127)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	across.add_child(side)
	return side


static func _scene(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var s: Dictionary = After.scene(game)
	var payer: String = After.state(game).hands.payer
	P._text(page, AfterWords.paid(ui.data, s.title, payer), true).name = "AfterScene"
	P._picture(page, s.picture, 280)
	if s.has("friend"):
		var side := _portrait(page, "face/after-" + s.friend)
		for line in s.lines:
			P._text(side, line)
	else:
		for line in s.lines:
			P._text(page, AfterWords.paid(ui.data, line, payer))
	var can: Array = After.moves(game)
	for i in s.get("choices", []).size():
		var action := {"type": "after_do", "choice": i}
		if can.has(action):
			_chip(ui, page, action)
			if s.choices[i].get("start", "") != "":
				P._text(page, "This is a fight. Your security officer and one other will go with you." if s.choices[i].start == "fight" else "You'll have to go under and stay quiet. If you're heard, it costs you 200 cr, and you can try again.")
		elif s.choices[i].get("needs", "") == "dark" and not game.visit.get("black", 0) == 1:
			P._text(page, "(If you'd arrived by running silent, you could have watched from hiding.)")
	if s.has("puzzle"):
		var lines: Array = After.puzzle(game)
		for i in lines.size():
			if i in After.now(game).crossed:
				P._text(page, "Crossed out: " + AfterWords.line(s, lines[i])).modulate = Color(1, 1, 1, 0.45)
			else:
				_chip(ui, page, {"type": "after_line", "line": i})
		P._text(page, "Pick the right one. A wrong one costs you a day.")


# A step of the work in hand: a choice, somebody to talk to, or a lock.
static func _work(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var n: int = Work.here(game)
	var s: Dictionary = Work.stage(game)[n]
	P._text(page, s.title, true).name = "AfterWork"
	P._picture(page, s.picture, 280)
	var side: Node = _portrait(page, "face/after-" + s.friend) if s.has("friend") else page
	for line in s.lines:
		P._text(side, line)
	for i in s.get("choices", []).size():
		var c: Dictionary = s.choices[i]
		if Work.may(game, c):
			_chip(ui, page, {"type": "after_work", "choice": i})
			match c.get("start", ""):
				"fight": P._text(page, "This is a fight. Your security officer and one other will go with you.")
				"under", "shadow": P._text(page, "You'll have to go under and stay quiet. If you're heard, it costs you %d cr, and you can try again." % ui.data.work.fine)
		elif c.has("good"):
			P._text(page, "(%s: you need %d crate%s of %s aboard.)" % [c.label, c.crates, "" if c.crates == 1 else "s", ui.data.goods[c.good].name.to_lower()])
		else:
			P._text(page, "(%s: you can't afford the %d cr.)" % [c.label, c.cash])
	if s.has("talk"):
		_talk(ui, page, s.talk, Work.play(game, n))
	if s.has("lock"):
		_lock(ui, page, Work.play(game, n))


static func _talk(ui, page: Node, talk: Dictionary, p: Dictionary) -> void:
	var P = _p()
	P._text(page, ui.data.work.talk.how)
	for i in p.get("asked", []):
		P._text(page, talk.asks[i].q, true)
		P._text(page, "\"%s\"%s" % [talk.asks[i].a, " (This was true.)" if i in p.out else ""])
	for a in After.moves(ui.game):
		if a.type == "after_ask":
			_chip(ui, page, a)
	var doubts: Array = After.moves(ui.game).filter(func(a): return a.type == "after_doubt")
	if not doubts.is_empty():
		P._text(page, "Which of these can't be true? If you're wrong, it costs you a day.", true)
		for a in doubts:
			_chip(ui, page, a)


# The four lamps chosen so far are kept by the screen, not the game: nothing has happened until the ship tries them.
static func _lock(ui, page: Node, p: Dictionary) -> void:
	var P = _p()
	var signs: Array = ui.data.work.signs
	P._text(page, ui.data.work.lock.how)
	if p.get("hint", 0) == 1:
		P._text(page, ui.data.work.lock.hinted % signs[Work.code(ui.game, Work.here(ui.game))[0]])
	else:
		_chip(ui, page, {"type": "after_hint"})
	var tries: Array = p.get("tries", [])
	for t in tries:
		var m: Array = Work.marks(Work.code(ui.game, Work.here(ui.game)), t)
		P._text(page, "%s.   %s" % [AfterWords.lamps(ui.data, t), AfterWords.marks(ui.data, m[0], m[1])])
	if ui.lamps_for != tries.size():
		ui.lamps = []
		ui.lamps_for = tries.size()
	P._text(page, "Your four lamps: " + (AfterWords.lamps(ui.data, ui.lamps) if not ui.lamps.is_empty() else "none yet"), true).name = "Lamps"
	var row = P._row(page)
	for i in signs.size():
		var b: Button = P._button(row, signs[i], func():
			ui.lamps.append(i)
			ui.refresh())
		b.name = "Lamp%d" % i
		b.disabled = i in ui.lamps or ui.lamps.size() >= Work.LONG
	var last = P._row(page)
	P._button(last, "Start again", func():
		ui.lamps = []
		ui.refresh()).name = "LampsClear"
	var go: Button = P._button(last, "Let the ship try them", func(): ui.act({"type": "after_try", "code": ui.lamps.duplicate()}))
	go.name = "LampsTry"
	go.disabled = ui.lamps.size() < Work.LONG


static func _settle(ui, page: Node) -> void:
	var P = _p()
	var who: String = After.now(ui.game).named
	var side := _portrait(page, "face/after-" + who)
	P._text(side, "What happens to %s?" % ui.data.after.people[who].name, true)
	P._text(side, "They were paid to do it, and they said yes." if After.way(ui.game) == "willing" else "They were made to do it, by somebody who knew something about them.")
	for i in After.choices(ui.game).size():
		_chip(ui, side, {"type": "after_settle", "choice": i})


static func _supper(ui, page: Node) -> void:
	var P = _p()
	var h: Dictionary = ui.data.after.hands
	P._text(page, h.title, true).name = "AfterScene"
	P._picture(page, h.picture, 280)
	for line in h.lines:
		P._text(page, line)
	_friends(ui, page)
	var hands: Dictionary = After.state(ui.game).hands
	for role in ["payer", "squeezer"]:
		if hands[role] == "":
			P._text(page, "Who was %s?" % h.roles[role], true)
			for id in ui.data.after.friends:
				if After.moves(ui.game).has({"type": "after_face", "role": role, "who": id}):
					_chip(ui, page, {"type": "after_face", "role": role, "who": id})


# ---- The case page ----

static func case_page(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var a: Dictionary = ui.data.after
	var s: Dictionary = After.state(game)
	P._text(page, "Places mended: %d of %d" % [After.mended_count(game), a.incidents.size()], true).name = "Mended"
	for n in After.solved_count(game):
		var done: Dictionary = s.list[n]
		P._text(page, "%s: %s. %s" % [a.incidents[n].title, a.people[done.named].name, After.settled_label(game, n)])
	if After.over(game):
		P._text(page, "It's over. The yard makes pumps.")
		_favours(ui, page)
		return
	if Work.on(game):
		var n: Array = Work.count(game)
		P._text(page, "%s: %d of %d done" % [Work.strand(game).title, n[0], n[1]], true).name = "WorkInHand"
		P._text(page, Work.strand(game).opens if Work.state(game).stage == 0 else Work.strand(game).turns[Work.state(game).stage])
		_goto(ui, page)
	elif After.finishing(game):
		P._text(page, "The yard", true)
		P._text(page, a.hands.both)
		_goto(ui, page)
	elif After.all_solved(game):
		P._text(page, a.hands.title, true)
		P._text(page, "All four of your friends from the Fund will be at supper at Haven. Two of them have something to tell you.")
		_goto(ui, page)
	else:
		_incident(ui, page)
	_friends(ui, page)
	_favours(ui, page)


static func _goto(ui, page: Node) -> void:
	var P = _p()
	for p in After.places(ui.game):
		P._on_map(ui, P._row(page), p.port, "%s: show %s on map" % [p.title, Words.port(ui.data, p.port)])


static func _incident(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var a: Dictionary = ui.data.after
	var now: Dictionary = After.now(game)
	P._text(page, After.incident(game).title, true)
	P._text(page, "People are blaming %s." % After.incident(game).blamed)
	if now.know.is_empty():
		P._text(page, "You haven't been to look yet.")
	else:
		P._text(page, "What you know about whoever sent that ship:")
		for fact in Mystery.FACTS:
			if After.knows(game, fact):
				P._text(page, "    %s: %s" % [a.facts[fact].name, a.facts[fact].values[After.known(game)[fact]]])
		match After.way(game):
			"willing": P._text(page, "    They were paid to do it, and they said yes.")
			"squeezed": P._text(page, "    They're being blackmailed. They were made to do it.")
	if After.searching(game):
		if not After.scenes_left(game).is_empty():
			P._text(page, "Still to look into:")
			_goto(ui, page)
		if not now.know.is_empty():
			P._text(page, "When you know about the money and at least one other thing, you can face somebody, at their own place. With three things, only one of the eight will fit.")
	if not now.know.is_empty():
		_register(ui, page)


# The open register: what anyone can look up about the eight.
static func _register(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var a: Dictionary = ui.data.after
	P._text(page, "Eight people who could have sent it", true)
	P._text(page, "This is all in the open register. Anyone can look it up.")
	var table := GridContainer.new()
	table.name = "Register"
	table.columns = 5
	table.add_theme_constant_override("h_separation", 18)
	table.add_theme_constant_override("v_separation", 6)
	page.add_child(table)
	for head in ["Name"] + Mystery.FACTS.map(func(f): return a.facts[f].name):
		_cell(table, head, true)
	for id in After.register(game):
		_cell(table, a.people[id].name + (" (not them)" if id in After.now(game).ruled else ""))
		for fact in Mystery.FACTS:
			_cell(table, a.facts[fact].values[After.register(game)[id][fact]])
	for id in After.register(game):
		var row := HBoxContainer.new()
		page.add_child(row)
		P._text(row, "%s. %s" % [a.people[id].name, a.people[id].about])
		P._on_map(ui, row, a.people[id].port, Words.port(ui.data, a.people[id].port))


static func _cell(table: Node, words: String, heading := false) -> void:
	var label := Label.new()
	label.text = words
	if heading:
		label.add_theme_color_override("font_color", Color(0.95, 0.8, 0.4))
	table.add_child(label)


# The four from the Fund, how they live, and what the guilty have said.
static func _friends(ui, page: Node) -> void:
	var P = _p()
	var game = ui.game
	var a: Dictionary = ui.data.after
	var s: Dictionary = After.state(game)
	if s.list[0].know.is_empty():
		return
	P._text(page, "Your friends at the Mending Fund", true)
	for id in a.friends:
		var side := _portrait(page, "face/after-" + id)
		P._text(side, a.friends[id].name, true)
		P._text(side, a.friends[id].about + " " + " ".join(Mystery.HABITS.map(func(h): return a.habits[h].values[After.habits_of(game, id)[h]])))
		for role in s.hands:
			if s.hands[role] == id:
				P._text(side, "This was %s." % a.hands.roles[role])
	for role in ["payer", "squeezer"]:
		var said: Dictionary = After.heard(game, role)
		if not said.is_empty() and s.hands[role] == "":
			P._text(page, "What you've been told about %s:" % a.hands.roles[role], true)
			for habit in said:
				P._text(page, "    " + a.habits[habit].tell[said[habit]])


static func _favours(ui, page: Node) -> void:
	var P = _p()
	var f: Dictionary = ui.data.after.favours
	P._text(page, f.title, true)
	for id in f.order:
		if After.state(ui.game).favours.has(id):
			P._text(page, "You have: " + f.list[id].keep)
		else:
			P._text(page, f.list[id].ask)
			P._on_map(ui, P._row(page), f.list[id].port, "Show %s on map" % Words.port(ui.data, f.list[id].port))
