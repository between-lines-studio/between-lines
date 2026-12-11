extends GutTest

const COWORKER := preload("res://features/world/scenes/npcs/random_coworker.tscn")

var _office: Node3D


## Behaves as it would on a scene that is open in the editor.
class EditorCoworker:
	extends RandomCoworker

	func _is_in_editor() -> bool:
		return true


func before_each() -> void:
	_office = Node3D.new()


func after_each() -> void:
	_office.free()


func test_duplicates_are_drawn_once() -> void:
	var original := _open_office(1)[0]
	var copy: RandomCoworker = original.duplicate()
	_office.add_child(copy)
	var copy_of_copy: RandomCoworker = copy.duplicate()
	_office.add_child(copy_of_copy)
	for person: RandomCoworker in [original, copy, copy_of_copy]:
		# Two sides of seven art layers and six backings, plus the contact shadow.
		assert_eq(person.find_children("*", "MeshInstance3D", true, false).size(), 27)
	assert_ne(copy.look.picks["hair"], original.look.picks["hair"])
	assert_ne(copy.look.picks["hair"], copy_of_copy.look.picks["hair"])


func test_duplicate_made_during_a_step_is_put_together_correctly() -> void:
	var original := _open_office(1)[0]
	var player: AnimationPlayer = original.get_node("Visual/AnimationPlayer")
	player.play("walk")
	player.seek(0.3, true)
	var copy: RandomCoworker = original.duplicate()
	_office.add_child(copy)
	var before := original.find_children("*", "MeshInstance3D", true, false)
	var after := copy.find_children("*", "MeshInstance3D", true, false)
	for i: int in before.size():
		assert_almost_eq(
			(after[i] as Node3D).position, (before[i] as Node3D).position, Vector3.ONE * 0.0001
		)


func test_nothing_moves_in_the_editor() -> void:
	var person: RandomCoworker = COWORKER.instantiate()
	var catalogue := person.catalogue
	person.set_script(EditorCoworker)
	person.set("catalogue", catalogue)
	_office.add_child(person)
	add_child(_office)
	var visual := person.get_node("Visual")
	assert_false(person.is_processing())
	assert_false((visual.get_node("AnimationPlayer") as AnimationPlayer).is_playing())
	assert_true((person as RandomCoworker).look != null)


func test_rig_moves_like_the_imported_cast() -> void:
	var person := _open_office(1)[0]
	var pip: Node = load("res://features/world/assets/characters/npcs/pip.glb").instantiate()
	_office.add_child(pip)
	var skeleton: Skeleton3D = pip.find_child("Skeleton3D")
	var joints: Dictionary[String, String] = {
		"body": "Root/Body",
		"head": "Root/Body/Head",
		"arm_r": "Root/Body/ArmR",
		"arm_l": "Root/Body/ArmL",
		"leg_r": "Root/LegR",
		"leg_l": "Root/LegL",
	}
	var players: Array[AnimationPlayer] = [
		pip.get_node("AnimationPlayer"), person.get_node("Visual/AnimationPlayer")
	]
	for clip: String in ["walk", "idle"]:
		assert_eq(players[0].get_animation(clip).length, players[1].get_animation(clip).length)
		for player: AnimationPlayer in players:
			player.play(clip)
		# Between the 30 fps steps, where rounding can't pick different keys.
		for step: int in int(players[0].current_animation_length * 30.0):
			for player: AnimationPlayer in players:
				player.seek((step + 0.5) / 30.0, true)
			for bone: String in joints:
				var expected := skeleton.get_bone_global_pose(skeleton.find_bone(bone))
				# Bones are Z-up in the .glb; the rig's joints are Y-up.
				expected.basis *= Basis(Vector3.RIGHT, PI / 2.0)
				var joint: Node3D = person.get_node("Visual/" + joints[bone])
				var actual: Transform3D = person.global_transform.affine_inverse()
				actual *= joint.global_transform
				assert_almost_eq(actual.origin, expected.origin, Vector3.ONE * 0.0001)
				assert_almost_eq(actual.basis.x, expected.basis.x, Vector3.ONE * 0.0001)


func _open_office(size: int) -> Array[RandomCoworker]:
	var people: Array[RandomCoworker] = []
	for i: int in size:
		people.append(_add_coworker({}))
	add_child(_office)
	return people


func _add_coworker(settings: Dictionary) -> RandomCoworker:
	var person: RandomCoworker = COWORKER.instantiate()
	for setting: String in settings:
		person.set(setting, settings[setting])
	_office.add_child(person)
	return person
