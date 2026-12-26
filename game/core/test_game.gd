# A game ready for testing the later story: the spy case and the career choice are finished, the file on the leaders
# is closed, and the ship has just become aware (chapter 3 begins). Built in code, so it never goes stale against the data.
# It starts at Rafe, where the Snare job to board a freighter (j22) is on the board, with 3,000 cr to hire hands and fit pods.
extends RefCounted

const Waking = preload("waking.gd")
const Career = preload("career.gd")


static func build(data, seed_number: int):
	var game = load("res://core/game.gd").new(data)
	game.new_game(seed_number)
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0, "embed": 7, "embed_day": 0}
	game.watch = 60 * game.WATCHES_PER_DAY
	game.career = {"id": "freelance", "owed": 0, "day": 20}
	game.dossier = {"brief": "", "seen": [], "closed": 1, "orders": 0, "held": 0}
	game.cash = 3000
	game.port = "rafe"                # where the Snare job to Haven (a freighter to board) is offered; Saltmere, next door, has the courier
	game.voyage = {}
	game.visit = game.new_visit()
	Waking.settle(game)
	return game
