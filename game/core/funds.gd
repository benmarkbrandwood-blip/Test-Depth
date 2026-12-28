# What Haldmark Command, and later the Moons, pay toward the story's own work (rules.json "story_pay"): a freelance captain could not
# afford the second bay, the laboratory and the seven releases out of the board. Each sum is paid once, when its step is done.
extends RefCounted

const Money = preload("money.gd")
const Career = preload("career.gd")


# Run after every action, on what has just happened.
static func settle(game) -> void:
	if not game.ending.is_empty():
		return
	for e in game.events.duplicate():
		if e.kind == "told_brandt" and e.verdict != "holds":       # a file is paid for when it holds, not for every word in it
			continue
		var step: Dictionary = game.data.rules.story_pay.steps.get(e.kind, {})
		if step.is_empty():
			continue
		var amount: int = Money.percent(step.amount, game.data.rules.story_pay.percent.get(Career.setting(game), 100))
		game.cash += amount
		game.events.append({"kind": "story_paid", "step": e.kind, "amount": amount})
