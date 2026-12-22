class_name FloorPanel
extends PanelContainer

## The ONE reusable Floor component.
## It does not know any specific concept. It only shows the FloorConfig it is
## given, or follows the current floor from the "Floors" autoload.

signal floor_changed(config: FloorConfig)

@export var floor_config: FloorConfig
@export var follow_current_floor: bool = true
@export var manager_path: NodePath = ^"/root/Floors"

var current_floor: FloorConfig

@onready var _floor_label: Label = $Layout/Header/FloorLabel
@onready var _concept_label: Label = $Layout/Header/ConceptLabel
@onready var _objective_label: Label = $Layout/Header/ObjectiveLabel
@onready var _viewer: CodeSnippetViewer = $Layout/CodeSnippetViewer


func _ready() -> void:
	var manager := _get_manager()
	if (
		manager != null
		and not manager.current_floor_changed.is_connected(_on_manager_floor_changed)
	):
		manager.current_floor_changed.connect(_on_manager_floor_changed)

	if floor_config != null:
		set_floor(floor_config)
	elif follow_current_floor and manager != null and manager.current_floor != null:
		set_floor(manager.current_floor)


## Shows the given floor config. This is the only display path in the component.
func set_floor(config: FloorConfig) -> void:
	current_floor = config
	if not is_node_ready():
		return

	if config == null:
		_floor_label.text = "No floor loaded"
		_concept_label.text = ""
		_objective_label.text = ""
		_viewer.clear()
		floor_changed.emit(null)
		return

	_floor_label.text = "Floor %d" % config.floor_number
	_concept_label.text = (
		"Concept: %s" % (config.concept.title if config.concept != null else "Not assigned")
	)
	_objective_label.text = config.learning_objective
	_viewer.open(config)
	floor_changed.emit(config)


## Re-reads the current floor from the manager.
func start_challenge() -> void:
	var manager := _get_manager()
	if (
		manager != null
		and not manager.current_floor_changed.is_connected(_on_manager_floor_changed)
	):
		manager.current_floor_changed.connect(_on_manager_floor_changed)
	if manager != null and manager.current_floor != null:
		set_floor(manager.current_floor)
	elif floor_config != null:
		set_floor(floor_config)


func get_viewer() -> CodeSnippetViewer:
	return _viewer


func _get_manager() -> FloorManager:
	return get_node_or_null(manager_path) as FloorManager


func _on_manager_floor_changed(_config: FloorConfig) -> void:
	if follow_current_floor:
		start_challenge()
