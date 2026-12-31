# The blade fight (docs/plan-g22-brawl.md): a small grid, two sides, three styles that beat each other in a circle.
# The Captain gives squares to move to, then commits; both sides move, then everyone with an enemy in reach strikes.
# The rules and maps are data (data/fight.json); what a fight costs or wins is the business of whoever started it.
extends RefCounted

const Upgrades = preload("upgrades.gd")
const Losses = preload("losses.gd")
const Peril = preload("peril.gd")


static func rules(game) -> Dictionary:
	return game.data.fight


# `party` is the ids of those the Captain brought (the Captain is always one); `foes` how many stand against them.
static func start(game, map: String, party: Array, foes: int, why: String) -> void:
	var r: Dictionary = rules(game)
	var field: Dictionary = r.maps[map]
	var units: Array = []
	var ids: Array = ["captain"] + party.filter(func(p): return p != "captain")
	for i in mini(ids.size(), field.party.size()):
		var who: Dictionary = r.crew[ids[i]] if r.crew.has(ids[i]) else Losses.merc(game.data, ids[i])
		var rank := rank_of(game, ids[i])
		units.append(_unit(ids[i], "us", who.style, _whole(game, ids[i]), field.party[i]))
		units[-1]["rank"] = rank
	for i in clampi(foes, 1, field.foes.size()):
		var style: String = r.foe.styles[game.rng.between("dice", 0, r.foe.styles.size() - 1)]
		units.append(_unit("foe%d" % (i + 1), "them", style, foe_strength(game, why), field.foes[i]))
	game.fight = {"map": map, "why": why, "turn": 1, "units": units, "hopeless": 0}
	if standing(game, "them") >= standing(game, "us") * 2:
		game.fight.hopeless = 1
	Peril.begin_fight(game, why)
	game.events.append({"kind": "fight_start", "map": map, "why": why, "ours": standing(game, "us"), "theirs": standing(game, "them")})


static func _unit(id: String, side: String, style: String, hp: int, at: Array) -> Dictionary:
	return {"id": id, "side": side, "style": style, "hp": hp, "max": hp, "pos": [int(at[0]), int(at[1])], "plan": [], "gone": false}


# The person behind a unit, for the telling: a replaced post's holder, else the unit itself.
static func _name(game, id: String) -> String:
	return game.hired.get(id, id)


# How far a fighter of the ship's has come: fights traded blows in and lived through. A newcomer starts untried.
static func rank_of(game, id: String) -> int:
	var skill: Dictionary = rules(game).skill
	var most: int = skill.merc_most if id in game.mercs else skill.names.size() - 1
	return mini(game.skill.get(game.hired.get(id, id), 0), most)


# Staying power grows evenly with rank toward the same top for everyone, so veterans are all the best sort.
static func hp_at(game, id: String, base: int, rank: int) -> int:
	var skill: Dictionary = rules(game).skill
	var top: int = skill.merc_hp if id in game.mercs else skill.top_hp
	return base + maxi(0, top - base) * rank / (skill.names.size() - 1)


# What somebody of the ship's can take when well, vest and all.
static func _whole(game, id: String) -> int:
	var who: Dictionary = rules(game).crew[id] if rules(game).crew.has(id) else Losses.merc(game.data, id)
	return hp_at(game, id, who.hp, rank_of(game, id)) * (game.data.rules.upgrades.padded_vests.hp_percent if Upgrades.has(game, "padded_vests") else 100) / 100


# The same as they are today: half, if the crew are still hurt from the last fight (Peril.begin_fight).
static func strength(game, id: String) -> int:
	return maxi(1, _whole(game, id) / 2) if id != "captain" and Peril.tired(game) else _whole(game, id)


static func foe_strength(game, why: String) -> int:
	var set: Dictionary = Peril.by_setting(game)
	return (rules(game).foe.hp * (set.prize_hp if why in ["prize", "boarding"] else set.foe_hp) + 50) / 100


# Those who traded blows and are still alive have learned something. Run after the deaths are known.
static func learn(game, e: Dictionary) -> void:
	for id in e.fought:
		var who: String = Losses.holder(game, id) if game.data.crew.has(id) else id
		if who == "" or who in game.dead or not game.ending.is_empty():
			continue
		var before := rank_of(game, id)
		game.skill[who] = game.skill.get(who, 0) + 1
		var now := rank_of(game, id)
		if now > before:
			game.events.append({"kind": "skill_up", "who": who, "rank": now})


# What the Captain can order now.
static func actions(game) -> Array:
	var out: Array = []
	for i in game.fight.units.size():
		if game.fight.units[i].side != "us":
			continue
		for cell in moves(game, i):
			out.append({"type": "fight_move", "who": i, "cell": cell})
		if can_leave(game, i):
			out.append({"type": "fight_leave", "who": i})
	out.append({"type": "fight_go"})
	return out


static func up(unit: Dictionary) -> bool:
	return unit.hp > 0 and not unit.gone


