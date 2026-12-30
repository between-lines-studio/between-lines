class_name FloorPredictionOverlays
extends RefCounted

## Owns the floor's interactive popups: PredictionInputDialog (for INPUT_NEEDED
## counters), the post-run OfficeConfirmMemo result modal, and the 3D thinking
## bubble above the player for group_count props.

signal counter_value_confirmed(object_id: StringName, raw_value: String)
signal counter_value_cleared(object_id: StringName)
signal counter_input_closed
signal section_chosen(section_id: StringName)
signal result_modal_retry
signal result_modal_quit
signal result_modal_next

const INPUT_DIALOG_PATH := "res://features/ui/scenes/ui/components/prediction_input_dialog.tscn"
const CONFIRM_MEMO_PATH := "res://features/ui/scenes/ui/dialogs/office_confirm_memo.tscn"

var _counter_input_dialog: PredictionInputDialog = null
var _result_modal: OfficeConfirmMemo = null
# shortcut: untyped and never mounted until the section picker scene exists; type it then.
var _section_picker = null
var _hold_ring: HoldProgressRing = null
var _offers_next := false
var _thought_bubble_root: Node3D = null
var _thought_bubble_label: Label3D = null


func mount_on(host: Node) -> void:
	var input_layer := CanvasLayer.new()
	input_layer.name = "CounterInputLayer"
	input_layer.layer = 17
	host.add_child(input_layer)

	var packed_dialog := ResourceLoader.load(INPUT_DIALOG_PATH) as PackedScene
	_counter_input_dialog = (
		packed_dialog.instantiate() as PredictionInputDialog
		if packed_dialog != null
		else PredictionInputDialog.new()
	)
	_counter_input_dialog.name = "CounterInputDialog"
	_counter_input_dialog.prediction_confirmed.connect(_on_input_confirmed)
	_counter_input_dialog.prediction_cleared.connect(_on_input_cleared)
	_counter_input_dialog.dialog_cancelled.connect(_on_input_cancelled)
	input_layer.add_child(_counter_input_dialog)
	_hold_ring = HoldProgressRing.new()
	_hold_ring.name = "HoldProgressRing"
	input_layer.add_child(_hold_ring)

	var result_layer := CanvasLayer.new()
	result_layer.name = "TraceResultModalLayer"
	result_layer.layer = 18
	host.add_child(result_layer)

	var packed_memo := ResourceLoader.load(CONFIRM_MEMO_PATH) as PackedScene
	if packed_memo != null:
		_result_modal = packed_memo.instantiate() as OfficeConfirmMemo
		if _result_modal != null:
			_result_modal.name = "TraceResultModal"
			_result_modal.cancel_text = "RETRY"
			_result_modal.confirm_text = "QUIT"
			_result_modal.cancelled.connect(result_modal_retry.emit)
			_result_modal.confirmed.connect(_on_result_confirmed)
			result_layer.add_child(_result_modal)


func is_input_open() -> bool:
	return _counter_input_dialog != null and _counter_input_dialog.visible


func is_result_open() -> bool:
	return _result_modal != null and _result_modal.visible


func is_any_open() -> bool:
	return is_input_open() or is_result_open()


func show_hold_progress(screen_position: Vector2, ratio: float) -> void:
	if _hold_ring != null:
		_hold_ring.show_at(screen_position, ratio)


func confirm_hold_progress() -> void:
	if _hold_ring != null:
		var settings := _hold_ring.get_node_or_null(^"/root/UserSettings")
		_hold_ring.play_confirmed(settings != null and bool(settings.get(&"reduce_motion")))


func hide_hold_progress() -> void:
	if _hold_ring != null:
		_hold_ring.visible = false


func open_input(
	object_id: StringName,
	object_label: String,
	value_type: String = "int",
	placeholder_override: String = ""
) -> void:
	if _counter_input_dialog != null:
		_counter_input_dialog.open_for_target(
			object_id, object_label, "", value_type, placeholder_override
		)


func open_picker(object_id: StringName, sections: Array) -> void:
	if _section_picker != null:
		_section_picker.open_for(object_id, sections)


func close_input() -> void:
	if _counter_input_dialog != null:
		_counter_input_dialog.close_dialog()
	counter_input_closed.emit()


