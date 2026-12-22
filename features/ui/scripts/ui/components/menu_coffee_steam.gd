class_name MenuCoffeeSteam
extends Node2D

@export_range(1, 5, 1) var wisp_count := 2
@export_range(0.1, 5.0, 0.1) var drift_speed := 2.2
@export_range(4.0, 24.0, 0.5) var rise_height := 10.0
@export_range(0.5, 4.0, 0.1) var line_width := 2.0
@export var steam_color := Color("#fbf3dc")

var _elapsed := 0.0


## With reduced motion the steam is hidden and the mug is still.
func set_reduced_motion(enabled: bool) -> void:
	visible = not enabled
	set_process(not enabled)


func _process(delta: float) -> void:
	_elapsed += delta
	queue_redraw()


func _draw() -> void:
	for index: int in range(wisp_count):
		var phase := fposmod(_elapsed * drift_speed + index * 0.48, 1.0)
		var fade := sin(phase * PI) * 0.55
		var points := PackedVector2Array()
		for point_index: int in range(5):
			var progress := float(point_index) / 4.0
			var sway := sin(_elapsed * 1.6 + index + progress * 2.0) * 2.4
			points.append(Vector2(sway + index * 10.0, -phase * rise_height - progress * 8.0))
		draw_polyline(points, Color(steam_color, fade), line_width, true)
