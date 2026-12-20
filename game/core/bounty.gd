# Bounty hunting (docs/plan-g24-bounty.md): take a warrant in a bar, ask after the person in other bars, fight to
# take them alive, bring them back to whoever issued it. All that is said is put together by the game.
extends RefCounted

const Bar = preload("bar.gd")
const Career = preload("career.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Fight = preload("fight.gd")
const Notices = preload("notices.gd")

# Warrants, and the unlawful contracts that run on the same trail (docs/plan-g27-contracts-and-relics.md).
const KINDS := ["", "snatch", "mark"]


static func kind(w: Dictionary) -> String:
	return w.get("kind", "")


# The warrant as it stands now. Once one has been closed, the next to come round is somebody else: a new name, crime
# and hiding places, worked out from how often it has been closed, so nothing more need be saved.
static func entry(game, id: String) -> Dictionary:
	var all: Array = game.data.bounty.warrants
	for h in all.size():
		if all[h].id == id:
			var n: int = game.times.get(id, 0)
			return all[h] if n == 0 else _next(game, all[h], h, n)
	return {}


static func _next(game, w: Dictionary, h: int, n: int) -> Dictionary:
	var rules: Dictionary = game.data.bounty
	var out: Dictionary = w.duplicate()
	var grade: String = kind(w) if kind(w) != "" else "command" if w.get("command", false) else ("petty" if w.pay <= 1000 else ("pirate" if w.again >= 150 else "serious"))
	out.name = "%s %s" % [rules.first_names[(h * 3 + n * 7) % rules.first_names.size()], rules.last_names[(h * 5 + n * 11) % rules.last_names.size()]]
	if grade == "command":
		out.name = "Commander " + out.name
	out.crime = rules.crimes[grade][(h + n) % rules.crimes[grade].size()]
	var near: Array = []
	for place in w.hides + [w.from]:
		var system: String = game.data.system_of(place)
		if not system in near:
			near.append(system)
	var pool: Array = game.data.ports.keys().filter(func(port): return port != w.from and game.data.system_of(port) in near and game.data.ports[port].kind in game.data.bar.kinds)
	if pool.size() >= 3:
		out.hides = range(3).map(func(i): return pool[(h + n * 2 + i) % pool.size()])
	return out


static func _close(game, id: String) -> void:
	game.served[id] = game.day()
	game.times[id] = game.times.get(id, 0) + 1


# Is the ship fit to hold this one? Anyone worth real money needs a brig.
static func can_hold(game, w: Dictionary) -> bool:
	if kind(w) == "mark":
		return not game.mercs.is_empty()      # nobody else aboard will do that work
	return not w.get("brig", false) or Pods.has(game, "brig")


# What this bar is offering of one kind: the best the ship can take, else one it could with what it lacks. {} if none, or one is in hand.
static func offered(game, which := "") -> Dictionary:
	var best := listing(game, which)
	if best.is_empty() or best.get("command", false) or Notices.shows(game, which):      # Command's own is a choice, never held back
		return best
	return {}


# What is on this bar's books, whether or not it is being talked of just now.
static func listing(game, which := "") -> Dictionary:
	if which != "" and game.chapter.is_empty():      # no unlawful work while the first chapter is still being told
		return {}
	if not Bar.here(game) or not game.warrant.is_empty() or not game.prisoner.is_empty():
		return {}
	var best := {}
	for listed in game.data.bounty.warrants:
		if kind(listed) != which or listed.from != game.port or game.day() - game.served.get(listed.id, -1000) < listed.again:
			continue
		var w := entry(game, listed.id)
		if not game.lanes_open() and game.data.system_of(w.from) != "grenzstern":
			continue
		if best.is_empty() or (can_hold(game, w) and (not can_hold(game, best) or w.pay > best.pay)):
			best = w
	return best


# A warrant on one of Command's own: the Captain may tell them.
static func can_report(game) -> bool:
	return offered(game).get("command", false)


static func report(game) -> String:
	if not can_report(game):
		return "there is nothing to tell"
	var id: String = offered(game).id
	var who: String = offered(game).name
	game.cash += game.data.bounty.report - Career.repay(game, game.data.bounty.report)
	_close(game, id)
	game.change_standing({"haldmark": 1, "syndicates": -1})
	game.events.append({"kind": "warrant_reported", "warrant": id, "name": who, "amount": game.data.bounty.report})
	return ""


static func take(game, id: Variant) -> String:
	var w := {}
	for which in KINDS:
		var found := offered(game, which)
		if not found.is_empty() and found.id == id:
			w = found
	if w.is_empty():
		return "no such warrant is on offer here"
	if not can_hold(game, w):
		return "nobody will give you that one as the ship is"
	var start: int = game.rng.between("events", 0, w.hides.size() - 1)
	var other: int = (start + 1 + game.rng.between("events", 0, w.hides.size() - 2)) % w.hides.size()
	game.warrant = {"id": w.id, "day": game.day(), "start": start, "seen_a": mini(start, other), "seen_b": maxi(start, other)}
	game.events.append({"kind": "warrant_taken", "warrant": w.id, "name": entry(game, w.id).name})
	return ""


# Where they are today. They move on every so often, so slowness costs.
static func place(game) -> String:
	var w := entry(game, game.warrant.id)
	return w.hides[(game.warrant.start + (game.day() - game.warrant.day) / game.data.bounty.move_days) % w.hides.size()]


static func can_ask(game) -> bool:
	return Bar.here(game) and not game.warrant.is_empty() and not game.visit.has("asked") and game.cash >= game.data.bounty.ask


static func ask(game) -> String:
	if not can_ask(game):
		return "there is nobody to ask here now"
	Money.pay(game, game.data.bounty.ask)
	game.visit["asked"] = 1
	var where := place(game)
	if where == game.port:
		game.visit["sighted"] = 1
		game.events.append({"kind": "sighted", "warrant": game.warrant.id, "name": entry(game, game.warrant.id).name})
	else:
		var i: int = entry(game, game.warrant.id).hides.find(where)
		game.warrant.seen_a = i
		game.warrant.seen_b = i
		game.events.append({"kind": "trail", "warrant": game.warrant.id, "name": entry(game, game.warrant.id).name, "place": where})
	return ""


static func can_confront(game) -> bool:
	if game.passenger.has("id") and not game.passenger.has("done") and not game.warrant.is_empty() and entry(game, game.warrant.id).get("brig", false):
		return false       # the brig is taken
	return Bar.here(game) and not game.warrant.is_empty() and game.visit.has("sighted")


static func confront(game) -> String:
	if not can_confront(game):
		return "there is nobody here to take"
	var w := entry(game, game.warrant.id)
	Fight.start(game, Bar.room(game), Bar.party(game), 1 + w.with, "warrant")
	game.fight["mark"] = game.fight.units.size() - 1 - w.with     # the first of the strangers
	return ""


# What the fight settles. Missing them sends them somewhere else.
static func after(game, e: Dictionary) -> void:
	Bar.after(game, e)
	if not game.ending.is_empty() or game.warrant.is_empty():
		return
	game.visit.erase("sighted")
	if e.result == "won" and kind(entry(game, game.warrant.id)) != "":
		_unlawful(game)
	elif e.result == "won":
		game.prisoner = {"id": game.warrant.id, "day": game.warrant.day}
		game.warrant = {}
		if not Pods.has(game, "brig"):
			game.change_morale(-1)
		game.events.append({"kind": "prisoner_taken", "warrant": game.prisoner.id, "name": entry(game, game.prisoner.id).name, "brig": Pods.has(game, "brig")})
	else:
		game.warrant.start = (game.warrant.start + 1) % entry(game, game.warrant.id).hides.size()
		game.events.append({"kind": "got_away", "warrant": game.warrant.id, "name": entry(game, game.warrant.id).name})


# Taking or killing somebody nobody has a warrant for: it is seen, and the crew do not like it.
static func _unlawful(game) -> void:
	var w := entry(game, game.warrant.id)
	game.prisoner = {"id": game.warrant.id, "day": game.warrant.day}     # for a killing, only a fee waiting to be claimed
	game.warrant = {}
	game.change_morale(-1)
	game.change_standing({game.data.ports[game.port].faction: -1}, true)
	game.events.append({"kind": "marked" if kind(w) == "mark" else "snatched", "warrant": w.id, "name": w.get("name", entry(game, w.id).name)})


static func can_deliver(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and not game.prisoner.is_empty() and entry(game, game.prisoner.id).from == game.port


# What a warrant is worth on this game's setting, if delivered in time.
static func offer_pay(game, w: Dictionary) -> int:
	return w.pay * game.difficulty.pay / 100 * (Career.warrant_percent(game) if kind(w) == "" else Career.kind_percent(game, kind(w))) / 100


static func pay_for(game) -> int:
	var w := entry(game, game.prisoner.id)
	var full: int = offer_pay(game, w)
	return full / 2 if game.day() > game.prisoner.day + w.get("days", game.data.bounty.days) else full


static func deliver(game) -> String:
	if not can_deliver(game):
		return "there is nobody to hand over here"
	var id: String = game.prisoner.id
	var pay := pay_for(game)
	var who: String = entry(game, id).name
	var sort: String = "fee_paid" if kind(entry(game, id)) == "mark" else "delivered_up"
	var command: bool = entry(game, id).get("command", false)
	game.cash += pay - Career.repay(game, pay)     # the advance, and a brig on payments
	_close(game, id)
	game.prisoner = {}
	game.events.append({"kind": sort, "warrant": id, "name": who, "amount": pay})
	if command:
		game.change_standing({"haldmark": -2}, true)      # Command does not forget who sold its officer
	return ""


# On coming into port: someone held in the bunk room, with no brig, may get loose.
static func arrive(game) -> void:
	if game.prisoner.is_empty() or kind(entry(game, game.prisoner.id)) == "mark" or Pods.has(game, "brig") or game.roll() > game.data.bounty.escape:
		return
	var id: String = game.prisoner.id
	var w := entry(game, id)
	var here: int = w.hides.find(game.port)
	var start: int = here if here >= 0 else 0
	game.warrant = {"id": id, "day": game.day(), "start": start, "seen_a": start, "seen_b": start}
	game.prisoner = {}
	game.events.append({"kind": "escaped", "warrant": id, "name": entry(game, id).name})


# A warrant nobody has served in time is withdrawn.
static func expire(game) -> void:
	if not game.warrant.is_empty() and game.day() > game.warrant.day + entry(game, game.warrant.id).get("days", game.data.bounty.days):
		game.events.append({"kind": "warrant_lapsed", "warrant": game.warrant.id, "name": entry(game, game.warrant.id).name})
		_close(game, game.warrant.id)
		game.warrant = {}
