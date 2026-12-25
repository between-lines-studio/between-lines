@tool
class_name OfficeTornTape
extends Control

const TEETH := 6
const ALPHA := 0.85

## Fixed per memo, so the torn ends never shimmer.
@export var tape_seed := 0:
	set(value):
		tape_seed = value
		queue_redraw()


func _draw() -> void:
	draw_colored_polygon(torn_outline(size, tape_seed, TEETH), Color(OfficeUiStyle.TAPE, ALPHA))


static func torn_outline(tape_size: Vector2, outline_seed: int, teeth: int) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = outline_seed
	var outline := PackedVector2Array()
	for index: int in teeth + 1:
		var depth := rng.randf_range(2.0, 5.0) if index % 2 == 1 else rng.randf_range(0.0, 1.5)
		outline.append(Vector2(tape_size.x - depth, tape_size.y * index / teeth))
	for index: int in range(teeth, -1, -1):
		var depth := rng.randf_range(2.0, 5.0) if index % 2 == 1 else rng.randf_range(0.0, 1.5)
		outline.append(Vector2(depth, tape_size.y * index / teeth))
	return outline
