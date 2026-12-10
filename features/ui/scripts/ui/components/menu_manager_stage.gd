class_name MenuManagerStage
extends TextureRect

## Renders the 3D Operations Manager over the painted office floor.

## Walkable floor as fractions of the stage, matching the floor in menu_office_dressing.svg.
@export var walk_area := Rect2(0.09, 0.775, 0.82, 0.195)
## Extra resolution that smooths the cutout's alpha-tested edges.
@export_range(1.0, 2.0, 0.25) var supersampling := 2.0

@onready var _viewport: SubViewport = $Viewport
@onready var _camera: Camera3D = $Viewport/Camera
@onready var _manager: OperationsManager = $Viewport/OperationsManager


func _ready() -> void:
	texture = _viewport.get_texture()
	resized.connect(_update_stage)
	# Window scaling can change the pixel density without resizing this control.
	get_window().size_changed.connect(_update_stage)
	_update_stage()


## Vertical position of the manager's feet, in this control's coordinates.
func get_foot_y() -> float:
	var foot := _camera.unproject_position(_manager.global_position)
	return foot.y * size.y / float(_viewport.size.y)


func _update_stage() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	var pixel_scale := get_viewport().get_stretch_transform().get_scale() * supersampling
	_viewport.size = Vector2i((size * pixel_scale).ceil())
	var far_corner := _floor_point(Vector2(walk_area.end.x, walk_area.position.y))
	var near_corner := _floor_point(walk_area.end)
	_manager.set_walk_area(far_corner.z, near_corner.z, far_corner.x, near_corner.x)


func _floor_point(stage_fraction: Vector2) -> Vector3:
	var screen_point := stage_fraction * Vector2(_viewport.size)
	var origin := _camera.project_ray_origin(screen_point)
	var direction := _camera.project_ray_normal(screen_point)
	return origin - direction * (origin.y / direction.y)
