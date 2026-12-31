# Crew matters (docs/plan-g39-crew.md, to-do T5): small troubles among the crew that the Captain can settle. They begin by chance,
# fester if left, and a quiet word or a firm one settles them. State: game.matters = {open: {post: {kind, day, tried}}, calm: {post: until_day}, seen: day}.
# A matter begins hidden (known: false). A clue soon names a few people it could be (clue: [posts]), and looking over their rooms finds
# it (docs/plan-g79-trouble-in-the-crew.md). Found before it has festered (early: 1), a word nearly always settles it.
# Dice are a pure function of the seed and the day, so no random stream moves.
extends RefCounted

const Rng = preload("rng.gd")
const Losses = preload("losses.gd")
const Faults = preload("faults.gd")


static func roll(game, salt: String, day: int) -> int:
	return Rng._fnv1a("%d:matter:%s:%d" % [game.game_seed, salt, day]) % 100 + 1


# Reading never writes: legal_actions and the screens call these.
static func open_of(game) -> Dictionary:
	return game.matters.get("open", {})


static func calm_of(game) -> Dictionary:
	return game.matters.get("calm", {})


static func _writable(game, key: String) -> Dictionary:
	if not game.matters.has(key):
		game.matters[key] = {}
	return game.matters[key]


static func aboard(game) -> Array:
	return game.data.crew.keys().filter(func(post): return Losses.holder(game, post) != "")


static func kind_of(game, id: String) -> Dictionary:
	for k in game.data.matters.kinds:
		if k.id == id:
			return k
	return game.data.matters.kinds[0]


static func settle(game) -> void:
	var day: int = game.day()
	var cfg: Dictionary = game.data.matters
	if not game.matters.has("seen"):
		game.matters["seen"] = day
		return
	var last: int = game.matters.seen
	if day <= last:
		return
	var open: Dictionary = _writable(game, "open")
	var news: Array = []                           # what the Captain first hears of now: several days may pass at one press
	for post in open.keys():                       # a post that has changed hands has no matter left
		if Losses.holder(game, post) == "" or (open[post].has("with") and Losses.holder(game, open[post].with) == ""):
			open.erase(post)
	for d in range(maxi(last + 1, day - 8), day + 1):
		for post in open.keys():
			var m: Dictionary = open[post]
			if not m.get("known", true) and d - m.day >= 1 and d - m.day < cfg.notice_days and roll(game, "come:" + str(post), d) <= cfg.come_percent:
				m["known"] = true              # they bring it themselves, and the clock on it starts again
				m["day"] = d
				m["brought"] = 1
				news.append(post)
				game.events.append({"kind": "matter_brought", "post": post, "with": m.get("with", ""), "matter": m.kind})
			elif not m.get("known", true) and d - m.day >= cfg.notice_days:
				m["known"] = true
				news.append(post)
				game.events.append({"kind": "matter_begun", "post": post, "with": m.get("with", ""), "matter": m.kind})
			elif not m.get("known", true) and not m.has("clue") and d - m.day >= 1 + roll(game, "clue:" + str(post), m.day) % 2:
				news.append(post)
				_give_clue(game, post, m)
			if (d - m.day) % cfg.fester_every == 0 and d > m.day and not post in news:
				game.change_morale(-1)
				if m.get("known", true):
					game.events.append({"kind": "matter_festers", "post": post, "with": m.get("with", ""), "matter": m.kind})
				else:
					game.events.append({"kind": "matter_unease"})
		if open.size() < cfg.max_open and roll(game, "new", d) <= cfg.daily_percent + Faults.total(game, "ration_trouble"):
			var calm: Dictionary = _writable(game, "calm")
			var busy: Array = _involved(game)
			var posts: Array = aboard(game).filter(func(p): return not p in busy and calm.get(p, 0) < d)
			if not posts.is_empty():
				var post: String = posts[roll(game, "who", d) * posts.size() / 101]
				var kind: Dictionary = cfg.kinds[roll(game, "kind", d) * cfg.kinds.size() / 101]
				var entry := {"kind": kind.id, "day": d, "tried": 0, "known": false}
				var others: Array = posts.filter(func(p): return p != post)
				if kind.get("pair", false):
					if others.is_empty():
						continue
					entry["with"] = others[roll(game, "with", d) * others.size() / 101]
				open[post] = entry
	game.matters["seen"] = day


# A sign of the trouble, and three people it could be. Somebody it isn't is left out by the dice.
static func _give_clue(game, post: String, m: Dictionary) -> void:
	var others: Array = aboard(game).filter(func(p): return p != post and p != m.get("with", ""))
	while not others.is_empty() and others.size() + _guilty(m) > game.data.matters.clue_names:
		others.remove_at(roll(game, "not:%s:%d" % [post, others.size()], m.day) % others.size())
	m["clue"] = aboard(game).filter(func(p): return p in others or p == post or p == m.get("with", ""))
	if others.is_empty():                          # nobody else it could be
		_found(game, post, "matter_found")
	else:
		game.events.append({"kind": "matter_clue", "posts": m.clue.duplicate(), "matter": m.kind})


static func _guilty(m: Dictionary) -> int:
	return 2 if m.has("with") else 1


# The Captain has found it out. Before it has cost anything, it's easily put right.
static func _found(game, post: String, kind: String) -> void:
	var m: Dictionary = open_of(game)[post]
	m["known"] = true
	if game.day() - m.day < game.data.matters.fester_every:
		m["early"] = 1
	game.events.append({"kind": kind, "post": post, "with": m.get("with", ""), "matter": m.kind})


