extends SceneTree

## Headless unit tests verifying WorldFloorInteractableBinder dynamically binds
## Floor 1 and Floor 2 interactable props without per-level hardcoding.

const FLOOR_1_PATH := "res://features/gameplay/scenes/levels/floor_01_guest_area.tscn"
const FLOOR_2_PATH := "res://features/gameplay/scenes/levels/floor_02_reception_desk.tscn"

var _failures: Array[String] = []


func _initialize() -> void:
	_test_binds_floor_scene(FLOOR_1_PATH, "Floor 1")
	_test_binds_floor_scene(FLOOR_2_PATH, "Floor 2")

	if _failures.is_empty():
		print("WorldFloorInteractableBinder tests: PASS")
		quit(0)
		return

	for failure in _failures:
		push_error("FAIL: %s" % failure)
	quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _test_binds_floor_scene(scene_path: String, label: String) -> void:
	var packed := ResourceLoader.load(scene_path) as PackedScene
	_expect(packed != null, "%s scene must load" % label)
	if packed == null:
		return

	var floor_root := packed.instantiate()
	var registry := WorldInteractionRegistry.new()
	var binder := WorldFloorInteractableBinder.new()
	var slots := binder.bind_floor_root(floor_root, registry)

	var configured: Variant = floor_root.get(&"interactive_objects")
	if configured is Array and not (configured as Array).is_empty():
		var expected_count := (configured as Array).size()
		_expect(
			slots.size() >= expected_count,
			(
				"%s must bind at least %d configured interactive_objects (got %d)"
				% [label, expected_count, slots.size()]
			)
		)
	else:
		_expect(slots.size() >= 10, "%s must dynamically bind all room objects" % label)
	_expect(
		registry.has_object(&"run_console"),
		"%s must bind shared RunConsole from room shell" % label
	)
	_expect(
		registry.get_object_ids().size() == slots.size(),
		"%s registry count must match bound slot count" % label
	)
	_expect(
		not registry.has_object(&"rug"), "%s flat floor rug must remain non-interactive" % label
	)

	if not slots.is_empty():
		var first_slot := slots[0]
		_expect(first_slot.visual_root != null, "%s bound slot must assign visual_root" % label)
		_expect(
			registry.focus_object(first_slot.object_id),
			"%s bound slot must be focusable in registry" % label
		)
		_expect(
			first_slot.get_last_indicator_snapshot() != null,
			"%s bound slot must receive indicator snapshots" % label
		)

	floor_root.free()
