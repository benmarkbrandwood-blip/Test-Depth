# Repeatable named random streams (splitmix32). Each stream's state is saved.
extends RefCounted

const MASK := 0xFFFFFFFF
const STREAMS: Array[String] = ["spy", "events", "market", "dice", "director", "world"]

var states: Dictionary = {}


# A prefix gives a separate set of streams from the same seed.
func setup(game_seed: int, prefix := "") -> void:
	states = {}
	for stream in STREAMS:
		states[stream] = _fnv1a("%d:%s%s" % [game_seed, prefix, stream])


func next(stream: String) -> int:
	assert(states.has(stream), "unknown random stream: " + stream)
	states[stream] = (states[stream] + 0x9E3779B9) & MASK
	var z: int = states[stream]
	z = ((z ^ (z >> 16)) * 0x85EBCA6B) & MASK
	z = ((z ^ (z >> 13)) * 0xC2B2AE35) & MASK
	return z ^ (z >> 16)


# Whole number from low to high inclusive, without modulo bias.
func between(stream: String, low: int, high: int) -> int:
	assert(high >= low)
	var span := high - low + 1
	var limit := (MASK + 1) - ((MASK + 1) % span)
	var value := next(stream)
	while value >= limit:
		value = next(stream)
	return low + value % span


static func _fnv1a(text: String) -> int:
	var h := 0x811C9DC5
	for byte in text.to_utf8_buffer():
		h = ((h ^ byte) * 0x01000193) & MASK
	return h