# The clues the Captain has and hasn't got to the bottom of: [{posts, matter}].
static func clues(game) -> Array:
	var out: Array = []
	var open: Dictionary = open_of(game)
	for post in open:
		if not open[post].get("known", true) and open[post].has("clue"):
			out.append({"posts": open[post].clue.filter(func(p): return p in aboard(game)), "matter": open[post].kind})
	return out


static func suspected(game, person: String) -> bool:
	return clues(game).any(func(c): return person in c.posts)


# Is there anything here for the Captain to see to?
static func waiting(game) -> bool:
	return not clues(game).is_empty() or open_of(game).values().any(func(m): return m.get("known", true))


# Everyone tied up in an open matter, as the one it is about or the other party.
static func _involved(game) -> Array:
	var out: Array = []
	var open: Dictionary = open_of(game)
	for post in open:
		out.append(post)
		if open[post].has("with"):
			out.append(open[post].with)
	return out


# The post a matter is filed under, for either party; "" if none. Hidden matters are found only when show_hidden.
static func find(game, person: String, show_hidden: bool = false) -> String:
	var open: Dictionary = open_of(game)
	for post in open:
		if post == person or open[post].get("with", "") == person:
			if show_hidden or open[post].get("known", true):
				return post
	return ""


static func is_pair(game, key: String) -> bool:
	return open_of(game).get(key, {}).has("with")


static func percent(game, m: Dictionary, how: String) -> int:
	var kind: Dictionary = kind_of(game, m.kind)
	if m.has("early") and game.day() - m.day < game.data.matters.fester_every:
		return game.data.matters.early_percent[how]
	if kind.get("pair", false):
		return game.data.matters.quarrel_percent[how]
	return game.data.matters[how + "_percent"]


static func moves(game) -> Array:
	var out: Array = []
	if game.at != "" or not game.ending.is_empty():
		return out
	var open: Dictionary = open_of(game)
	for post in aboard(game):
		var key: String = find(game, post)
		if key != "":
			if open[key].tried != game.day():
				out.append({"type": "talk", "post": post, "how": "gentle"})
				out.append({"type": "talk", "post": post, "how": "firm"})
				if post == key and open[key].has("with"):
					out.append({"type": "bring_together", "post": key})
		if suspected(game, post) and game.matters.get("checked", 0) != game.day():
			out.append({"type": "check_room", "post": post})
	return out


static func talk(game, post: Variant, how: Variant) -> String:
	var key: String = find(game, post) if post is String else ""
	if key == "" or not how in ["gentle", "firm"]:
		return "there's nothing to settle there"
	var open: Dictionary = open_of(game)
	if open[key].tried == game.day():
		return "you have tried today; give it a day"
	var kind: Dictionary = kind_of(game, open[key].kind)
	var other: String = open[key].get("with", "")
	var ok: bool = roll(game, "talk:%s:%s:%d" % [post, how, open[key].day], game.day()) <= percent(game, open[key], how)
	var ev := {"matter": kind.id, "how": how, "post": post, "with": (other if post == key else key) if other != "" else ""}
	if ok:
		open.erase(key)
		game.change_morale(1)
		ev["kind"] = "matter_settled"
	else:
		open[key].tried = game.day()
		if how == "firm":
			game.change_trust(post, -1)
		ev["kind"] = "matter_failed"
	game.events.append(ev)
	return ""


# Two people together: the best way to settle a quarrel.
static func bring_together(game, post: Variant) -> String:
	var open: Dictionary = open_of(game)
	if not post is String or not open.has(post) or not open[post].has("with") or not open[post].get("known", true):
		return "there is no quarrel to settle"
	if open[post].tried == game.day():
		return "you have tried today; give it a day"
	var kind: Dictionary = kind_of(game, open[post].kind)
	var ok: bool = roll(game, "together:%s:%d" % [post, open[post].day], game.day()) <= percent(game, open[post], "together")
	var ev := {"matter": kind.id, "how": "together", "post": post, "with": open[post].with}
	if ok:
		open.erase(post)
		game.change_morale(2)
		ev["kind"] = "matter_settled"
	else:
		open[post].tried = game.day()
		ev["kind"] = "matter_failed"
	game.events.append(ev)
	return ""


# Looking over a room, its door log, the food count and the bunk record: finds a hidden matter early. Once a day.
static func check_room(game, post: Variant) -> String:
	if not post is String or not post in aboard(game) or game.at != "":
		return "there's nothing to look over"
	if game.matters.get("checked", 0) == game.day():
		return "you have looked at the records today"
	game.matters["checked"] = game.day()
	var key: String = find(game, post, true)
	var open: Dictionary = open_of(game)
	if key != "" and not open[key].get("known", true):
		_found(game, key, "matter_found")
	else:
		game.events.append({"kind": "room_clear", "post": post})
		for k in open:                             # it isn't them: when that leaves nobody else, the Captain knows
			var m: Dictionary = open[k]
			if not m.get("known", true) and post in m.get("clue", []):
				m.clue.erase(post)
				if m.clue.size() <= _guilty(m):
					_found(game, k, "matter_left")
	return ""


# No longer offered (it could be pressed all day with nothing wrong), but older games have it among their moves.
static func calm_word(game, post: Variant) -> String:
	if not post is String or not post in aboard(game) or find(game, post, true) != "" or calm_of(game).get(post, 0) >= game.day():
		return "no need for that now"
	_writable(game, "calm")[post] = game.day() + game.data.matters.calm_days
	game.events.append({"kind": "matter_calmed", "post": post})
	return ""


static func kind_of_data(data, id: String) -> Dictionary:
	for k in data.matters.kinds:
		if k.id == id:
			return k
	return data.matters.kinds[0]
