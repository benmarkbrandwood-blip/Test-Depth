# How strong the case against each person is, judged from the notes alone. No truth is consulted.
extends RefCounted

const SpyCase = preload("spy_case.gd")
const LEVELS := ["None", "Weak", "Strong", "Conclusive"]
const WORDS := {"no_alibi": "nothing backs their account of an incident", "item": "owns an item that matches a clue",
	"lie": "a record contradicts what they said",
	"sighted": "was seen in the passage during an incident", "habit": "has the habit someone overheard", "slip": "slipped when confronted"}


# Whether a record read for the same place and watch leaves out the person who said they were there.
static func contradicts(claim: Dictionary, record: Dictionary) -> bool:
	return record.watch == claim.watch and record.room == claim.result and not claim.person in record.result


# Whether someone was passed in the passage on that watch: then a record that they were in a room does not
# account for them. Used by the Board, the confrontations and the fairness check alike.
static func passed(sightings: Array, person: String, watch: int) -> bool:
	return sightings.any(func(s): return s.watch == watch and s.person != person and person in s.result.passage)


static func support(notes: Array, person: String) -> Array:
	var reports: Array = []
	var records: Array = []
	var sightings: Array = []
	var claims: Array = []
	var traces: Dictionary = {}
	var items: Array = []
	var habit := ""
	var heard: Dictionary = {}
	var slipped := false
	for note in notes:
		match note.type:
			"report":
				reports.append(note)
			"read_record":
				records.append(note)
			"ask_saw":
				sightings.append(note)
				if note.result.heard != "":
					heard[note.result.heard] = true
			"ask_where":
				if note.person == person:
					claims.append(note)
			"inspect":
				for found in note.result:
					if found.has("trace"):
						traces[found.trace] = true
			"search":
				if note.person == person:
					for thing in note.result:
						items.append(thing.item)
			"ask_about":
				if note.who == person:
					habit = note.result
			"confront":
				if note.person == person and note.result in [SpyCase.SLIP_ALIBI, SpyCase.SLIP_TRACE]:
					slipped = true
	var out: Array = []
	var lied: Array = claims.filter(func(c): return records.any(func(r): return contradicts(c, r)))
	var covered := func(watch: int): return reports.any(func(r): return watch in r.result.window)
	var sighted: Array = sightings.filter(func(s): return covered.call(s.watch) and passed([s], person, s.watch))
	for claim in claims:
		if claim in lied or passed(sighted, person, claim.watch) or not reports.any(func(r): return claim.watch in r.result.window):
			continue
		var backed: bool = records.any(func(r): return r.watch == claim.watch and r.room == claim.result and person in r.result) \
			or sightings.any(func(s): return s.watch == claim.watch and s.person != person and person in s.result.seen)
		if not backed:
			out.append("no_alibi")
			break
	if items.any(func(i): return traces.has(i)):
		out.append("item")
	if not lied.is_empty():
		out.append("lie")
	if not sighted.is_empty():
		out.append("sighted")
	if habit != "" and heard.has(habit):
		out.append("habit")
	if slipped:
		out.append("slip")
	return out


static func level(notes: Array, person: String) -> int:
	return mini(support(notes, person).size(), 3)
