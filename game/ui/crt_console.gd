# The ship's console drawn as an old green phosphor screen: dark glass in a bezel, letters in the VT323 font, scanlines, a soft
# vignette and a faint flicker. Only the look changes; the text and the entry line are the page's own controls, so clicking
# and typing are exact. The setting "Plain console" (kept in user://settings.cfg) shows the usual page instead.
extends RefCounted

const SETTINGS := "user://settings.cfg"
const FONT := "res://art/fonts/VT323-Regular.ttf"
const BACK := Color(0.016, 0.055, 0.04)
const DIM := Color(0.275, 0.745, 0.47)          # the same greens as the film of the ship waking
const BRIGHT := Color(0.59, 1.0, 0.745)

const GLASS := """
shader_type canvas_item;
void fragment() {
	float line = 0.5 + 0.5 * sin(FRAGCOORD.y * 3.14159);
	float edge = smoothstep(0.38, 0.82, distance(UV, vec2(0.5)));
	float flick = 0.012 * sin(TIME * 47.0) + 0.008 * sin(TIME * 13.0);
	COLOR = vec4(0.0, 0.02, 0.0, clamp(0.13 * line + edge * 0.45 + flick, 0.0, 0.7));
}
"""

static var plain := false
static var _loaded := false
static var _font: Font = null


static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		plain = bool(cfg.get_value("console", "plain", false))


static func set_plain(value: bool) -> void:
	load_settings()
	plain = value
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("console", "plain", plain)
	cfg.save(SETTINGS)


# The glass and bezel; returns the column the console's lines go into.
static func screen(page: Node) -> VBoxContainer:
	var root := MarginContainer.new()
	root.name = "CrtScreen"
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bezel := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = BACK
	box.border_color = Color(0.19, 0.2, 0.21)
	box.set_border_width_all(10)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(24)
	bezel.add_theme_stylebox_override("panel", box)
	var lines := VBoxContainer.new()
	lines.name = "Lines"
	lines.add_theme_constant_override("separation", 3)
	bezel.add_child(lines)
	root.add_child(bezel)
	var glass := ColorRect.new()
	glass.name = "Glass"
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = GLASS
	var mat := ShaderMaterial.new()
	mat.shader = shader
	glass.material = mat
	root.add_child(glass)
	page.add_child(root)
	return lines


static func font() -> Font:
	if _font == null and ResourceLoader.exists(FONT):
		_font = load(FONT)
	return _font


# Green letters with a faint glow; the Captain's own lines and headings in the brighter green.
static func style(node: Control, bright := false) -> void:
	if font() != null:
		node.add_theme_font_override("font", font())
	node.add_theme_font_size_override("font_size", 26)
	node.add_theme_color_override("font_color", BRIGHT if bright else DIM)
	if node is Label:
		node.add_theme_color_override("font_shadow_color", Color(0.3, 1.0, 0.5, 0.22))
		node.add_theme_constant_override("shadow_offset_x", 0)
		node.add_theme_constant_override("shadow_offset_y", 0)
		node.add_theme_constant_override("shadow_outline_size", 6)
	if node is LineEdit:
		var field := StyleBoxFlat.new()
		field.bg_color = Color(0.0, 0.09, 0.055)
		field.border_color = DIM
		field.set_border_width_all(1)
		field.set_content_margin_all(6)
		node.add_theme_stylebox_override("normal", field)
		node.add_theme_stylebox_override("focus", field)
		node.add_theme_color_override("font_placeholder_color", DIM * Color(1, 1, 1, 0.55))
		node.add_theme_color_override("caret_color", BRIGHT)
		node.caret_blink = true


# The ship's newest reply arrives a few letters at a time.
static func type_out(label: Label) -> void:
	label.visible_ratio = 0.0
	label.create_tween().tween_property(label, "visible_ratio", 1.0, clampf(label.text.length() * 0.02, 0.4, 6.0))
