# One clip playing over a picture: see clips.gd.
extends VideoStreamPlayer

const Clips = preload("clips.gd")


var clip := ""                  # one clip, or several joined by "+", played one after the other
var parts: Array = []
signal ended                    # the clip is over: played out, or skipped with a click
var state := "waiting"          # waiting, playing, done, away (finished and out of view)

func _ready() -> void:
	parts = Array(clip.split("+"))
	stream = load(Clips.FOLDER + parts.pop_front() + ".ogv")
	expand = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _end())
	finished.connect(_next)
	visible = false
	name = "Clip"

func _exit_tree() -> void:
	if Clips.current == self:
		Clips.current = null

func _process(_delta: float) -> void:
	var box := get_parent() as Control
	if box == null:
		return
	var ratio := 16.0 / 9.0                          # wide clips for scenes, tall ones for faces
	var frame := get_video_texture()
	if frame != null and frame.get_height() > 0:
		ratio = float(frame.get_width()) / frame.get_height()
	var fit := Vector2(box.size.x, box.size.x / ratio)
	if fit.y > box.size.y:
		fit = Vector2(box.size.y * ratio, box.size.y)
	size = fit
	position = (box.size - fit) / 2
	var shown := _on_screen(box)
	match state:
		"waiting":
			if shown and Clips.current == null:
				Clips.current = self
				state = "playing"
				visible = true
				for part in clip.split("+"):
					Clips.seen[part] = true
				Clips.seen[clip] = true
				Clips.save_settings()
				_hide_people(true)
				play()
		"done":
			if not shown:
				state = "away"
		"away":
			if shown and Clips.replay and Clips.current == null:
				state = "waiting"

func _next() -> void:
	if state == "playing" and not parts.is_empty():
		stream = load(Clips.FOLDER + parts.pop_front() + ".ogv")
		play()
	else:
		_end()


func _hide_people(on: bool) -> void:
	var box := get_parent()
	if box != null and "hide_people" in box:
		box.hide_people = on
		box.queue_redraw()


func _end() -> void:
	if state != "playing":
		return
	stop()
	visible = false
	_hide_people(false)
	state = "done"
	if Clips.current == self:
		Clips.current = null
	ended.emit()

# Is most of the picture on screen? A picture inside a scrolling page counts only as far as the page shows it.
func _on_screen(box: Control) -> bool:
	if not box.is_visible_in_tree():
		return false
	var rect := box.get_global_rect()
	var clip_to := box.get_viewport().get_visible_rect()
	var node := box.get_parent()
	while node != null:
		if node is ScrollContainer:
			clip_to = clip_to.intersection((node as ScrollContainer).get_global_rect())
			break
		node = node.get_parent()
	var seen_part := rect.intersection(clip_to)
	return rect.size.y > 0 and seen_part.size.y >= rect.size.y * 0.6 and seen_part.size.x >= rect.size.x * 0.6
