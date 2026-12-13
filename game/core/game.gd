# The whole game state. It changes only through apply(). No Node or screen code here.
extends RefCounted

const Rng = preload("rng.gd")
const SpyCase = preload("spy_case.gd")

const WATCHES_PER_DAY := 4

var data
var game_seed: int = 0
var watch: int = 0          # watches since the start; the clock's only unit
var port: String = ""
var cash: int = 0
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
	rng.setup(game_seed)
	case = SpyCase.generate(data, game_seed)


func day() -> int:
	return 1 + watch / WATCHES_PER_DAY


func watch_of_day() -> int:
	return watch % WATCHES_PER_DAY


# Returns "" on success, otherwise why the action was refused (and nothing changes).
func apply(action: Dictionary) -> String:
	match action.get("type"):
		"wait":
			var watches: Variant = action.get("watches")
			if not watches is int or watches < 1:
				return "wait needs a positive whole number of watches"
			watch += watches
		_:
			return "unknown action"
	history.append(action.duplicate(true))
	return ""
