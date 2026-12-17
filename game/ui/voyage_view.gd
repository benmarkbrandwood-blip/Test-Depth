# The picture shown on leaving port: the ship in one of a few places.
# Which one is decided by the game's number and the route alone, never by the game's dice.
extends Control

const Dive = preload("res://core/dive.gd")

const KINDS := ["planet", "rocks", "nebula", "station"]     # a way that passes a sun shows the sun

var kind := "planet"
var back: Texture2D     # kept here: what is drawn holds no hold on it, and it would show white


static func pick(data, game_seed: int, from: String, to: String) -> String:
	var a: String = data.system_of(from)
	if a != "" and data.system_of(to) != "" and a != data.system_of(to):
		return "lane"     # a way between two systems
	if Dive.near_sun(data, from, to):
		return "sun"
	var ports: Array = data.ports.keys()
	return KINDS[(game_seed + ports.find(from) * ports.size() + ports.find(to)) % KINDS.size()]


func _draw() -> void:
	back = load("res://art/pic/voyage/%s.webp" % kind)
	var fit: float = minf(size.x / back.get_width(), size.y / back.get_height())
	var area := Rect2(Vector2.ZERO, back.get_size() * fit)
	area.position = (size - area.size) / 2.0
	draw_texture_rect(back, area, false)
