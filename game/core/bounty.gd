# Bounty hunting (docs/plan-g24-bounty.md): take a warrant in a bar, ask after the person in other bars, fight to
# take them alive, bring them back to whoever issued it. All that is said is put together by the game.
extends RefCounted

const Bar = preload("bar.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Fight = preload("fight.gd")


static func entry(game, id: String) -> Dictionary:
	for w in game.data.bounty.warrants:
		if w.id == id:
			return w
	return {}


# The warrant this bar is offering: {} if none, or one is already in hand.
static func offered(game) -> Dictionary:
	if not Bar.here(game) or not game.warrant.is_empty() or not game.prisoner.is_empty():
		return {}
	for w in game.data.bounty.warrants:
		if w.from == game.port and game.day() - game.served.get(w.id, -1000) >= game.data.bounty.again:
			return w
	return {}


static func take(game, id: Variant) -> String:
	var w := offered(game)
	if w.is_empty() or w.id != id:
		return "no such warrant is on offer here"
	var start: int = game.rng.between("events", 0, w.hides.size() - 1)
	var other: int = (start + 1 + game.rng.between("events", 0, w.hides.size() - 2)) % w.hides.size()
	game.warrant = {"id": w.id, "day": game.day(), "start": start, "seen_a": mini(start, other), "seen_b": maxi(start, other)}
	game.events.append({"kind": "warrant_taken", "warrant": w.id})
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
		game.events.append({"kind": "sighted", "warrant": game.warrant.id})
	else:
		var i: int = entry(game, game.warrant.id).hides.find(where)
		game.warrant.seen_a = i
		game.warrant.seen_b = i
		game.events.append({"kind": "trail", "warrant": game.warrant.id, "place": where})
	return ""


static func can_confront(game) -> bool:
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
	if e.result == "won":
		game.prisoner = {"id": game.warrant.id, "day": game.warrant.day}
		game.warrant = {}
		if not Pods.has(game, "brig"):
			game.change_morale(-1)
		game.events.append({"kind": "prisoner_taken", "warrant": game.prisoner.id, "brig": Pods.has(game, "brig")})
	else:
		game.warrant.start = (game.warrant.start + 1) % entry(game, game.warrant.id).hides.size()
		game.events.append({"kind": "got_away", "warrant": game.warrant.id})


static func can_deliver(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and not game.prisoner.is_empty() and entry(game, game.prisoner.id).from == game.port


static func pay_for(game) -> int:
	var full: int = game.data.bounty.pay * game.difficulty.pay / 100
	return full / 2 if game.day() > game.prisoner.day + game.data.bounty.days else full


static func deliver(game) -> String:
	if not can_deliver(game):
		return "there is nobody to hand over here"
	var id: String = game.prisoner.id
	var pay := pay_for(game)
	game.cash += pay
	game.served[id] = game.day()
	game.prisoner = {}
	game.events.append({"kind": "delivered_up", "warrant": id, "amount": pay})
	return ""


# On coming into port: someone held in the bunk room, with no brig, may get loose.
static func arrive(game) -> void:
	if game.prisoner.is_empty() or Pods.has(game, "brig") or game.roll() > game.data.bounty.escape:
		return
	var id: String = game.prisoner.id
	var w := entry(game, id)
	var here: int = w.hides.find(game.port)
	var start: int = here if here >= 0 else 0
	game.warrant = {"id": id, "day": game.day(), "start": start, "seen_a": start, "seen_b": start}
	game.prisoner = {}
	game.events.append({"kind": "escaped", "warrant": id})


# A warrant nobody has served in time is withdrawn.
static func expire(game) -> void:
	if not game.warrant.is_empty() and game.day() > game.warrant.day + game.data.bounty.days:
		game.events.append({"kind": "warrant_lapsed", "warrant": game.warrant.id})
		game.served[game.warrant.id] = game.day()
		game.warrant = {}
