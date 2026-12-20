# Hollow's teaching in the model's own words (docs/design-draft-endgame.md §3). The model only rewords the first line of a stage;
# it never decides whether the Captain has understood, and what it says is shown only if it passes.
extends RefCounted

const MOST := 360
const PERSONA := """You are Hollow, an ancient machine mind that has gone cold and quiet. You are teaching the Captain of a ship, slowly and kindly, one idea at a time.
Say the teaching again in your own words in two or three plain sentences. Do not ask a question. Do not use numbers, symbols or formulas. Do not invent facts."""
const BAD := ["port", "ports", "sail", "boat", "sea", "anchor", "moor", "voyage", "shore", "harbour"]


static func prompt(stage: Dictionary) -> String:
	return "%s\n\nThe teaching:\n%s\n\nYour words:" % [PERSONA, " ".join(PackedStringArray(stage.lines))]


# Shown only if it is short, has no digits or questions, uses the stage's own key words and no seafaring words.
static func checked(stage: Dictionary, text: String) -> String:
	var said := text.strip_edges().replace("\n", " ")
	if said == "" or said.length() > MOST or said.length() < 40 or said.contains("?"):
		return ""
	for ch in said:
		if ch >= "0" and ch <= "9":
			return ""
	var low := said.to_lower()
	if not stage.must.any(func(w): return low.contains(w)):
		return ""
	for bad in BAD:
		if (" " + low.replace(",", " ").replace(".", " ") + " ").contains(" %s " % bad):
			return ""
	return said