static func standing(game, side: String) -> int:
	return game.fight.units.filter(func(u): return u.side == side and up(u)).size()


static func _total(game, side: String) -> int:
	return game.fight.units.filter(func(u): return u.side == side).size()


# "." floor, "#" wall or fixture, "h" raised ground, "D" a way out.
static func tile(game, cell: Array) -> String:
	var rows: Array = rules(game).maps[game.fight.map].rows
	if cell[1] < 0 or cell[1] >= rows.size() or cell[0] < 0 or cell[0] >= rows[cell[1]].length():
		return "#"
	return rows[cell[1]][cell[0]]


static func at(game, cell: Array) -> int:
	for i in game.fight.units.size():
		var u: Dictionary = game.fight.units[i]
		if up(u) and u.pos == cell:
			return i
	return -1


static func distance(a: Array, b: Array) -> int:
	return absi(a[0] - b[0]) + absi(a[1] - b[1])


# The squares unit `i` can reach this turn: a walk that does not cross walls or enemies, ending on an empty square
# no friend has already been sent to.
static func moves(game, i: int) -> Array:
	if i < 0 or i >= game.fight.units.size() or not up(game.fight.units[i]):
		return []
	var mover: Dictionary = game.fight.units[i]
	var seen: Array = [mover.pos]
	var edge: Array = [mover.pos]
	var out: Array = []
	for step in rules(game).styles[mover.style].move:
		var next: Array = []
		for cell in edge:
			for way in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var to: Array = [cell[0] + way[0], cell[1] + way[1]]
				if to in seen or tile(game, to) == "#":
					continue
				var there: int = at(game, to)
				if there >= 0 and game.fight.units[there].side != mover.side:
					continue
				seen.append(to)
				next.append(to)
				if there < 0 and not game.fight.units.any(func(u): return u != mover and u.side == mover.side and u.plan == to):
					out.append(to)
		edge = next
	return out


static func can_leave(game, i: int) -> bool:
	if i < 0 or i >= game.fight.units.size():
		return false
	var u: Dictionary = game.fight.units[i]
	return u.side == "us" and up(u) and tile(game, u.pos) == "D" and game.fight.get("doomed", 0) != 1


static func order(game, who: Variant, cell: Variant) -> String:
	if not who is int or who < 0 or who >= game.fight.units.size() or game.fight.units[who].side != "us" or not cell is Array or not cell in moves(game, who):
		return "nobody can be sent there"
	game.fight.units[who].plan = cell.duplicate()
	return ""


static func leave(game, who: Variant) -> String:
	if not who is int or not can_leave(game, who):
		return "there is no way out from there"
	game.fight.units[who].gone = true
	game.events.append({"kind": "fight_left", "who": _name(game, game.fight.units[who].id)})
	if game.fight.units[who].id == "captain":
		_end(game, "fled")
	return ""


# How much `a` would do to `b` before the die.
static func force(game, a: Dictionary, b: Dictionary, held: bool) -> int:
	var r: Dictionary = rules(game)
	var n: int = r.strike
	if r.styles[a.style].beats == b.style:
		n += 1
	elif r.styles[b.style].beats == a.style and a.get("rank", 0) < r.skill.master:
		n -= 1
	if a.get("rank", 0) >= r.skill.edge:
		n += 1
	if tile(game, a.pos) == "h":
		n += 1
	if b.style == "guard" and held:
		n -= 1
	return maxi(0, n)


# Whom unit `i` would strike from where it stands: the one it does best against, then the weakest.
static func target(game, i: int) -> int:
	var me: Dictionary = game.fight.units[i]
	var best := -1
	var score := -1000
	for j in game.fight.units.size():
		var them: Dictionary = game.fight.units[j]
		if them.side == me.side or not up(them) or distance(me.pos, them.pos) > rules(game).styles[me.style].reach:
			continue
		var s: int = force(game, me, them, false) * 100 - them.hp
		if s > score:
			best = j
			score = s
	return best


static func go(game) -> String:
	var units: Array = game.fight.units
	_plan_foes(game)
	var from: Array = units.map(func(u): return u.pos.duplicate())
	var order_of: Array = range(units.size())
	order_of.sort_custom(func(a, b):     # the quick first; the Captain's side breaks a tie
		var ma: int = rules(game).styles[units[a].style].move * 2 + (1 if units[a].side == "us" else 0)
		var mb: int = rules(game).styles[units[b].style].move * 2 + (1 if units[b].side == "us" else 0)
		return ma > mb or ma == mb and a < b)
	for i in order_of:
		var u: Dictionary = units[i]
		if up(u) and not u.plan.is_empty() and at(game, u.plan) < 0:
			u.pos = u.plan
		u.plan = []
	var hits: Array = []
	for i in units.size():
		if not up(units[i]):
			continue
		var j := target(game, i)
		if j < 0:
			continue
		var die: int = game.rng.between("dice", 1, 6)
		var n: int = force(game, units[i], units[j], units[j].pos == from[j]) + (1 if die >= 5 else 0)
		hits.append([i, j, n])
	for hit in hits:
		var struck: Dictionary = units[hit[1]]
		var was: bool = up(struck)
		struck.hp = maxi(0, struck.hp - hit[2])
		units[hit[0]]["fought"] = 1
		struck["fought"] = 1
		game.events.append({"kind": "fight_hit", "who": _name(game, units[hit[0]].id), "whom": _name(game, struck.id), "at": struck.id, "n": hit[2], "down": was and struck.hp == 0})
	game.fight.turn += 1
	Peril.tire_out(game)
	_slip_out(game)
	_judge(game)
	return ""


