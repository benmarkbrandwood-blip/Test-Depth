# The page before a fight the Captain starts: what is waiting, who goes, and the way in (docs/plan-g82-getting-ready.md).
extends RefCounted

const Bar = preload("res://core/bar.gd")
const Fight = preload("res://core/fight.gd")
const Losses = preload("res://core/losses.gd")
const Peril = preload("res://core/peril.gd")
const Ready = preload("res://core/ready.gd")
const Words = preload("res://ui/words.gd")


static func page(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var game = ui.game
	var move: Dictionary = ui.ready_for.duplicate()
	move["with"] = ui.ready_with
	var facing: Dictionary = Ready.facing(game, move)
	var scroll := ScrollContainer.new()
	scroll.name = "ReadyPage"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	P._text(list, "GET READY", true)
	P._text(list, Words.action(game, ui.ready_for) + ".")
	P._text(list, _waiting(facing)).name = "Waiting"
	var most: int = Bar.limit(game)
	P._text(list, "Who's going with you? You can take up to %d. Whoever goes can be hurt, or worse." % most if most >= 4 else "Who's going with you? It's a small ship, and only %d can fit through the airlock with you. Whoever goes can be hurt, or worse." % most, true)
	if facing.why == "host":
		P._text(list, "The more of you there are, the easier you are to spot. Each person after the second brings out one more guard.").name = "Crowd"
	P._text(list, _chances(Ready.odds(game, ui.ready_with, facing), ui.ready_with), true).name = "ReadyOdds"
	P._tired_note(ui, list)
	_person(ui, P, list, "captain")
	for who in Bar.companions(game):
		_person(ui, P, list, who)
	var row: Node = P._row(box)
	var go: Button = P._button(row, "Go in with %s" % _names(ui) if not ui.ready_with.is_empty() else "Go in alone", ui.go_ready)
	go.name = "ReadyGo"
	P._tint(go, P.SILENT[0], P.SILENT[1])
	P._button(row, "Not yet", ui.look_at.bind("ready_for", {})).name = "ReadyNot"


static func _waiting(facing: Dictionary) -> String:
	var n: int = facing.least
	var how: String = "one person" if n == 1 and facing.most == 1 else ("%d people" % n if n == facing.most else "%d or %d people" % [n, facing.most])
	match facing.why:
		"host":
			return "There %s on guard, and you'll have to get past them." % ("is one person" if n == 1 else "are " + how)
		"warrant":
			return "You'll be up against %s." % (how if n > 1 else "one person, on their own")
		"prize", "boarding":
			return "They may let you aboard without a fight, or they may not. If they fight, there'll be %s." % how
	return "This is a fight. You'll be up against %s." % how


static func _names(ui) -> String:
	return load("res://core/places.gd").listed(ui.ready_with.map(func(who): return name_of(ui.game, who)))


static func name_of(game, who: String) -> String:
	return Words.holder(game, who) if game.data.crew.has(who) else Losses.merc(game.data, who).name


static func _chances(odds: int, with: Array) -> String:
	var side: String = "you" if with.is_empty() else "the %d of you" % (with.size() + 1)
	if odds >= 160:
		return "Between %s, this should go your way." % side if not with.is_empty() else "This should go your way."
	if odds >= 110:
		return "You're a bit stronger than they are, if you fight it well."
	if odds >= 80:
		return "It'll be close."
	return "They're stronger than you. You'll probably lose this one."


# One row: the face, who they are, how well they fight, and whether they're coming.
static func _person(ui, P, list: Node, who: String) -> void:
	var game = ui.game
	var fight: Dictionary = game.data.fight
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	list.add_child(row)
	var id: String = game.hired.get(who, who)
	for path in ["face/" + id, "fight/" + id]:
		if ResourceLoader.exists("res://art/pic/%s.webp" % path):
			P._picture(row, path, 72, 56)
			break
	var of: Dictionary = fight.crew[who] if fight.crew.has(who) else Losses.merc(game.data, who)
	var style: Dictionary = fight.styles[of.style]
	var hurt: String = " Still hurt from the last fight." if who != "captain" and Peril.tired(game) else ""
	if who == "captain":
		P._text(row, "You. %s, %s. Can take %d.\nYou always go." % [Fight.rules(game).skill.names[Fight.rank_of(game, who)].capitalize(), style.text, Fight.strength(game, who)])
		return
	var going: bool = who in ui.ready_with
	var full: bool = ui.ready_with.size() >= Bar.limit(game)
	var pick: Button = P._button(row, "Coming" if going else "Staying", ui.ready_toggle.bind(who), full and not going)
	pick.name = "Take_" + who
	pick.custom_minimum_size.x = 96
	pick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if going:
		P._tint(pick, Color(0.13, 0.32, 0.20), Color(0.18, 0.45, 0.28))
	var post: String = game.data.crew[who].role if game.data.crew.has(who) else "Mercenary"
	P._text(row, "%s, %s. %s, %s.\nCan take %d.%s" % [name_of(game, who), post, fight.skill.names[Fight.rank_of(game, who)].capitalize(), style.text, Fight.strength(game, who), hurt])
