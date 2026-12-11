extends GutTest

const COWORKER := preload("res://features/world/scenes/npcs/random_coworker.tscn")

var _office: Node3D


func before_each() -> void:
	_office = Node3D.new()


func after_each() -> void:
	_office.free()


func test_coworkers_in_one_scene_differ() -> void:
	var people := _open_office(6)
	assert_eq(_different(people, "hair"), 6)
	assert_eq(_different(people, "shirt_colour"), 6)
	assert_eq(_women(people), 3)


func test_hand_made_choices_are_worn() -> void:
	var bun := _add_coworker({"hair": "Bun", "shirt": "Button Up", "accessory_1": "None"})
	var late := _add_coworker({"gender": 2, "hair_colour": "Dark Brown"})
	add_child(_office)
	assert_eq(bun.look.picks["hair"], "bun")
	assert_eq(bun.look.picks["shirt"], "button_up")
	assert_eq(bun.look.picks["accessory_1"], "none")
	assert_eq(late.look.gender, CoworkerLook.Gender.MAN)
	assert_eq(late.look.picks["hair_colour"], "Dark Brown")


func test_unknown_choice_falls_back_to_random() -> void:
	var person := _add_coworker({"hair": "Beehive"})
	add_child(_office)
	assert_has(person.catalogue.options_for("hair"), person.look.picks["hair"])
	assert_eq(person._get_configuration_warnings().size(), 1)


func test_seeded_look_survives_reloading_the_scene() -> void:
	var looks: Array[String] = []
	for load_number: int in 4:
		var office := Node3D.new()
		# An unseeded neighbour before and after must not influence the seeded ones.
		for look_seed: int in [0, 77, 78, 0]:
			var person: RandomCoworker = COWORKER.instantiate()
			person.look_seed = look_seed
			office.add_child(person)
		add_child(office)
		var first: RandomCoworker = office.get_child(1)
		var second: RandomCoworker = office.get_child(2)
		looks.append(str(first.look.picks) + str(second.look.picks))
		office.free()
	for look: String in looks:
		assert_eq(look, looks[0])


func test_reroll_changes_only_that_coworker() -> void:
	var people := _open_office(4)
	var before := people.map(func(person: RandomCoworker) -> String: return person.look.signature())
	var changes := 0
	for i: int in 5:
		people[0].reroll()
		changes += int(people[0].look.signature() != before[0])
		for other: int in [1, 2, 3]:
			assert_eq(people[other].look.signature(), before[other])
	assert_gt(changes, 0)


func test_reroll_all_keeps_everyone_different() -> void:
	var people := _open_office(4)
	for i: int in 10:
		RandomCoworker.reroll_all(people)
		assert_eq(_different(people, "hair"), 4)
		assert_eq(_different(people, "shirt_colour"), 4)
		assert_eq(_women(people), 2)


func test_reroll_gives_a_seeded_coworker_a_new_seed() -> void:
	var person := _add_coworker({"look_seed": 5})
	add_child(_office)
	person.reroll()
	assert_ne(person.look_seed, 5)
	assert_ne(person.look_seed, 0)


func test_late_hand_made_choice_moves_others_out_of_the_way() -> void:
	var people := _open_office(4)
	var taken := people[1].look.picks["shirt_colour"]
	people[0].shirt_colour = taken
	await get_tree().process_frame
	assert_eq(people[0].look.picks["shirt_colour"], taken)
	assert_eq(_different(people, "shirt_colour"), 4)


func test_people_being_removed_do_not_count() -> void:
	for i: int in 30:
		for person: Node in _office.get_children():
			person.queue_free()
		var people: Array[RandomCoworker] = []
		for j: int in 4:
			people.append(_add_coworker({}))
		if i == 0:
			add_child(_office)
		assert_eq(_different(people, "hair"), 4, "hair in crowd %d" % i)
		assert_eq(_different(people, "shirt_colour"), 4, "shirts in crowd %d" % i)
		assert_eq(_women(people), 2, "women in crowd %d" % i)


func test_people_in_a_removed_room_do_not_count() -> void:
	var people := _open_office(4)
	_office.queue_free()
	_office = Node3D.new()
	people = _open_office(6)
	assert_eq(_different(people, "hair"), 6)


func test_returning_coworker_resolves_clashes() -> void:
	for i: int in 20:
		var away := _open_office(1)[0] if i == 0 else _add_coworker({})
		_office.remove_child(away)
		var taken := away.look.picks.duplicate()
		var other := _add_coworker({"hair": taken["hair"].capitalize()})
		var third := _add_coworker({"shirt_colour": taken["shirt_colour"]})
		_office.add_child(away)
		await get_tree().process_frame
		assert_eq(_different([away, other, third], "hair"), 3)
		assert_eq(_different([away, other, third], "shirt_colour"), 3)
		assert_eq(other.look.picks["hair"], taken["hair"])
		for person: Node in _office.get_children():
			person.free()


func test_returning_coworker_applies_changes_made_while_away() -> void:
	add_child(_office)
	for i: int in 10:
		var away := _add_coworker({})
		var other := _add_coworker({})
		_office.remove_child(away)
		away.hair = "Bun"
		away.gender = CoworkerLook.Gender.WOMAN
		await get_tree().process_frame
		_office.add_child(away)
		await get_tree().process_frame
		assert_eq(away.look.picks["hair"], "bun")
		assert_eq(away.look.gender, CoworkerLook.Gender.WOMAN)
		assert_ne(other.look.picks["hair"], "bun")
		away.free()
		other.free()


func test_returning_without_a_clash_keeps_every_look() -> void:
	# More people than hairstyles, so some share one, but nobody is new to anybody.
	var people := _open_office(9)
	var before := people.map(func(person: RandomCoworker) -> String: return str(person.look.picks))
	for i: int in 3:
		_office.remove_child(people[i])
		_office.add_child(people[i])
		await get_tree().process_frame
	remove_child(_office)
	add_child(_office)
	await get_tree().process_frame
	for i: int in people.size():
		assert_eq(str(people[i].look.picks), before[i])


func test_reroll_outside_the_tree_takes_effect_on_return() -> void:
	var person := _open_office(1)[0]
	var before := person.look.signature()
	var changes := 0
	for i: int in 5:
		_office.remove_child(person)
		person.reroll()
		_office.add_child(person)
		await get_tree().process_frame
		changes += int(person.look.signature() != before)
	assert_gt(changes, 3)


func test_six_people_arriving_one_by_one_all_differ() -> void:
	add_child(_office)
	for i: int in 30:
		var people: Array[RandomCoworker] = []
		for j: int in 6:
			people.append(_add_coworker({}))
		assert_eq(_different(people, "hair"), 6, "hair in crowd %d" % i)
		assert_eq(_different(people, "shirt_colour"), 6, "shirts in crowd %d" % i)
		for person: RandomCoworker in people:
			person.free()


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


func _different(people: Array[RandomCoworker], key: String) -> int:
	var values: Dictionary[String, bool] = {}
	for person: RandomCoworker in people:
		values[person.look.picks[key]] = true
	return values.size()


func _women(people: Array[RandomCoworker]) -> int:
	var is_woman := func(person: RandomCoworker) -> bool:
		return person.look.gender == CoworkerLook.Gender.WOMAN
	return people.filter(is_woman).size()
