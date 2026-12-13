# JSON gives every number back as a float. The game uses whole numbers only.
extends RefCounted


static func is_whole(value: Variant) -> bool:
	if value is int:
		return true
	return value is float and is_finite(value) and value == floorf(value)


# Turns whole-valued floats back into ints, at any depth. Anything else is left as it is.
static func whole(value: Variant) -> Variant:
	if value is float and is_whole(value):
		return int(value)
	if value is Array:
		return value.map(func(v): return whole(v))
	if value is Dictionary:
		var out: Dictionary = {}
		for key in value:
			out[key] = whole(value[key])
		return out
	return value
