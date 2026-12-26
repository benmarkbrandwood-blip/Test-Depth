# The quick storyline setting: with it on, the days to settle in before Command's offer, and the week after the offer
# before the brief, are skipped. Kept with the other settings in user://settings.cfg; the rule itself is Career.quick.
extends RefCounted

const Career = preload("res://core/career.gd")
const SETTINGS := "user://settings.cfg"


static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		Career.quick = bool(cfg.get_value("play", "quick_story", false))


static func set_quick(value: bool) -> void:
	Career.quick = value
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("play", "quick_story", value)
	cfg.save(SETTINGS)
