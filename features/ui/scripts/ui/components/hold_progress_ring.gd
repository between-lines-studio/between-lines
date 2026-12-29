class_name HoldProgressRing
extends Control

## A key badge with a ring that fills while the player holds the key down.

const RADIUS := 26.0
const WIDTH := 6.0

var key_text := "E"
var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE * (RADIUS + WIDTH) * 2.0
	pivot_offset = size * 0.5
	visible = false


## Centres the ring on a screen point.
func show_at(screen_position: Vector2, ratio: float) -> void:
	position = screen_position - size * 0.5
	progress = ratio
	visible = true


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + WIDTH * 0.5, Color(OfficeUiStyle.SIDEBAR, 0.88))
	draw_arc(center, RADIUS, 0.0, TAU, 48, OfficeUiStyle.KRAFT_DARK, WIDTH, true)
	if progress > 0.0:
		var start := -PI * 0.5
		draw_arc(center, RADIUS, start, start + TAU * progress, 48, OfficeUiStyle.TAPE, WIDTH, true)
	var font := ThemeDB.fallback_font
	var font_size := 22
	var text_size := font.get_string_size(key_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var baseline := center + Vector2(-text_size.x * 0.5, font.get_ascent(font_size) * 0.5 - 2.0)
	draw_string(
		font, baseline, key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OfficeUiStyle.CREAM
	)
