# Jobs as storylets (docs/plan-g47-e8-storylets.md): the choices a job offers on arrival are its own options plus one special
# option for each crew member aboard whose post the job's kind calls on; and every job says what it costs in days and fuel.
extends RefCounted

const Losses = preload("losses.gd")
const Money = preload("money.gd")
const Fuel = preload("fuel.gd")
const Routes = preload("routes.gd")


# Every option of the job's choice, the crew's last. Crew options are made from the kind's templates, paid by a share of the job's pay.
static func options(game, job_id: String) -> Array:
	var entry: Dictionary = game.data.jobs[job_id]
	var out: Array = entry.decision.options.duplicate()
	var edge: int = game.job.get("edge", 0) if game.job.get("id", "") == job_id else 0
	if edge != 0:                 # harder or easier than usual this time (Jobs.turn_of)
		for i in out.size():
			if out[i].roll_needed > 0:
				out[i] = out[i].duplicate()
				out[i]["roll_needed"] = clampi(out[i].roll_needed + edge, 2, 6)
	for template in game.data.storylets.crew_options.get(entry.type, []):
		var option: Dictionary = template.duplicate(true)
		option["pay"] = entry.pay * option.pay_percent / 100
		out.append(option)
	return out


# Is the option open now? Crew options need the post filled, and wait until the spy case is closed so that nobody can be known by what they offer.
static func usable(game, option: Dictionary) -> bool:
	if not option.has("crew"):
		return true
	return not game.chapter.is_empty() and Losses.holder(game, option.crew) != ""


# True when the option is the crew's and its post stands empty (shown as a hint, not as a chip).
static func missed(game, option: Dictionary) -> bool:
	return option.has("crew") and not game.chapter.is_empty() and Losses.holder(game, option.crew) == ""


# What the job costs the ship in days and fuel.
static func profile(game, job_id: String) -> Dictionary:
	var entry: Dictionary = game.data.jobs[job_id]
	var days := 0
	var from: String = entry.from_port
	var path: Array = Routes.plan(game, entry.to_port, from)       # a job across a lane is several legs
	for place in (path if not path.is_empty() else [entry.to_port]):
		days += Fuel.days(game, from, place)
		from = place
	days = maxi(days, 1)
	return {"days": days, "fuel": days * Money.fuel(game, entry.from_port)}
