class_name MenuCharacterMotion
extends TextureRect

@export_range(0.0, 12.0, 0.1) var bob_amplitude := 4.0
@export_range(0.1, 5.0, 0.1) var bob_speed := 1.8
@export_range(0.0, 3.0, 0.05) var tilt_degrees := 0.6
@export_range(0.0, 0.03, 0.001) var breathing_amount := 0.005
@export_range(-6.28, 6.28, 0.01) var phase := 0.0

var _rest_position := Vector2.ZERO
var _elapsed := 0.0


func _ready() -> void:
	_rest_position = position
	pivot_offset = size * 0.5


func set_rest_pose(rest_position: Vector2, figure_size: Vector2) -> void:
	_rest_position = rest_position
	position = rest_position
	size = figure_size
	pivot_offset = figure_size * 0.5


## Y position at a fraction of the figure's height, ignoring the idle bob.
func get_rest_y(height_ratio: float) -> float:
	return _rest_position.y + size.y * height_ratio


func _process(delta: float) -> void:
	_elapsed += delta
	var motion := _elapsed * bob_speed + phase
	position.y = _rest_position.y + sin(motion) * bob_amplitude
	rotation = sin(motion * 0.62) * deg_to_rad(tilt_degrees)
	scale = Vector2.ONE * (1.0 + sin(motion + 0.4) * breathing_amount)
