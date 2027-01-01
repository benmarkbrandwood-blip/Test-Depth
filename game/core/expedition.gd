# The expedition recipe (docs/plan-g19-botanicals.md): a site, a survey of finds with hidden value, the player's picks, a hazard roll,
# a test that teaches value, and buyers. Botanicals are its first kind; relics and tracking add kinds as data.
# Finds are not goods: no market lists them. They ride in the hold, a crate each, raw or tested.
extends RefCounted

const Chances = preload("chances.gd")
const Career = preload("career.gd")
const Market = preload("market.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Jobs = preload("jobs.gd")
const Rigs = preload("rigs.gd")


# The kind of expedition this place offers, or "".
static func kind_of(game) -> String:
	var site: String = game.data.ports[game.port].kind
	for id in game.data.expeditions.kinds:
		var kind: Dictionary = game.data.expeditions.kinds[id]
		if kind.get("site", "") == site or wild_now(game, kind, game.port) or game.port in kind.get("places", []) and heard_of(game, game.port):
			return id
	return ""


# A system's wild growth is in one of its places at a time, and moves with the season.
static func wild_now(game, kind: Dictionary, port: String) -> bool:
	for spots in kind.get("wild", []):
		if port in spots:
			return spots[(game.day() / kind.season_days) % spots.size()] == port
	return false


static func scarce(data, id: String) -> bool:
	return tier(data, id) in ["fine", "rare"]


# Has this ground given up something rare too lately to have more? The fine sort, a living, still grows.
static func picked_over(game, kind: Dictionary) -> bool:
	return kind.has("rest_days") and game.day() - game.picked.get(game.port, -1000) < kind.rest_days


# Some sites are secret: the only word of where they lie is heard in a bar.
static func heard_of(game, place: String) -> bool:
	return "relic:" + place in game.heard


static func item(data, id: String) -> Dictionary:
	for kind in data.expeditions.kinds.values():
		for entry in kind["items"]:
			if entry.id == id:
				return entry
	return {}


static func kind_of_item(data, id: String) -> String:
	for kind_id in data.expeditions.kinds:
		for entry in data.expeditions.kinds[kind_id]["items"]:
			if entry.id == id:
				return kind_id
	return ""


static func count(game, which := "") -> int:
	var n := 0
	for id in game.finds:
		for state in ["raw", "tested"]:
			if which in ["", state]:
				n += game.finds[id][state]
	return n


# What the Captain has learned a find is worth: poor, fair, fine or rare. Nothing until it is tested or sold.
static func tier(data, id: String) -> String:
	var value: int = item(data, id).value
	for pair in data.expeditions.tiers:
		if value < pair[0]:
			return pair[1]
	return "rare"


static func why_not_survey(game) -> String:
	var kind := kind_of(game)
	if kind == "":
		return "there's nothing to explore here"
	if not game.expedition.is_empty():
		return "the landing party is already out"
	if Market.space(game) < 1:
		return "the hold is full"
	var since: int = game.day() - game.surveyed.get(game.port, -1000)
	if since < game.data.expeditions.regrow_days:
		return "the ground was searched %d days ago; it needs %d" % [since, game.data.expeditions.regrow_days]
	return ""


# Goes planetside: a day passes, and a few finds are laid out for the Captain to choose from. Richer sites turn up better ones.
static func survey(game) -> String:
	var why := why_not_survey(game)
	if why != "":
		return why
	var rules: Dictionary = game.data.expeditions
	var kind: String = kind_of(game)
	var items: Array = rules.kinds[kind]["items"]
	var rich: int = rules.kinds[kind].richness.get(game.port, 0)
	var found: Array = []
	for i in rules.survey_finds:
		var step: int = game.rng.between("dice", 0, 3)
		if game.rng.between("dice", 1, 100) <= rich:
			step += 1
		var at: int = mini(step, items.size() - 1)
		var def: Dictionary = rules.kinds[kind]
		if def.has("season_days") and at == (rules.kinds[kind].richness.keys().find(game.port) + game.day() / def.season_days) % items.size():
			at = 1 if at == 0 else at - 1      # that one is not up here this season
		while picked_over(game, def) and at > 0 and tier(game.data, items[at].id) == "rare":
			at -= 1
		found.append(items[at].id)
	_days(game, rules.survey_days)
	game.surveyed[game.port] = game.day()
	if rules.kinds[kind].has("rest_days") and found.any(func(id): return tier(game.data, id) == "rare"):
		game.picked[game.port] = game.day()
	game.expedition = {"kind": kind, "finds": found, "left": mini(rules.picks_max, Market.space(game))}
	game.events.append({"kind": "surveyed", "count": found.size()})
	if kind == "relic" and Chances.rivals(game):
		game.expedition["rivals"] = 1          # another crew wants what was found
		game.events.append({"kind": "rivals"})
	if kind == "botanical" and not Pods.has(game, "lab") and not game.lab_deal.get("salvaged", false):
		game.visit["wreck"] = 1          # the party has come on a wrecked ship with a laboratory aboard
		game.events.append({"kind": "wreck_lab"})
	return ""


static func take(game, index: Variant) -> String:
	var out: Dictionary = game.expedition
	if out.is_empty() or not index is int or index < 0 or index >= out.finds.size() or out.left < 1 or Market.space(game) < 1:
		return "that can't be taken now"
	var id: String = out.finds[index]
	out.finds.remove_at(index)
	out.left -= 1
	var spoiled: bool = item(game.data, id).danger > 0 and game.rng.between("dice", 1, 6) <= item(game.data, id).danger
	if spoiled:
		game.change_morale(-1)
	else:
		var have: Dictionary = game.finds.get(id, {"raw": 0, "tested": 0})
		have.raw += 1
		game.finds[id] = have
	game.events.append({"kind": "took", "item": id, "lost": spoiled})
	if out.left < 1 or out.finds.is_empty() or Market.space(game) < 1:
		game.expedition = {}
		Chances.sicken(game, out.kind)
	return ""


static func finish(game) -> String:
	if game.expedition.is_empty():
		return "no landing party is out"
	var kind: String = game.expedition.kind
	game.expedition = {}
	Chances.sicken(game, kind)
	return ""


# Raw finds whose lab is fitted.
static func testable(game) -> Array:
	return game.finds.keys().filter(func(id): return game.finds[id].raw > 0 and not Rigs.is_kind(game.data, kind_of_item(game.data, id)) and Pods.ready(game, game.data.expeditions.kinds[kind_of_item(game.data, id)].pod))


static func why_not_test(game) -> String:
	if not game.expedition.is_empty():
		return "the landing party is still out"
	if testable(game).is_empty():
		return "there's nothing raw to test, or no lab to test it in"
	return ""


# Testing turns raw finds into tested ones, and tells the Captain what each is worth.
static func test(game) -> String:
	var why := why_not_test(game)
	if why != "":
		return why
	var ids: Array = testable(game)
	_days(game, game.data.expeditions.test_days)
	for id in ids:
		game.finds[id].tested += game.finds[id].raw
		game.finds[id].raw = 0
		game.known[id] = tier(game.data, id)
	game.events.append({"kind": "tested", "count": ids.size()})
	return ""


# What this place pays per crate of one find, raw or tested; 0 when it does not buy that kind.
static func price(game, id: String, which: String) -> int:
	var kind: String = kind_of_item(game.data, id)
	if Rigs.is_kind(game.data, kind):      # ore and gas: there's nothing to test
		return Rigs.percent(game, kind) * item(game.data, id).value / 100 * Career.kind_percent(game, kind) / 100 if which == "raw" else 0
	var buys: Dictionary = game.data.expeditions.kinds[kind].buyers.get(game.data.ports[game.port].kind, {})
	if scrap_here(game, id):        # nobody here buys it properly: a dock hand takes plants cheap
		buys = game.data.expeditions.scrap
	var paid: int = buys.get(which, 0) * item(game.data, id).value / 100 * Career.kind_percent(game, kind) / 100      # per setting, where a kind has one
	var premium: Dictionary = game.data.expeditions.kinds[kind].get("premium", {})     # specialist firms pay what it takes for the scarce ones
	if game.data.ports[game.port].kind in premium.get("places", []):
		paid = paid * int(premium.pay.get(tier(game.data, id), 100)) / 100
	if which == "tested" and agents_buy(game, id):     # their agents, anywhere there is a market
		paid = maxi(paid, int(premium.agent) * item(game.data, id).value / 100 * int(premium.pay[tier(game.data, id)]) / 100)
	var botany: Dictionary = game.data.expeditions.kinds[kind]
	if botany.has("glut_percent") and scarce(game.data, id) and game.day() - game.glut.get(game.port + "|" + id, -1000) < botany.rest_days:
		paid = paid * botany.glut_percent / 100      # they have only just had one
	return paid


# True where only the dock hand's low price is offered: a plant sample at a place whose kind has no buyer for it.
static func scrap_here(game, id: String) -> bool:
	var kind: String = kind_of_item(game.data, id)
	var place_kind: String = game.data.ports[game.port].kind
	return kind == "botanical" and place_kind != game.data.expeditions.kinds[kind].site and not game.data.expeditions.kinds[kind].buyers.has(place_kind)      # a camp on the growing ground has no one to sell to


# Throws every crate of one find overboard; nothing is paid, and the hold is freed.
static func discard(game, id: Variant) -> String:
	if not id is String or not game.finds.has(id) or not game.expedition.is_empty():
		return "there's nothing of that to throw out now"
	var n: int = game.finds[id].raw + game.finds[id].tested
	game.finds.erase(id)
	game.events.append({"kind": "discarded_finds", "item": id, "crates": n})
	return ""


# Places that buy this find properly (not the dock hand), nearest first: the same system, then the rest by name.
static func buyers_of(game, id: String) -> Array:
	var kind: String = kind_of_item(game.data, id)
	var here: String = game.data.system_of(game.port)
	var near: Array = []
	var far: Array = []
	for place in game.data.ports:
		if place != game.port and game.data.expeditions.kinds[kind].buyers.has(game.data.ports[place].kind):
			(near if game.data.system_of(place) == here else far).append(place)
	near.sort()
	far.sort()
	return near + far


# Specialist firms certify a laboratory they have dealt with often enough; the scarce plants it names sell anywhere.
static func certified(game) -> bool:
	return Pods.has(game, "lab") and game.lab_deal.get("firm", 0) >= game.data.expeditions.kinds.botanical.premium.certify


static func agents_buy(game, id: String) -> bool:
	var premium: Dictionary = game.data.expeditions.kinds[kind_of_item(game.data, id)].get("premium", {})
	return premium.has("agent") and premium.pay.has(tier(game.data, id)) and certified(game) and Market.is_open(game)


static func buys_here(game) -> bool:
	return game.data.expeditions.kinds.values().any(func(k): return not k.has("rig") and k.buyers.has(game.data.ports[game.port].kind)) \
		or game.finds.keys().any(func(id): return game.finds[id].tested > 0 and agents_buy(game, id))


static func can_sell(game, id: String, which: String) -> int:
	if not game.finds.has(id) or price(game, id, which) < 1 or not Market.is_open(game) or not game.expedition.is_empty():
		return 0
	var kind: String = kind_of_item(game.data, id)
	if Rigs.is_kind(game.data, kind):
		return maxi(0, mini(game.data.expeditions.kinds[kind].cap - game.visit.sold.get("find_" + kind, 0), game.finds[id][which]))
	return maxi(0, mini(game.data.expeditions.buyer_cap - game.visit.sold.get("find_" + which, 0), game.finds[id][which]))


static func sell(game, id: Variant, which: Variant) -> String:
	if not id is String or not which in ["raw", "tested"] or can_sell(game, id, which) < 1:
		return "nobody here wants those now"
	var n := can_sell(game, id, which)
	var got: int = n * price(game, id, which)
	var paid: int = 0 if Rigs.is_kind(game.data, kind_of_item(game.data, id)) else mini(game.lab_deal.owed, got * game.data.expeditions.deal.share / 100)     # toward a pod taken on payments
	game.lab_deal.owed -= paid
	var toward := 0
	if kind_of_item(game.data, id) == "botanical":
		toward = mini(game.lab_deal.get("loan", 0), got * game.data.expeditions.backing.share / 100)
	if toward > 0:
		game.lab_deal.loan -= toward
	toward += Career.repay(game, got - paid - toward)
	game.cash += got - paid - toward
	var rigged: bool = Rigs.is_kind(game.data, kind_of_item(game.data, id))
	if rigged:
		which = kind_of_item(game.data, id)      # counted apart from plants and relics
	elif not scrap_here(game, id) and not game.visit.sold.has("find_counted"):       # one selling visit, however much is sold (not to a dock hand)
		game.visit.sold["find_counted"] = 1
		game.lab_deal.visits[game.port] = game.lab_deal.visits.get(game.port, 0) + 1
	game.finds[id]["raw" if rigged else which] -= n
	if not rigged and scarce(game.data, id):
		game.glut[game.port + "|" + id] = game.day()
	var premium: Dictionary = game.data.expeditions.kinds[kind_of_item(game.data, id)].get("premium", {})
	var new_paper := false
	if game.data.ports[game.port].kind in premium.get("places", []) and not game.visit.sold.has("find_firm"):
		game.visit.sold["find_firm"] = 1          # one more visit's dealing with a specialist firm
		var was := certified(game)
		game.lab_deal["firm"] = game.lab_deal.get("firm", 0) + 1
		new_paper = certified(game) and not was
	if game.finds[id].raw + game.finds[id].tested == 0:
		game.finds.erase(id)
	game.visit.sold["find_" + which] = game.visit.sold.get("find_" + which, 0) + n
	game.known[id] = tier(game.data, id)
	game.events.append({"kind": "sold_finds", "item": id, "which": which, "crates": n, "got": got, "paid": paid + toward})
	if rigged:
		Rigs.sold(game, which)
	if new_paper:
		game.events.append({"kind": "certified"})
	return ""


# A laboratory found in a wreck while gathering plants: free, once, for as long as the ship stays.
static func can_salvage(game) -> bool:
	return game.visit.get("wreck", 0) == 1 and game.voyage.is_empty() and game.expedition.is_empty() and not Pods.has(game, "lab") \
		and Pods.bays_used(game) + game.data.pods.lab.bays <= game.data.rules.bays


static func salvage(game) -> String:
	if not can_salvage(game):
		return "there's nothing to bring aboard"
	game.pods.append("lab")
	game.lab_deal["salvaged"] = true
	game.visit.erase("wreck")
	_days(game, game.data.pods.lab.days)
	game.events.append({"kind": "salvaged_lab"})
	return ""


# The consortium behind the plant buyers lends against samples: no date, no sharks, a share of each sale until paid.
static func backing_offered(game) -> bool:
	var botany: Dictionary = game.data.expeditions.kinds.botanical
	return game.voyage.is_empty() and game.at == "" and game.expedition.is_empty() and game.lab_deal.get("loan", 0) == 0 \
		and botany.buyers.has(game.data.ports[game.port].kind) and botany.items.any(func(i): return game.finds.has(i.id))


static func take_backing(game) -> String:
	if not backing_offered(game):
		return "nobody here will lend against that"
	var backing: Dictionary = game.data.expeditions.backing
	game.lab_deal["loan"] = backing.repay
	game.cash += backing.loan
	game.events.append({"kind": "backed", "got": backing.loan, "owed": backing.repay, "share": backing.share})
	return ""


# A buyer the Captain keeps coming back to offers the laboratory now, to be paid from later sales: no interest, no date.
static func deal_offered(game) -> bool:
	var pod: Dictionary = game.data.pods.lab
	return game.voyage.is_empty() and game.at == "" and game.expedition.is_empty() and not game.yard_busy() and not Pods.has(game, "lab") \
		and game.lab_deal.visits.get(game.port, 0) >= game.data.expeditions.deal.visits and Pods.bays_used(game) + pod.bays <= game.data.rules.bays


static func take_deal(game) -> String:
	if not deal_offered(game):
		return "nobody here offers that"
	var pod: Dictionary = game.data.pods.lab
	game.lab_deal.owed = pod.cost
	Money.pay(game, pod.days * Money.wage(game))
	game.pods.append("lab")
	game.yard_work(pod.days, "lab")
	game.events.append({"kind": "lab_deal", "cost": pod.cost, "share": game.data.expeditions.deal.share})
	return ""


# Time passes in port: the watches, and the crew's wages for the days that turn over.
static func _days(game, days: int) -> void:
	var since: int = game.watch
	game.watch += days * game.WATCHES_PER_DAY
	Jobs.expire(game)
	game.port_days(since)
