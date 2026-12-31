# A small red light with a name beside it, which slowly pulses. Its words are only shown while the cursor is on it, so that they
# don't fill the page.
extends HBoxContainer

const WIDTH := 730.0

var words := ""
var dressing := Callable()      # how the words are dressed, if the page they're on has a look of its own


func setup(title: Label, said: String) -> void:
	words = said
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_HELP
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_theme_constant_override("separation", 12)
	var lamp := Panel.new()
	lamp.name = "Lamp"
	lamp.custom_minimum_size = Vector2(16, 16)
	lamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var red := StyleBoxFlat.new()
	red.bg_color = Color(1.0, 0.16, 0.13)
	red.set_corner_radius_all(8)
	red.shadow_color = Color(1.0, 0.1, 0.08, 0.35)
	red.shadow_size = 6
	lamp.add_theme_stylebox_override("panel", red)
	add_child(lamp)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(title)
	mouse_entered.connect(open)
	mouse_exited.connect(shut)


func _ready() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property($Lamp, "modulate:a", 0.25, 1.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property($Lamp, "modulate:a", 1.0, 1.6).set_trans(Tween.TRANS_SINE)


# A solid panel just above the light, clear of everything under it, and never off the screen.
func open() -> void:
	shut()
	var panel := PanelContainer.new()
	panel.name = "Words"
	panel.top_level = true
	panel.z_index = 50
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.02, 0.07, 0.055)
	back.border_color = Color(1.0, 0.16, 0.13, 0.7)
	back.set_border_width_all(1)
	back.set_corner_radius_all(6)
	back.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", back)
	var label := Label.new()
	label.text = words
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.custom_minimum_size.x = minf(WIDTH, get_viewport_rect().size.x - 60.0)
	if dressing.is_valid():
		dressing.call(label)
	panel.add_child(label)
	panel.resized.connect(_place.bind(panel))
	add_child(panel)
	_place(panel)


func shut() -> void:
	var panel := get_node_or_null("Words")
	if panel != null:
		remove_child(panel)
		panel.queue_free()


func _place(panel: Control) -> void:
	var room := get_viewport_rect().size - panel.size - Vector2(8, 8)
	panel.global_position = Vector2(clampf(global_position.x, 8.0, maxf(8.0, room.x)), clampf(global_position.y - panel.size.y - 8.0, 8.0, maxf(8.0, room.y)))
