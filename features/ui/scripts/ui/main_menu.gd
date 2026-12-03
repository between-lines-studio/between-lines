extends Control

const BOARD_SIZE := Vector2(1088, 592)
const MENU_CARD := Rect2(648, 56, 368, 480)
const INK := Color("#2b1d10")
const EDGE := Color("#1a120b")
const DESK := Color("#2b2219")
const KRAFT := Color("#c79a5f")
const KRAFT_LIGHT := Color("#e3c896")
const KRAFT_DARK := Color("#8a5a34")
const CREAM := Color("#fbf3dc")
const PAPER_EDGE := Color("#c9a86a")
const TAPE := Color("#f5c842")
const STAMP_RED := Color("#c0392b")

const DISPLAY_FONT := preload("res://features/ui/assets/fonts/fredoka.ttf")
const BODY_FONT := preload("res://features/ui/assets/fonts/nunito.ttf")

const MENU_LABELS := ["Play", "Levels", "How to Play", "Achievements", "About", "Exit"]
const MENU_MESSAGES := {
	"Play": "The first request is still in the works.",
	"Levels": "The level folders are still empty.",
	"How to Play": "Read the evidence, rebuild the Work Queue, and watch Pip run it.",
	"Achievements": "No stamps in the achievement file yet.",
	"About": "A ByteWorks Inc. puzzle game about reading code through its results.",
}

var _board: Control
var _status: Label
var _display_font: FontVariation
var _body_font: FontVariation


func _ready() -> void:
	resized.connect(queue_redraw)
	var music_stream := $MenuMusic.stream as AudioStreamWAV
	music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	$MenuMusic.play()
	_display_font = _bold(DISPLAY_FONT)
	_body_font = _bold(BODY_FONT)
	_board = Control.new()
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_board)
	_board.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_board.offset_left = -BOARD_SIZE.x / 2.0
	_board.offset_right = BOARD_SIZE.x / 2.0
	_board.offset_top = -BOARD_SIZE.y / 2.0
	_board.offset_bottom = BOARD_SIZE.y / 2.0

	var company := _add_label("BYTEWORKS INC.", 17, CREAM, Rect2(72, 72, 232, 40), _display_font)
	company.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_label("BETWEEN", 94, INK, Rect2(72, 148, 520, 104), _display_font)
	_add_label("LINES", 124, INK, Rect2(68, 238, 480, 128), _display_font)
	_add_label(
		"Trace the code. Understand the story.", 18, KRAFT_DARK, Rect2(72, 368, 540, 30), _body_font
	)
	_status = _add_label("", 22, INK, Rect2(72, 423, 448, 82), _body_font)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Read the notes. Rebuild the Work Queue. See what happens."
	_add_label("CHOOSE YOUR SHIFT", 15, KRAFT_DARK, Rect2(680, 60, 304, 28), _display_font)

	var buttons := VBoxContainer.new()
	buttons.name = "MenuButtons"
	buttons.position = MENU_CARD.position + Vector2(32, 42)
	buttons.custom_minimum_size.x = MENU_CARD.size.x - 64
	buttons.add_theme_constant_override(&"separation", 7)
	_board.add_child(buttons)
	for caption: String in MENU_LABELS:
		buttons.add_child(_make_button(caption))
	buttons.get_child(0).grab_focus()


func _add_label(caption: String, pixels: int, color: Color, bounds: Rect2, font: Font) -> Label:
	var label := Label.new()
	label.text = caption
	label.position = bounds.position
	label.size = bounds.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", pixels)
	label.add_theme_color_override(&"font_color", color)
	_board.add_child(label)
	return label


func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 61
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override(&"font", _body_font)
	button.add_theme_font_size_override(&"font_size", 24)
	var primary := caption == "Play"
	var fill := STAMP_RED if primary else KRAFT_LIGHT
	var ink := CREAM if primary else INK
	button.add_theme_stylebox_override(&"normal", _card(fill, INK, 9, 3))
	button.add_theme_stylebox_override(&"hover", _card(fill.darkened(0.07), INK, 9, 3))
	button.add_theme_stylebox_override(&"pressed", _card(fill.darkened(0.13), INK, 9, 0))
	var focus := _card(INK, TAPE, 9, 0)
	focus.draw_center = false
	focus.set_border_width_all(3)
	focus.set_expand_margin_all(3)
	button.add_theme_stylebox_override(&"focus", focus)
	for state: StringName in [
		&"font_color", &"font_hover_color", &"font_pressed_color", &"font_focus_color"
	]:
		button.add_theme_color_override(state, ink)
	button.pressed.connect(_play_button_click)
	button.pressed.connect(_activate.bind(caption))
	return button


func _activate(caption: String) -> void:
	if caption == "Exit":
		get_tree().quit()
		return
	_status.text = MENU_MESSAGES[caption]


func _play_button_click() -> void:
	$ButtonClickSfx.play()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DESK)
	var seam := Color(KRAFT, 0.06)
	for x in range(0, ceili(size.x), 32):
		draw_line(Vector2(x, 0), Vector2(x, size.y), seam)
	for y in range(0, ceili(size.y), 32):
		draw_line(Vector2(0, y), Vector2(size.x, y), seam)

	var origin := (size - BOARD_SIZE) / 2.0
	draw_set_transform(origin)
	draw_style_box(_card(KRAFT_DARK, EDGE, 16, 6), Rect2(0, 8, BOARD_SIZE.x, BOARD_SIZE.y))
	draw_style_box(_card(KRAFT, EDGE, 16, 0), Rect2(Vector2.ZERO, BOARD_SIZE))
	draw_style_box(_card(KRAFT, KRAFT_DARK, 12, 0), Rect2(24, 24, 1040, 544))
	var grain := Color(KRAFT_DARK, 0.18)
	for x in range(32, 1057, 6):
		draw_line(Vector2(x, 4), Vector2(x, 22), grain, 2)
		draw_line(Vector2(x, 570), Vector2(x, 586), grain, 2)

	draw_style_box(_card(DESK, EDGE, 6, 3), Rect2(72, 72, 232, 40))

	draw_style_box(_card(CREAM, PAPER_EDGE, 12, 6), MENU_CARD)
	draw_line(Vector2(680, 91), Vector2(984, 91), PAPER_EDGE, 2)
	draw_line(Vector2(664, 521), Vector2(1000, 521), PAPER_EDGE, 2)
	draw_rect(Rect2(72, 404, 96, 6), TAPE)
	draw_line(Vector2(168, 407), Vector2(520, 407), KRAFT_DARK, 2)
	_draw_tape(origin + Vector2(652, 62), -18.0)
	_draw_tape(origin + Vector2(1012, 62), 18.0)
	draw_set_transform(Vector2.ZERO)


func _draw_tape(position_on_desk: Vector2, degrees: float) -> void:
	draw_set_transform(position_on_desk, deg_to_rad(degrees))
	var strip := PackedVector2Array(
		[
			Vector2(-32, -11),
			Vector2(30, -11),
			Vector2(32, -6),
			Vector2(29, 0),
			Vector2(32, 10),
			Vector2(-31, 11),
			Vector2(-29, 4),
			Vector2(-32, -2),
		]
	)
	draw_colored_polygon(strip, Color(TAPE, 0.86))


func _card(fill: Color, edge: Color, radius: int, shadow: int) -> StyleBoxFlat:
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
