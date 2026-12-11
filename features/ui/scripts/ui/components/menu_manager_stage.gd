class_name MenuManagerStage
extends TextureRect

## Renders the 3D office cast over the painted office floor: the player-controlled
## Operations Manager plus the ByteWorks coworkers, who only idle and stroll.

## Walkable floor as fractions of the stage, matching the floor in menu_office_dressing.svg.
@export var walk_area := Rect2(0.09, 0.775, 0.82, 0.195)
## The player's part of walk_area: it starts in front of the coworkers' back row, so the
## Operations Manager can never end up hidden behind a coworker.
@export var player_walk_area := Rect2(0.09, 0.835, 0.82, 0.135)
## Where each coworker stands, as fractions of the stage, by node name. They share a back
## row along the wainscot in separate lanes, leaving the coffee mug (x 0.40) in view. On
## narrow stages the lanes get close enough for strollers to meet; they then simply wait.
@export var coworker_spots: Dictionary[StringName, Vector2] = {
	&"Pip": Vector2(0.12, 0.795),
	&"Hana": Vector2(0.27, 0.795),
	&"Director": Vector2(0.64, 0.795),
	&"Ana": Vector2(0.86, 0.795),
}
## Extra resolution that smooths the cutout's alpha-tested edges.
@export_range(1.0, 2.0, 0.25) var supersampling := 2.0

var _cast: Array[PaperDollWalker] = []
var _coworkers: Array[OfficeCoworker] = []

@onready var _viewport: SubViewport = $Viewport
@onready var _camera: Camera3D = $Viewport/Camera


func _ready() -> void:
	for child: Node in _viewport.get_children():
		if child is PaperDollWalker:
			_cast.append(child)
		if child is OfficeCoworker:
			_coworkers.append(child)
	for character: PaperDollWalker in _cast:
		character.set_other_characters(_cast)
	texture = _viewport.get_texture()
	resized.connect(_update_stage)
	# Window scaling can change the pixel density without resizing this control.
	get_window().size_changed.connect(_update_stage)
	_update_stage()


func _update_stage() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	var pixel_scale := get_viewport().get_stretch_transform().get_scale() * supersampling
	_viewport.size = Vector2i((size * pixel_scale).ceil())
	for character: PaperDollWalker in _cast:
		var area := player_walk_area if character is OperationsManager else walk_area
		var far_corner := _floor_point(Vector2(area.end.x, area.position.y))
		var near_corner := _floor_point(area.end)
		character.set_walk_area(far_corner.z, near_corner.z, far_corner.x, near_corner.x)
	for coworker: OfficeCoworker in _coworkers:
		if coworker_spots.has(coworker.name):
			coworker.set_home(_floor_point(coworker_spots[coworker.name]))


func _floor_point(stage_fraction: Vector2) -> Vector3:
	var screen_point := stage_fraction * Vector2(_viewport.size)
	var origin := _camera.project_ray_origin(screen_point)
	var direction := _camera.project_ray_normal(screen_point)
	return origin - direction * (origin.y / direction.y)
