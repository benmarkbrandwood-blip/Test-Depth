# The file on the enemy's leaders (docs/plan-g29-cold-conduct.md): the liaison asks, the Captain watches, the file keeps it.
extends RefCounted

const Money = preload("money.gd")


# The liaison's brief waits to be taken: the spy chapter is closed and some days have gone.
static func offered(game) -> bool:
	return game.dossier.is_empty() and not game.chapter.is_empty() and game.ending.is_empty() and game.day() >= game.chapter.day + game.data.dossier.after_days


static func take(game) -> String:
	if not offered(game):
		return "there is no brief to take"
	game.dossier = {"brief": game.data.dossier.brief.leader, "seen": []}
	game.events.append({"kind": "brief_taken"})
	return ""


static func leader(game) -> Dictionary:
	return {} if game.dossier.is_empty() or game.dossier.brief == "" else game.data.dossier.leaders[game.dossier.brief]


static func can_watch(game, way: String) -> bool:
	var who := leader(game)
	return not who.is_empty() and who.port == game.port and game.data.dossier.ways.has(way) and game.cash >= game.data.dossier.ways[way].cash


static func watch(game, way: Variant) -> String:
	if not way is String or not can_watch(game, way):
		return "there is nobody to watch like that here"
	var how: Dictionary = game.data.dossier.ways[way]
	var who: String = game.dossier.brief
	Money.pay(game, how.cash)
	if how.noticed != "":
		game.notoriety[how.noticed] = mini(4, game.notoriety[how.noticed] + 1)
	game.dossier.seen.append({"leader": who, "way": way, "day": game.day()})
	game.dossier.brief = ""
	if how.days > 0:
		game.lay_up(how.days)
	game.events.append({"kind": "sighting", "leader": who, "way": way})
	return ""
