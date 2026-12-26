class_name PipExecutionActor
extends PaperDollWalker

## Animated Pip NPC who walks between office objects as each line of code runs,
## visually acting out code-tracing checks and displaying match/mismatch status.
##
## Uses the shared PaperDollWalker rig (`walk` and `idle` clips from `pip.glb`).

signal step_animation_completed(step_index: int)
signal arrived_at_target(target_position: Vector3)

const ARRIVAL_TOLERANCE_METERS := 0.14
const NAME_LABEL_HEIGHT := 1.48
const STATUS_LABEL_HEIGHT := 1.78
const COLOR_CHECKING := Color(1.0, 0.85, 0.28, 1.0)
const COLOR_MATCH := Color(0.36, 0.84, 0.44, 1.0)
const COLOR_MISMATCH := Color(0.95, 0.32, 0.28, 1.0)
const COLOR_NAME := Color(0.99, 0.96, 0.90, 1.0)

@export var display_name: String = "Pip"
@export_range(0.1, 3.0, 0.05) var check_hold_seconds: float = 0.65
@export_range(0.2, 2.0, 0.05) var stand_offset_z: float = 0.65

var _home_position: Vector3 = Vector3.ZERO
var _target_position: Vector3 = Vector3.ZERO
var _has_target: bool = false
var _active_step_index: int = -1
var _active_is_match: bool = true
var _active_status_text: String = ""
var _hold_remaining: float = 0.0
var _is_holding: bool = false
var _name_label: Label3D = null
var _status_label: Label3D = null


func _ready() -> void:
	_home_position = position
	_target_position = position
	_build_labels()
	if has_node(^"Visual"):
		super()


func _process(delta: float) -> void:
	step_actor(delta)


## Advances movement and check-hold timing. Exposed for deterministic headless tests.
func step_actor(delta: float) -> void:
	if _is_holding:
		if _animated:
			walk(Vector2.ZERO, delta)
		_hold_remaining -= delta
		if _hold_remaining <= 0.0:
			_complete_active_step()
		return

	if not _has_target:
		if _animated:
			walk(Vector2.ZERO, delta)
		return

	var to_target := Vector2(_target_position.x - position.x, _target_position.z - position.z)
	if _reduced_motion or to_target.length() <= ARRIVAL_TOLERANCE_METERS:
		position = Vector3(_target_position.x, position.y, _target_position.z)
		_on_reached_target()
		return

	if _animated:
		var step_dist := maxf(walk_speed * delta, 0.001)
		walk(to_target / maxf(step_dist, to_target.length()), delta)
	else:
		var move := to_target.limit_length(walk_speed * delta)
		position += Vector3(move.x, 0.0, move.y)


func set_home_position(home: Vector3) -> void:
	_home_position = _clamp_to_walk_area(home)
	position = _home_position
	_target_position = _home_position
	_has_target = false
	_is_holding = false


func reset_to_home() -> void:
	position = _home_position
	_target_position = _home_position
	_has_target = false
	_is_holding = false
	_hold_remaining = 0.0
	_active_step_index = -1
	_active_status_text = ""
	_clear_status_badge()


func begin_step_action(object_position: Vector3, step: TraceExecutionStep, is_match: bool) -> void:
	_active_step_index = step.step_index
	_active_is_match = is_match
	var stand_spot := object_position + Vector3(0.0, 0.0, stand_offset_z)
	_target_position = _clamp_to_walk_area(stand_spot)
	_has_target = true
	_is_holding = false
	_hold_remaining = 0.0

	var action_text := (
		step.action_description
		if not step.action_description.is_empty()
		else step.expected_state_label
	)
	_active_status_text = (action_text if is_match else "Not quite!")
	_set_status_badge("L%d Checking..." % step.line_number, COLOR_CHECKING)


func return_home(status_text: String = "", is_success: bool = true) -> void:
	_active_step_index = -1
	_target_position = _home_position
	_has_target = true
	_is_holding = false
	_hold_remaining = 0.0
	if status_text.is_empty():
		_clear_status_badge()
	else:
		_set_status_badge(status_text, COLOR_MATCH if is_success else COLOR_MISMATCH)


func is_busy() -> bool:
	return _has_target or _is_holding


func get_status_text() -> String:
	return _status_label.text if _status_label != null else ""


func _on_reached_target() -> void:
	_has_target = false
	arrived_at_target.emit(position)
	if _active_step_index < 0:
		return
	var badge_color := COLOR_MATCH if _active_is_match else COLOR_MISMATCH
	_set_status_badge(_active_status_text, badge_color)
	_is_holding = true
	_hold_remaining = 0.05 if _reduced_motion else check_hold_seconds


func _complete_active_step() -> void:
	var finished_step := _active_step_index
	_active_step_index = -1
	_is_holding = false
	_hold_remaining = 0.0
	if finished_step >= 0:
		step_animation_completed.emit(finished_step)


func _build_labels() -> void:
	if _name_label == null:
		_name_label = Label3D.new()
		_name_label.name = "PipNameLabel"
		_name_label.position = Vector3(0.0, NAME_LABEL_HEIGHT, 0.0)
		_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_name_label.font_size = 28
		_name_label.outline_size = 6
		_name_label.modulate = COLOR_NAME
		_name_label.outline_modulate = Color(0.24, 0.14, 0.08, 0.95)
		_name_label.no_depth_test = true
		_name_label.text = display_name
		add_child(_name_label)

	if _status_label == null:
		_status_label = Label3D.new()
		_status_label.name = "PipStatusLabel"
		_status_label.position = Vector3(0.0, STATUS_LABEL_HEIGHT, 0.0)
		_status_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_status_label.font_size = 22
		_status_label.outline_size = 5
		_status_label.outline_modulate = Color(0.12, 0.10, 0.09, 0.95)
		_status_label.no_depth_test = true
		_status_label.visible = false
		add_child(_status_label)


func _set_status_badge(text: String, tint: Color) -> void:
	if _status_label == null:
		_build_labels()
	_status_label.text = text
	_status_label.modulate = tint
	_status_label.visible = not text.is_empty()


func _clear_status_badge() -> void:
	if _status_label == null:
		return
	_status_label.text = ""
	_status_label.visible = false
