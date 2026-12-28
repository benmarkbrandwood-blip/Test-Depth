# The words for Part 2 (docs/plan-g64-part-two.md). Everything said is in data/after.json; this puts it together.
extends RefCounted


static func _scene(data, at: int, n: int) -> Dictionary:
	return data.after.finale[n] if at < 0 else data.after.incidents[at].scenes[n]


# The name of the friend who did the paying, wherever a line needs it.
static func paid(data, text: String, who: String) -> String:
	return text.replace("{payer}", data.after.friends[who].name if who != "" else "")


static func event(data, e: Dictionary) -> String:
	var a: Dictionary = data.after
	match e.kind:
		"after_begun":
			return "\n\n".join(a.opening.lines) + "\n\n" + a.advance_said % a.advance
		"after_terms":
			return a.terms.choices[e.choice].said
		"after_said":
			var s := _scene(data, e.at, e.scene)
			var out: String = paid(data, s.choices[e.choice].said, e.get("who", ""))
			if s.get("done", "") != "":
				out += " " + s.done
			return out
		"after_failed":
			return _scene(data, e.at, e.scene).choices[e.choice].failed
		"after_under":
			return "You put the lights out and go under. Somebody up there is listening." if e.fin == 1 else "You put the lights out and go under, below the line of buoys."
		"after_line":
			var s: Dictionary = a.incidents[e.at].scenes.filter(func(x): return x.has("puzzle"))[0]
			return s.right if e.ok == 1 else s.wrong
		"after_clue":
			var s: Dictionary = a.incidents[e.at].scenes.filter(func(x): return x.fact == e.fact)[0]
			return s.clue[e.value] + (" " + s[e.way] if e.way != "" else "") + "\n\n" + a.expenses_said % a.expenses
		"after_wrong":
			return "%s\n\n%s" % [a.people[e.suspect].wrong, a.wrong_said]
		"after_right":
			return "%s\n\n%s\n\n%s" % [a.people[e.suspect][e.role], a.tell_intro, a.habits[e.habit].tell[e.value]]
		"after_settled":
			return "%s You're paid %d cr." % [a.settle[e.role][e.choice].said, e.amount]
		"after_mended":
			return a.incidents[e.at].mended + "\n\n" + a.asides[e.at]
		"after_opens":
			return a.incidents[e.at].opens
		"after_face":
			var name: String = a.friends[e.who].name
			if e.ok == 0:
				return a.hands.wrong.replace("{name}", name)
			return a.friends[e.who][e.role] + "\n\n" + a.hands[e.role + "_after"].replace("{name}", name)
		"after_way":
			return a.hands.both
		"after_over":
			return "You're paid %d cr, from all of them, in an envelope that everybody's signed." % e.amount
		"after_favour":
			return "%s\n\n%s" % [a.favours.list[e.moon].said, a.favours.list[e.moon].keep]
	return ""


static func action(game, a: Dictionary) -> String:
	var After = load("res://core/after.gd")
	var d: Dictionary = game.data.after
	match a.type:
		"carry_on":
			return d.question.yes
		"after_terms":
			return d.terms.choices[a.choice].label
		"after_do":
			var c: Dictionary = After.scene(game).choices[a.choice]
			return c.label + (" (%d cr)" % c.cash if c.get("cash", 0) > 0 else "")
		"after_line":
			return line(After.scene(game), After.puzzle(game)[a.line])
		"after_name":
			return "Tell %s that you know what they did" % d.people[a.who].name
		"after_settle":
			return After.choices(game)[a.choice].label
		"after_face":
			return "%s was %s" % [d.friends[a.who].name, d.hands.roles[a.role]]
		"after_favour":
			var f: Dictionary = d.favours.list[a.moon]
			return "Sit with Hollow for a while" if f.good == "" else "Hand over the %s, for %s" % [game.data.goods[f.good].name.to_lower(), game.data.moons.moons[a.moon].name]
	return ""


# A line of a money puzzle, as it is written on the page.
static func line(s: Dictionary, l: Dictionary) -> String:
	var parts: Dictionary = l.duplicate()
	parts["note"] = s.notes[l.note]
	if l.has("days"):
		parts["when"] = "%d day%s %s the attack" % [absi(l.days), "" if absi(l.days) == 1 else "s", "before" if l.days > 0 else "after"]
		parts["later"] = "%d day%s later" % [l.days, "" if l.days == 1 else "s"]
	if l.has("day"):
		var end: String = "th" if l.day in [11, 12, 13] else {1: "st", 2: "nd", 3: "rd"}.get(int(l.day) % 10, "th")
		parts["date"] = "%d%s" % [l.day, end]
	return s.line.format(parts).strip_edges()
