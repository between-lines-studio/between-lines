extends Control

## Demo host for the reusable Floor component.
## Buttons are generated from FloorCatalog, so adding a floor needs no scene edit.

@onready var _status_label: Label = $Layout/TopBar/StatusLabel
@onready var _floor_buttons: HBoxContainer = $Layout/TopBar/FloorButtons
@onready var _next_button: Button = $Layout/TopBar/NextButton
@onready var _panel: FloorPanel = $Layout/FloorPanel

var _manager: FloorManager


func _ready() -> void:
	_manager = _resolve_manager()
	if _manager == null:
		_manager = FloorManager.new()
		_manager.name = "FloorsFallback"
		get_tree().root.add_child(_manager)
	if _manager.catalog == null:
		_manager.load_default_catalog()

	_panel.manager_path = _manager.get_path()
	if not _manager.current_floor_changed.is_connected(_update_status):
		_manager.current_floor_changed.connect(_update_status)
	if not _next_button.pressed.is_connected(_on_next_button_pressed):
		_next_button.pressed.connect(_on_next_button_pressed)

	_build_floor_buttons()

	if _manager.count() > 0 and _manager.current_floor == null:
		_manager.enter_floor(_manager.catalog.floors[0].floor_number)
	_panel.start_challenge()
	_update_status(_manager.current_floor)


func _resolve_manager() -> FloorManager:
	var autoload := get_node_or_null("/root/Floors") as FloorManager
	if autoload != null:
		return autoload
	var fallback := get_node_or_null("/root/FloorsFallback") as FloorManager
	return fallback


func _build_floor_buttons() -> void:
	for child in _floor_buttons.get_children():
		child.queue_free()

	if _manager.catalog == null:
		return

	for config in _manager.catalog.floors:
		if config == null:
			continue
		var button := Button.new()
		var concept_title := config.concept.title if config.concept != null else "No concept"
		button.text = "Floor %d: %s" % [config.floor_number, concept_title]
		button.pressed.connect(_on_floor_button_pressed.bind(config.floor_number))
		_floor_buttons.add_child(button)


func _on_floor_button_pressed(floor_number: int) -> void:
	_manager.enter_floor(floor_number)


func _on_next_button_pressed() -> void:
	_manager.next_floor()


func _update_status(_config: FloorConfig) -> void:
	if _manager == null or _manager.current_floor == null:
		_status_label.text = "No floor loaded"
		return

	var config := _manager.current_floor
	var concept_title := config.concept.title if config.concept != null else "No concept"
	_status_label.text = "Current floor: %d | Concept: %s" % [config.floor_number, concept_title]
