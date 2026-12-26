extends SceneTree

## Headless unit tests for PipExecutionActor, ObjectStateVisualDisplay,
## and WorldFloorStateBinder.

const VISUAL_STATE := ObjectStateSnapshot.VisualState

var _failures: Array[String] = []


func _initialize() -> void:
	_test_pip_actor_walks_checks_and_emits_completion()
	_test_state_visual_display_shows_changes_and_hides_when_idle()
	_test_floor_state_binder_binds_interactables_dynamically()

	if _failures.is_empty():
		print("PipExecutionActor & state display tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_pip_actor_walks_checks_and_emits_completion() -> void:
	var packed := load("res://features/world/scenes/npcs/pip_execution_actor.tscn") as PackedScene
	_expect(packed != null, "pip_execution_actor.tscn must load cleanly")
	var pip := packed.instantiate() as PipExecutionActor
	pip.walk_speed = 4.0
	pip.check_hold_seconds = 0.2
	pip.stand_offset_z = 0.5
	root.add_child(pip)
	pip.set_home_position(Vector3(-2.0, 0.0, 3.0))

	var completed_steps: Array[int] = []
	pip.step_animation_completed.connect(
		func(step_index: int) -> void: completed_steps.append(step_index)
	)

	var step := TraceExecutionStep.new(
		0, 2, &"numeric_counter", 3, "guests = 3", VISUAL_STATE.WRITING, "guests = 3"
	)
	pip.begin_step_action(Vector3(0.0, 0.0, 0.0), step, true)
	_expect(pip.is_busy(), "Pip must be busy while walking to target")
	_expect(pip.get_status_text().contains("L2"), "Pip badge must show checking line")

	for _i in range(40):
		pip.step_actor(0.05)

	_expect(completed_steps == [0], "Pip must emit step_animation_completed after check hold")
	_expect(pip.get_status_text() == "guests = 3", "Pip badge must show matched value without OK")
	_expect(not pip.is_busy(), "Pip must be idle after completing step")
	root.remove_child(pip)
	pip.free()


func _test_state_visual_display_shows_changes_and_hides_when_idle() -> void:
	var visualizer := ObjectStateVisualizer.new()
	var slot := ObjectStateVisualSlot.new()
	slot.object_id = &"numeric_counter"
	slot.object_label = "Numeric Counter"
	slot.initial_value_text = "0"

	var display := ObjectStateVisualDisplay.new()
	display.state_slot = slot
	slot.add_child(display)
	display._ready()
	slot.bind_to_visualizer(visualizer)

	_expect(not display.is_badge_visible(), "idle unaffected object badge must stay hidden")

	visualizer.apply_step_update(&"numeric_counter", 7, 3, VISUAL_STATE.CHANGED, "count = 7")
	_expect(display.is_badge_visible(), "updated object badge must become visible")
	_expect(display.get_displayed_text() == "count = 7", "badge must display updated value")

	visualizer.complete_execution()
	_expect(
		not display.is_badge_visible(),
		"completed object badge must hide so no floating text remains"
	)

	visualizer.mark_object_error(&"numeric_counter", "Got 2, want 7", 3)
	_expect(
		not display.is_badge_visible(),
		"error state must not show floating text above the object (Pip and modal report it)"
	)
	slot.free()


func _test_floor_state_binder_binds_interactables_dynamically() -> void:
	var prop := Node3D.new()
	prop.name = "NumericCounter"

	var interactable := InteractableObjectSlot.new()
	interactable.object_id = &"numeric_counter"
	interactable.object_label = "Numeric Counter"
	interactable.visual_root = prop
	prop.add_child(interactable)

	var visualizer := ObjectStateVisualizer.new()
	var binder := WorldFloorStateBinder.new()
	var bound := binder.bind_floor_from_interactables([interactable], visualizer)

	_expect(bound.size() == 1, "binder must attach one ObjectStateVisualSlot")
	_expect(visualizer.has_object(&"numeric_counter"), "visualizer must register bound object_id")
	_expect(
		visualizer.get_state_snapshot(&"numeric_counter").concept_key == &"variable",
		"binder must infer variable concept_key for counter"
	)
	prop.free()
