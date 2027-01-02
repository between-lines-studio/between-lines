class_name HoldProgressRing
extends Control

## A key badge with a ring that fills while the player holds the key down. When the hold
## completes it turns green, swaps the key for a check mark and bursts out.

const RADIUS := 26.0
const WIDTH := 6.0
const BURST_SCALE := 1.6
const BURST_SECONDS := 0.4
## Matches the COMPLETE outline colour of world objects.
const DONE := Color(0.34, 0.80, 0.42, 1.0)

var key_text := "E"
var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()
var confirmed := false:
	set(value):
		confirmed = value
		queue_redraw()

var _burst: Tween = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2.ONE * (RADIUS + WIDTH) * 2.0
	pivot_offset = size * 0.5
	visible = false


## Centres the ring on a screen point.
func show_at(screen_position: Vector2, ratio: float) -> void:
	_stop_burst()
	position = screen_position - size * 0.5
	progress = ratio
	visible = true


## Plays the confirm burst where the ring is, then hides it.
func play_confirmed(reduce_motion: bool = false) -> void:
	_stop_burst()
	visible = false
	if not is_inside_tree():
		return
	progress = 1.0
	confirmed = true
	visible = true
	_burst = create_tween().set_parallel()
	_burst.tween_interval(BURST_SECONDS)
	if not reduce_motion:
		(
			_burst
			. tween_property(self, ^"scale", Vector2.ONE * BURST_SCALE, BURST_SECONDS)
			. set_trans(Tween.TRANS_BACK)
			. set_ease(Tween.EASE_OUT)
		)
		_burst.tween_property(self, ^"modulate:a", 0.0, BURST_SECONDS * 0.6).set_delay(
			BURST_SECONDS * 0.4
		)
	_burst.chain().tween_callback(_stop_burst)


func _stop_burst() -> void:
	if _burst != null and _burst.is_valid():
		_burst.kill()
	_burst = null
	scale = Vector2.ONE
	modulate.a = 1.0
	if confirmed:
		confirmed = false
		visible = false


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS + WIDTH * 0.5, Color(OfficeUiStyle.SIDEBAR, 0.88))
	draw_arc(center, RADIUS, 0.0, TAU, 48, OfficeUiStyle.KRAFT_DARK, WIDTH, true)
	if progress > 0.0:
		var start := -PI * 0.5
		var fill := DONE if confirmed else OfficeUiStyle.TAPE
		draw_arc(center, RADIUS, start, start + TAU * progress, 48, fill, WIDTH, true)
	if confirmed:
		var tick := PackedVector2Array(
			[center + Vector2(-10, 0), center + Vector2(-3, 8), center + Vector2(11, -8)]
		)
		draw_polyline(tick, OfficeUiStyle.CREAM, 5.0, true)
		return
	var font := ThemeDB.fallback_font
	var font_size := 22
	var text_size := font.get_string_size(key_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var baseline := center + Vector2(-text_size.x * 0.5, font.get_ascent(font_size) * 0.5 - 2.0)
	draw_string(
		font, baseline, key_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, OfficeUiStyle.CREAM
	)
