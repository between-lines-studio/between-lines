class_name OfficePaperButton
extends Button

signal activated(action: StringName)
signal click_requested

const INK := Color("#2b1d10")
const EDGE := Color("#1a120b")
const KRAFT_LIGHT := Color("#e3c896")
const TAPE := Color("#f5c842")
const STAMP_RED := Color("#c0392b")
const CREAM := Color("#fbf3dc")
const BUTTON_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")

@export var action_id: StringName
@export var primary := false

var _press_tween: Tween


func _ready() -> void:
	custom_minimum_size.y = 44.0
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_font_override(&"font", _bold(BUTTON_FONT))
	_apply_styles()
	mouse_entered.connect(_animate_hover.bind(true))
	mouse_exited.connect(_animate_hover.bind(false))
	pressed.connect(_emit_activation)


func _apply_styles() -> void:
	var fill := STAMP_RED if primary else KRAFT_LIGHT
	var text_color := CREAM if primary else INK
	add_theme_stylebox_override(&"normal", _style(fill, INK, 8, 2))
	add_theme_stylebox_override(&"hover", _style(fill.lightened(0.08), INK, 8, 2))
	add_theme_stylebox_override(&"pressed", _style(fill.darkened(0.12), INK, 8, 0))
	var focus := _style(INK, TAPE, 8, 0)
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.set_expand_margin_all(2)
	add_theme_stylebox_override(&"focus", focus)
	for state: StringName in [
		&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"
	]:
		add_theme_color_override(state, text_color)


func _emit_activation() -> void:
	click_requested.emit()
	activated.emit(action_id)
	_animate_press()


func _animate_hover(hovered: bool) -> void:
	if not is_inside_tree():
		return
	_animate_to(Vector2.ONE * (1.025 if hovered else 1.0), 0.16)


func _animate_press() -> void:
	if _press_tween != null and _press_tween.is_running():
		_press_tween.kill()
	pivot_offset = size * 0.5
	_press_tween = create_tween()
	_press_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_press_tween.tween_property(self, "scale", Vector2.ONE * 0.965, 0.07)
	_press_tween.tween_property(self, "scale", Vector2.ONE, 0.12)


func _animate_to(target_scale: Vector2, duration: float) -> void:
	if _press_tween != null and _press_tween.is_running():
		_press_tween.kill()
	pivot_offset = size * 0.5
	_press_tween = create_tween()
	_press_tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_press_tween.tween_property(self, "scale", target_scale, duration)


func _style(fill: Color, edge: Color, radius: int, shadow: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color(EDGE, 0.42)
	style.shadow_size = shadow
	style.shadow_offset = Vector2(0, 3)
	return style


func _bold(base: FontFile) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base
	var weight_axis := TextServerManager.get_primary_interface().name_to_tag("wght")
	variation.variation_opentype = {weight_axis: 700}
	return variation
