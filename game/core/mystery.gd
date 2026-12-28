# Part 2's mystery (docs/plan-g64-part-two.md): who is behind the attacks. A pure function of the seed: no game state, no dice.
# Eight suspects answer four yes-or-no questions, always with an even number of 1s, so any two differ in at least two answers:
# three clues leave exactly one. Four people of the Fund have three habits by the same rule: two leave exactly one.
extends RefCounted

const Rng = preload("rng.gd")

const FORMAT := 1
const FACTS := ["yard", "bank", "orders", "lanes"]
const HABITS := ["pen", "hours", "cup"]


# The ids in an order fixed by the seed and the name of the shuffle.
static func _shuffled(ids: Array, game_seed: int, salt: String) -> Array:
	var keyed: Array = ids.map(func(id): return [Rng._fnv1a("%d:part2:%s:%s" % [game_seed, salt, id]), id])
	keyed.sort()
	return keyed.map(func(k): return k[1])


# Every answer sheet of n questions with an even number of 1s.
static func _sheets(n: int) -> Array:
	var out: Array = []
	for bits in 1 << n:
		var sheet: Array = range(n).map(func(i): return (bits >> i) & 1)
		if sheet.reduce(func(a, b): return a + b) % 2 == 0:
			out.append(sheet)
	return out


static func _deal(ids: Array, questions: Array, game_seed: int, salt: String) -> Dictionary:
	var sheets: Array = _sheets(questions.size())
	var order: Array = _shuffled(range(sheets.size()), game_seed, salt)
	var out := {}
	for i in ids.size():
		out[ids[i]] = {}
		for q in questions.size():
			out[ids[i]][questions[q]] = sheets[order[i]][q]
	return out


# The whole truth. `taken`: the leader the Captain took in chapter 4, who is never a suspect ("" if none).
static func make(people: Array, friends: Array, game_seed: int, taken := "") -> Dictionary:
	var pool: Array = people.filter(func(id): return id != taken)
	var cast: Array = _shuffled(pool, game_seed, "cast").slice(0, 8)
	cast.sort()
	var guilty: Array = _shuffled(cast, game_seed, "guilty").slice(0, 4)
	var roles := {}
	for i in 4:
		roles[guilty[i]] = "willing" if i < 2 else "squeezed"
	# One of each sort in the first two incidents, and one of each in the last two: neither handler can be known before the third.
	var order: Array = _shuffled([guilty[0], guilty[2]], game_seed, "first") + _shuffled([guilty[1], guilty[3]], game_seed, "last")
	var hands: Array = _shuffled(friends, game_seed, "hands").slice(0, 2)
	var tells := {}                 # the habit each guilty suspect noticed: never the same one twice about the same handler
	for pair in [[guilty[0], guilty[1]], [guilty[2], guilty[3]]]:
		var habits: Array = _shuffled(HABITS, game_seed, "habit:" + pair[0])
		tells[pair[0]] = habits[0]
		tells[pair[1]] = habits[1]
	return {"format": FORMAT, "facts": _deal(cast, FACTS, game_seed, "facts"), "roles": roles, "order": order,
		"habits": _deal(friends, HABITS, game_seed, "habits"), "payer": hands[0], "squeezer": hands[1], "tells": tells}


# Who could it still be? It is given only what the player can read: everyone's open answers, and the answers the clues gave.
static func fits(sheets: Dictionary, known: Dictionary) -> Array:
	return sheets.keys().filter(func(id): return known.keys().all(func(q): return sheets[id][q] == known[q]))


# ---- The money puzzles: five lines, one right. Every other line breaks exactly one of the three rules that the scene tells. ----

const WRONG := {"ledger": ["sum", "sum", "when", "note"], "policies": ["sum", "sum", "when", "note"], "cipher": ["sum", "sum", "when", "berth"], "accounts": ["sum", "sum", "when", "note"]}