# Each foe, in turn, takes the square that lets it strike best; with nobody to reach it closes on the nearest.
static func _plan_foes(game) -> void:
	var units: Array = game.fight.units
	var ours: Array = units.filter(func(u): return u.side == "us" and up(u))
	for i in units.size():
		var me: Dictionary = units[i]
		if me.side != "them" or not up(me) or ours.is_empty():
			continue
		var best: Array = []
		var score := -100000
		if i == game.fight.get("mark", -1) and running(game):
			for cell in [me.pos] + moves(game, i):
				var s: int = -_to_door(game, cell)
				if s > score:
					best = cell
					score = s
			me.plan = [] if best == me.pos else best
			continue
		for cell in [me.pos] + moves(game, i):
			var near := 1000
			var strike := 0
			for them in ours:
				var d: int = distance(cell, them.pos)
				near = mini(near, d)
				if d <= rules(game).styles[me.style].reach:
					var trial: Dictionary = me.duplicate()
					trial.pos = cell
					strike = maxi(strike, force(game, trial, them, false) * 10 - them.hp)
			var s: int = (1000 + strike) if strike > 0 else -near * 10
			s += 5 if tile(game, cell) == "h" else 0
			if s > score:
				best = cell
				score = s
		me.plan = [] if best == me.pos else best


# The person wanted makes for a door once badly hurt, or once left alone.
static func running(game) -> bool:
	var mark: Dictionary = game.fight.units[game.fight.mark]
	return mark.hp * 2 <= mark.max or standing(game, "them") == 1


static func _to_door(game, cell: Array) -> int:
	var rows: Array = rules(game).maps[game.fight.map].rows
	var best := 1000
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "D":
				best = mini(best, distance(cell, [x, y]))
	return best


# Out of the door they go, unless one of yours is next to them.
static func _slip_out(game) -> void:
	if not game.fight.has("mark"):
		return
	var mark: Dictionary = game.fight.units[game.fight.mark]
	if not up(mark) or not running(game) or tile(game, mark.pos) != "D":
		return
	if game.fight.units.any(func(u): return u.side == "us" and up(u) and distance(u.pos, mark.pos) == 1):
		return
	mark.gone = true


static func _judge(game) -> void:
	var captain: Dictionary = game.fight.units[0]
	if captain.hp <= 0 or standing(game, "us") * 2 < _total(game, "us") - _gone(game):
		_end(game, "lost")
	elif game.fight.has("mark") and game.fight.units[game.fight.mark].gone:
		_end(game, "slipped")
	elif game.fight.has("mark") and game.fight.units[game.fight.mark].hp == 0:
		_end(game, "won")
	elif not game.fight.has("mark") and standing(game, "them") * 2 < _total(game, "them"):
		_end(game, "won")
	elif game.fight.turn > rules(game).turns:
		_end(game, "broken_up")


static func _gone(game) -> int:
	return game.fight.units.filter(func(u): return u.side == "us" and u.gone).size()


# The fight is over. "hurt" names the worst hurt of those the Captain brought, or "" when nobody was touched.
static func _end(game, result: String) -> void:
	var worst := ""
	var share := 1.0
	for u in game.fight.units:
		if u.side == "us" and float(u.hp) / u.max < share:
			share = float(u.hp) / u.max
			worst = u.id
	var why: String = game.fight.why
	var fought: Array = game.fight.units.filter(func(u): return u.side == "us" and u.has("fought")).map(func(u): return u.id)
	var party: Array = game.fight.units.filter(func(u): return u.side == "us").map(func(u): return u.id)
	var down: Array = game.fight.units.filter(func(u): return u.side == "us" and u.hp == 0).map(func(u): return u.id)
	var hopeless: bool = game.fight.get("hopeless", 0) == 1
	var extra := {"tired": game.fight.get("tired", 0), "end": game.fight.get("end", "")}
	if game.fight.get("doomed", 0) == 1:
		result = "lost"
		down = party.duplicate()
	game.fight = {}
	game.events.append({"kind": "fight_end", "result": result, "why": why, "hurt": worst, "share": int(share * 100), "down": down, "party": party, "hopeless": hopeless, "fought": fought, "tired": extra.tired, "end": extra.end})
