# Who dies, and who is signed on after (docs/plan-g22-brawl.md). A death can only come from a lost fight against twice
# your number or more. Mercenaries who came go first. None of the ship's own die before the spy case is closed; after
# it a post can stand empty until it is filled at a bar.
extends RefCounted

const Verdict = preload("verdict.gd")
const Money = preload("money.gd")


# Who stands in a post: "" when nobody does.
static func holder(game, post: String) -> String:
	if game.hired.has(post):
		return game.hired[post]
	return "" if post in game.gone else post


static func after(game, e: Dictionary) -> void:
	if e.result != "lost" or not e.hopeless or not game.ending.is_empty():
		return
	var deaths: Array = e.down.filter(func(_id): return game.roll() <= game.data.fight.dies)
	var shields: Array = e.party.filter(func(id): return id in game.mercs)
	shields.sort_custom(func(x, y): return x in e.down and not y in e.down)     # the fallen before the standing
	for id in deaths:
		if not shields.is_empty():
			var merc_id: String = shields.pop_front()
			game.mercs.erase(merc_id)
			game.dead.append(merc_id)
			if e.hurt == merc_id:
				e.hurt = ""
			game.events.append({"kind": "died", "post": "", "who": merc_id})
			continue
		if game.chapter.is_empty() or not (id == "captain" or game.data.crew.has(id)):
			continue
		if id == "captain":
			Verdict.close(game, "fell")
			return
		var who := holder(game, id)
		game.dead.append(who)
		game.hired[id] = ""
		if not id in game.gone:
			game.gone.append(id)
		if e.hurt == id:
			e.hurt = ""
		game.change_morale(-1)
		game.events.append({"kind": "died", "post": id, "who": who})


static func empty_posts(game) -> Array:
	return game.data.crew.keys().filter(func(p): return game.hired.get(p, p) == "")


# Who would sign on for a post: whoever Command had in mind; if both are gone, a mercenary already aboard.
static func looking(game, post: String) -> Array:
	var named: Array = game.data.replacements[post].candidates.filter(func(c): return not c.id in game.hired.values() and not c.id in game.dead)
	return named if not named.is_empty() else game.data.bar.mercs.filter(func(c): return c.id in game.mercs)


static func sign_on(game, post: Variant, candidate: Variant) -> String:
	if not post is String or not post in empty_posts(game) or not looking(game, post).any(func(c): return c.id == candidate):
		return "nobody like that is looking for a berth"
	game.mercs.erase(candidate)
	game.hired[post] = candidate
	game.events.append({"kind": "signed", "post": post, "who": candidate})
	return ""


static func merc(data, id: String) -> Dictionary:
	for c in data.bar.mercs:
		if c.id == id:
			return c
	return {}


# The mercenary looking for work in this bar just now, or "". Not every bar has one, and they move on every few days.
static func for_hire(game) -> String:
	if game.mercs.size() >= game.data.bar.merc_most:
		return ""
	var free: Array = game.data.bar.mercs.filter(func(c): return not c.id in game.mercs and not c.id in game.dead and not c.id in game.hired.values())
	var turn: int = game.game_seed % 997 + game.day() / 3 + game.data.ports.keys().find(game.port) * 7
	return "" if free.is_empty() or turn % 3 != 0 else free[turn / 3 % free.size()].id


static func hire_merc(game, who: Variant) -> String:
	if not who is String or who == "" or who != for_hire(game) or game.cash < game.data.bar.merc_fee:
		return "no mercenary here will sign for that"
	Money.pay(game, game.data.bar.merc_fee)
	game.mercs.append(who)
	game.events.append({"kind": "merc_hired", "who": who, "cost": game.data.bar.merc_fee})
	return ""