func show_result(
	all_matched: bool,
	expected_steps: Array[TraceExecutionStep],
	first_mismatch_step: int,
	offer_next: bool = false,
	pip_line: String = "",
	explain_question: String = ""
) -> void:
	if _result_modal == null:
		return
	# A right run goes on: to the Explain question's reflection, the next challenge or the end.
	_offers_next = all_matched and (offer_next or not explain_question.is_empty())
	var confirm := "QUIT"
	if all_matched and not explain_question.is_empty():
		confirm = "CONTINUE"
	elif offer_next:
		confirm = "NEXT"
	_result_modal.set_buttons("RETRY", confirm)
	var said := 'Pip: "%s"' % pip_line if not pip_line.is_empty() else ""
	if all_matched:
		var body := (
			said
			if not said.is_empty()
			else "No tracing errors found. Your prediction matched the code."
		)
		if not explain_question.is_empty():
			body += '\n\nPip asks: "%s"\nThink it over, then continue.' % explain_question
		_result_modal.set_message("CORRECT!", body)
	else:
		var hint := _format_expected_feedback(expected_steps, first_mismatch_step)
		_result_modal.set_message(
			"NOT QUITE!", said + "\n\n" + hint if not said.is_empty() else hint
		)
	_result_modal.open()


## The card after a floor's last challenge: Pip's closing line, then back to the map.
func show_ending(ending: String) -> void:
	if _result_modal == null:
		return
	_offers_next = false
	_result_modal.set_buttons("RETRY", "QUIT")
	_result_modal.set_message("FLOOR COMPLETE", 'Pip: "%s"' % ending)
	_result_modal.open()


func update_group_count_bubble(
	player: Node3D, group_key: StringName, count: int, is_active: bool
) -> void:
	if not is_active or count < 0 or player == null or not is_instance_valid(player):
		if _thought_bubble_root != null and is_instance_valid(_thought_bubble_root):
			_thought_bubble_root.visible = false
		return
	if _thought_bubble_root == null or not is_instance_valid(_thought_bubble_root):
		_build_thought_bubble(player)
	elif _thought_bubble_root.get_parent() != player:
		_thought_bubble_root.reparent(player, false)
	_thought_bubble_label.text = "%s = %d" % [String(group_key), count]
	_thought_bubble_root.visible = true


func _build_thought_bubble(player: Node3D) -> void:
	_thought_bubble_root = Node3D.new()
	_thought_bubble_root.name = "GroupCountThoughtBubble"
	_thought_bubble_root.position = Vector3(0.0, 1.55, 0.0)
	player.add_child(_thought_bubble_root)

	var dot_mat := StandardMaterial3D.new()
	dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mat.albedo_color = Color(0.98, 0.95, 0.87, 1.0)
	for dot_cfg in [[0.04, 0.0, 0.04], [0.06, 0.12, 0.08]]:
		var dot := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = float(dot_cfg[0])
		sphere.height = float(dot_cfg[0]) * 2.0
		dot.mesh = sphere
		dot.material_override = dot_mat
		dot.position = Vector3(float(dot_cfg[2]), float(dot_cfg[1]), 0.0)
		_thought_bubble_root.add_child(dot)

	_thought_bubble_label = Label3D.new()
	_thought_bubble_label.name = "ThoughtBubbleLabel"
	_thought_bubble_label.position = Vector3(0.0, 0.34, 0.0)
	_thought_bubble_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_thought_bubble_label.font_size = 24
	_thought_bubble_label.outline_size = 6
	_thought_bubble_label.modulate = Color(0.99, 0.96, 0.88, 1.0)
	_thought_bubble_label.outline_modulate = Color(0.24, 0.14, 0.08, 0.98)
	_thought_bubble_label.no_depth_test = true
	_thought_bubble_root.add_child(_thought_bubble_label)


static func _format_expected_feedback(
	expected_steps: Array[TraceExecutionStep], first_mismatch_step: int
) -> String:
	var target_step: TraceExecutionStep = null
	if first_mismatch_step >= 0 and first_mismatch_step < expected_steps.size():
		target_step = expected_steps[first_mismatch_step]
	elif not expected_steps.is_empty():
		target_step = expected_steps[0]
	if target_step == null:
		return "Check the snippet and try again."
	var expected_text := (
		target_step.expected_state_label
		if not target_step.expected_state_label.is_empty()
		else str(target_step.expected_value)
	)
	return "Line %d expected: %s" % [target_step.line_number, expected_text]


func _on_input_confirmed(object_id: StringName, raw_value: String) -> void:
	counter_value_confirmed.emit(object_id, raw_value)
	counter_input_closed.emit()


func _on_input_cleared(object_id: StringName) -> void:
	counter_value_cleared.emit(object_id)
	counter_input_closed.emit()


func _on_input_cancelled() -> void:
	counter_input_closed.emit()


func _on_result_confirmed() -> void:
	if _offers_next:
		result_modal_next.emit()
	else:
		result_modal_quit.emit()
