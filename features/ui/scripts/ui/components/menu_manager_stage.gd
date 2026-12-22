class_name MenuManagerStage
extends TextureRect

## Renders the 3D office cast over the painted office floor: the player-controlled
## Operations Manager plus the ByteWorks coworkers, who only idle and stroll. The
## RandomCoworkers have no look seed, so they are different people each time the menu opens.

## Walkable floor as fractions of the stage, matching the floor in menu_office_dressing.svg.
@export var walk_area := Rect2(0.09, 0.775, 0.82, 0.195)
## The player's part of walk_area: it starts in front of both coworker rows, so the
## Operations Manager can never end up hidden behind a coworker. It is narrower than
## walk_area so the manager, who is nearest the camera and drawn largest, keeps 24 px clear
## of the screen edge.
@export var player_walk_area := Rect2(0.125, 0.865, 0.75, 0.105)
## Where each coworker stands, as fractions of the stage, by node name. They alternate
## between two close rows along the wainscot, leaving the coffee mug (x 0.40) in view. On
## narrow stages the spots get close enough for strollers to meet; they then simply wait.
@export var coworker_spots: Dictionary[StringName, Vector2] = {
	&"Pip": Vector2(0.09, 0.785),
	&"RandomCoworker1": Vector2(0.195, 0.825),
	&"Hana": Vector2(0.3, 0.785),
	&"RandomCoworker2": Vector2(0.49, 0.825),
	&"Director": Vector2(0.58, 0.785),
	&"RandomCoworker3": Vector2(0.67, 0.825),
	&"Ana": Vector2(0.76, 0.785),
	&"RandomCoworker4": Vector2(0.85, 0.825),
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


## Pauses or resumes the player's WASD walking, for example while a memo covers the stage.
func set_player_input_enabled(enabled: bool) -> void:
	for character: PaperDollWalker in _cast:
		if character is OperationsManager:
			(character as OperationsManager).set_input_enabled(enabled)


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
