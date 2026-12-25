# A picture, and over it the people standing in it. Drawn whole, at its own shape, centred.
extends Control

var back: Texture2D
var hide_people := false   # a film clip is playing over the room: the people are left out of it
var people: Array = []     # textures of crew cut out from their backgrounds, left to right


func _draw() -> void:
	if back == null:
		return
	var fit: float = minf(size.x / back.get_width(), size.y / back.get_height())
	var area := Rect2(Vector2.ZERO, back.get_size() * fit)
	area.position = (size - area.size) / 2.0
	draw_texture_rect(back, area, false)
	for i in (0 if hide_people else people.size()):
		var who: Texture2D = people[i]
		var tall: float = area.size.y * 0.92
		var wide: float = tall * who.get_width() / who.get_height()
		var middle: float = area.position.x + area.size.x * (i + 1.0) / (people.size() + 1.0)
		draw_texture_rect(who, Rect2(middle - wide / 2.0, area.end.y - tall, wide, tall), false)