static func puzzle(kind: String, game_seed: int) -> Array:
	var pick := func(salt: String, low: int, high: int) -> int:
		return low + Rng._fnv1a("%d:part2:%s:%s" % [game_seed, kind, salt]) % (high - low + 1)
	var out: Array = []
	for i in 5:
		out.append(_line(kind, "" if i == 0 else WRONG[kind][i - 1], func(salt, low, high): return pick.call("%d:%s" % [i, salt], low, high)))
	return _shuffled(range(5), game_seed, "lines:" + kind).map(func(i): return out[i])


# One line, broken in the way named ("" for the right one).
static func _line(kind: String, broken: String, pick: Callable) -> Dictionary:
	var off: int = pick.call("off", 1, 5) if broken == "sum" else 0
	var note: int = 1 if broken == "note" else 0
	match kind:
		"ledger":           # paid before the attack, split evenly among six, and no name against it
			return {"days": -pick.call("day", 1, 6) if broken == "when" else pick.call("day", 2, 9), "sum": 6 * pick.call("sum", 210, 690) + off, "note": note}
		"policies":         # bought in the last week, for exactly double, and not claimed on
			var worth: int = 50 * pick.call("worth", 40, 160)
			return {"days": pick.call("day", 20, 90) if broken == "when" else pick.call("day", 2, 6), "worth": worth, "cover": worth * 2 - 50 * off * 3, "note": note}
		"cipher":           # after the 9th, one of twelve berths, and the sum is right
			var crates: int = pick.call("crates", 6, 19)
			var price: int = 5 * pick.call("price", 9, 38)
			return {"day": pick.call("day", 2, 8) if broken == "when" else pick.call("day", 11, 28), "berth": pick.call("berth", 13, 19) if broken == "berth" else pick.call("berth", 1, 12),
				"crates": crates, "price": price, "total": crates * price + 10 * off, "note": 0}
		_:                  # a tenth kept exactly, passed on inside three days, and the account shut
			var sum: int = 100 * pick.call("sum", 21, 88)
			return {"days": pick.call("day", 8, 30) if broken == "when" else pick.call("day", 1, 3), "in": sum, "out": sum - sum / 10 - 30 * off, "note": note}


# Read as the player would, from the line alone.
static func is_right(kind: String, l: Dictionary) -> bool:
	return rules_kept(kind, l).all(func(kept): return kept)


static func rules_kept(kind: String, l: Dictionary) -> Array:
	match kind:
		"ledger":
			return [l.days > 0, l.sum % 6 == 0, l.note == 0]
		"policies":
			return [l.days <= 7, l.cover == l.worth * 2, l.note == 0]
		"cipher":
			return [l.day > 9, l.crates * l.price == l.total, l.berth <= 12]
	return [l.days <= 3, l.in - l.out == l.in / 10, l.note == 0]


# Is a case read from a save whole?
static func good(c: Variant, people: Array, friends: Array) -> bool:
	if not (c is Dictionary and c.get("format") == FORMAT and c.has_all(["facts", "roles", "order", "habits", "payer", "squeezer", "tells"])):
		return false
	return c.facts is Dictionary and c.facts.size() == 8 and c.facts.keys().all(func(id): return id in people and c.facts[id] is Dictionary and FACTS.all(func(q): return c.facts[id].get(q) in [0, 1])) \
		and c.roles is Dictionary and c.roles.size() == 4 and c.roles.keys().all(func(id): return c.facts.has(id) and c.roles[id] in ["willing", "squeezed"]) \
		and c.order is Array and c.order.size() == 4 and c.order.all(func(id): return c.roles.has(id)) \
		and c.habits is Dictionary and c.habits.size() == friends.size() and c.habits.keys().all(func(id): return id in friends and c.habits[id] is Dictionary and HABITS.all(func(q): return c.habits[id].get(q) in [0, 1])) \
		and c.payer in friends and c.squeezer in friends and c.tells is Dictionary and c.roles.keys().all(func(id): return c.tells.get(id) in HABITS)
