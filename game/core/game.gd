# The whole game state. It changes only through apply(). No Node or screen code here.
extends RefCounted

const Rng = preload("rng.gd")
const SpyCase = preload("spy_case.gd")
const Jobs = preload("jobs.gd")

const WATCHES_PER_DAY := 4

var data
var game_seed: int = 0
var watch: int = 0          # watches since the start; the clock's only unit
var port: String = ""
var cash: int = 0
var morale: int = 0
var standing: Dictionary = {}     # faction -> -2..2
var job: Dictionary = {}          # the job in hand: {id, day, pay, scale}; empty if none
var deciding: Dictionary = {}     # set while an arrival choice is open: {late}
var voyage: Dictionary = {}       # set while under way: {to, arrive} (the watch of arrival)
var taken: Dictionary = {}        # job id -> day it was last taken
var pay_percent: Dictionary = {}  # job id -> pay change for its next offer
var delivered: Dictionary = {}    # port id -> ordinary jobs delivered for it
var nerve_until: int = 0          # last day on which a recent risk still helps a roll
var events: Array = []            # what the last action caused, for the screens; not saved
var rng = Rng.new()
var case              # the spy case, rebuilt from the seed; never saved
var history: Array = []     # every action applied, in order


func _init(game_data) -> void:
	data = game_data


# Seeds are cut to 32 bits: a larger number would not survive the trip through a save file.
func new_game(new_seed: int) -> void:
	game_seed = new_seed & Rng.MASK
	watch = 0
	port = data.rules.start_port
	cash = data.rules.start_cash
	history = []
	morale = data.rules.start_morale
	standing = {}
	for place in data.ports.values():
		standing[place.faction] = 0
	for faction in data.rules.other_factions:
		standing[faction] = 0
	job = {}
	deciding = {}
	voyage = {}
	taken = {}
	pay_percent = {}
	delivered = {}
	nerve_until = 0
	events = []
	rng.setup(game_seed)
	case = SpyCase.generate(data, game_seed)


func day() -> int:
	return 1 + watch / WATCHES_PER_DAY


func watch_of_day() -> int:
	return watch % WATCHES_PER_DAY


# Every action that would be accepted now. Screens offer these as chips.
func legal_actions() -> Array:
	var out: Array = []
	if not deciding.is_empty():
		for i in data.jobs[job.id].decision.options.size():
			out.append({"type": "decide", "option": i})
		return out
	out.append({"type": "wait", "watches": 1})
	if not voyage.is_empty():      # under way: nothing but the passing watches, for now
		return out
	for place in data.ports:
		if place != port:
			out.append({"type": "travel", "to": place})
	for offer in Jobs.offers(self):
		out.append({"type": "accept", "job": offer.id})
	return out


# Returns "" on success, otherwise why the action was refused (and nothing changes).
func apply(action: Dictionary) -> String:
	if not deciding.is_empty() and action.get("type") != "decide":
		return "a decision is waiting"
	if not voyage.is_empty() and action.get("type") != "wait":
		return "the ship is under way"
	var why := ""
	var happened: Array = events
	events = []
	match action.get("type"):
		"wait":
			var watches: Variant = action.get("watches")
			if not watches is int or watches < 1:
				why = "wait needs a positive whole number of watches"
			elif not voyage.is_empty() and watches > voyage.arrive - watch:
				why = "that would pass the arrival"
			else:
				watch += watches
				if not voyage.is_empty() and watch == voyage.arrive:
					Jobs.arrive(self)
		"accept":
			why = Jobs.accept(self, action.get("job"))
		"travel":
			why = Jobs.travel(self, action.get("to"))
		"decide":
			why = Jobs.decide(self, action.get("option"))
		_:
			why = "unknown action"
	if why != "":
		events = happened
		return why
	history.append(action.duplicate(true))
	return ""


func change_standing(changes: Dictionary) -> void:
	for faction in changes:
		standing[faction] = clampi(standing[faction] + changes[faction], -2, 2)


func change_morale(by: int) -> void:
	morale = clampi(morale + by, 0, 5)
