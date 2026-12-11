extends GutTest

const CATALOGUE := preload("res://features/world/resources/characters/coworker_catalogue.tres")
const WOMAN := CoworkerLook.Gender.WOMAN
const MAN := CoworkerLook.Gender.MAN
const ROLLS := 300


func test_every_part_is_filled_in() -> void:
	var look := _cast([_request(1)])[0]
	for key: String in CoworkerLook.STYLE_KEYS + CoworkerLook.COLOUR_KEYS:
		assert_true(look.picks.has(key), "%s is picked" % key)
	assert_ne(look.gender, CoworkerLook.Gender.ANY)


func test_same_seed_gives_the_same_look() -> void:
	for roll: int in 20:
		var first := _cast([_request(roll), _request(roll + 500)])
		var second := _cast([_request(roll), _request(roll + 500)])
		for i: int in 2:
			assert_eq(first[i].picks, second[i].picks)
			assert_eq(first[i].gender, second[i].gender)


func test_different_seeds_give_different_looks() -> void:
	var seen: Dictionary[String, bool] = {}
	for roll: int in 100:
		seen[_cast([_request(roll)])[0].signature()] = true
	assert_gt(seen.size(), 95)


func test_requests_are_left_untouched() -> void:
	var request := _request(1)
	_cast([request])
	assert_eq(request.picks.size(), 0)
	assert_eq(request.gender, CoworkerLook.Gender.ANY)


func test_six_people_share_no_hair_or_shirt_colour() -> void:
	for roll: int in ROLLS:
		var looks := _cast(_crowd(roll, 6))
		assert_eq(_count_different(looks, "hair"), 6, "hair in roll %d" % roll)
		assert_eq(_count_different(looks, "shirt_colour"), 6, "shirts in roll %d" % roll)


func test_larger_crowd_never_has_twins() -> void:
	for roll: int in 20:
		var signatures: Dictionary[String, bool] = {}
		for look: CoworkerLook in _cast(_crowd(roll, 24)):
			signatures[look.signature()] = true
		assert_eq(signatures.size(), 24, "roll %d" % roll)


func test_newcomer_avoids_the_people_already_there() -> void:
	for roll: int in ROLLS:
		var there := _cast(_crowd(roll, 3))
		var newcomer := CoworkerPicker.cast(CATALOGUE, [_request(roll + 9000)], there)[0]
		for look: CoworkerLook in there:
			assert_ne(newcomer.picks["hair"], look.picks["hair"])
			assert_ne(newcomer.picks["shirt_colour"], look.picks["shirt_colour"])


func test_four_random_people_are_two_women_and_two_men() -> void:
	for roll: int in ROLLS:
		assert_eq(_count_women(_cast(_crowd(roll, 4))), 2)


func test_hand_picked_genders_count_toward_the_balance() -> void:
	for roll: int in ROLLS:
		var crowd := _crowd(roll, 4)
		crowd[3].gender = WOMAN
		crowd[2].picks["face"] = "lashes"  # Implies a woman.
		var looks := _cast(crowd)
		assert_eq(looks[2].gender, WOMAN)
		assert_eq(looks[0].gender, MAN)
		assert_eq(looks[1].gender, MAN)


func test_styles_follow_gender() -> void:
	for roll: int in ROLLS:
		for look: CoworkerLook in _cast(_crowd(roll, 4)):
			for style: CoworkerStyle in look.styles(CATALOGUE):
				assert_true(style.for_women if look.gender == WOMAN else style.for_men, style.key())


func test_accessories_follow_their_rules() -> void:
	var counts: Dictionary[int, int] = {}
	for roll: int in ROLLS:
		for look: CoworkerLook in _cast(_crowd(roll, 4)):
			var worn := _accessories(look)
			counts[worn.size()] = counts.get(worn.size(), 0) + 1
			if worn.size() == 2:
				assert_ne(worn[0], worn[1])
			if worn.has("tie"):
				assert_eq(look.picks["shirt"], "button_up")
			if worn.has("cap"):
				assert_has(["bob", "short", "cropped", "long"], look.picks["hair"])
	for amount: int in [0, 1, 2]:
		assert_gt(counts.get(amount, 0), 0, "%d accessories happen" % amount)


func test_accessories_are_worn_about_as_often_as_planned() -> void:
	var people := 0
	var counts: Dictionary[String, int] = {}
	for roll: int in 1000:
		for look: CoworkerLook in _cast(_crowd(roll, 4)):
			people += 1
			var worn := _accessories(look)
			for accessory: String in worn if not worn.is_empty() else ["nothing"] as Array[String]:
				counts[accessory] = counts.get(accessory, 0) + 1
	var glasses := counts["glasses"] / float(people)
	var nothing := counts["nothing"] / float(people)
	assert_true(glasses > 0.21 and glasses < 0.29, "glasses %.3f" % glasses)
	assert_true(nothing > 0.29 and nothing < 0.38, "nothing %.3f" % nothing)


func test_every_option_turns_up_sometimes() -> void:
	var seen: Dictionary[String, bool] = {}
	for roll: int in ROLLS:
		for look: CoworkerLook in _cast(_crowd(roll, 4)):
			for key: String in look.picks:
				seen[CoworkerLook.slot_of(key) + "/" + look.picks[key]] = true
	for key: String in CoworkerLook.STYLE_KEYS + CoworkerLook.COLOUR_KEYS:
		for option: String in CATALOGUE.options_for(key):
			assert_true(seen.has(CoworkerLook.slot_of(key) + "/" + option), key + " " + option)


func test_random_parts_adapt_to_a_hand_picked_accessory() -> void:
	for roll: int in 100:
		var request := _request(roll)
		request.picks["accessory_1"] = "cap"
		request.picks["accessory_2"] = "tie"
		var look := _cast([request])[0]
		assert_has(["bob", "short", "cropped", "long"], look.picks["hair"])
		assert_eq(look.picks["shirt"], "button_up")


func test_hand_made_picks_win_over_every_rule() -> void:
	var picks: Dictionary[String, String] = {
		"hair": "bun",
		"face": "beard",
		"shirt": "sweater",
		"shirt_colour": "Brick",
		"accent_colour": "Red",
		"accessory_1": "tie",
		"accessory_2": "cap",
		"skin_colour": "Deep",
		"hair_colour": "Chestnut",
	}
	var crowd := _crowd(1, 3)
	for request: CoworkerLook in crowd:
		request.gender = MAN
		request.picks = picks.duplicate()
	for look: CoworkerLook in _cast(crowd):
		assert_eq(look.gender, MAN)
		for key: String in picks:
			assert_eq(look.picks[key], picks[key])


func test_others_avoid_a_hand_picked_hairstyle() -> void:
	for roll: int in 100:
		var crowd := _crowd(roll, 4)
		crowd[3].picks["hair"] = "curls"
		crowd[3].picks["shirt_colour"] = "Teal"
		var looks := _cast(crowd)
		for i: int in 3:
			assert_ne(looks[i].picks["hair"], "curls")
			assert_ne(looks[i].picks["shirt_colour"], "Teal")


func test_changing_one_pick_keeps_the_rest_of_the_look() -> void:
	var request := _request(12)
	request.gender = WOMAN
	var before := _cast([request])[0]
	request.picks["shoes_colour"] = "Black"
	var after := _cast([request])[0]
	before.picks["shoes_colour"] = "Black"
	assert_eq(after.picks, before.picks)


func test_new_catalogue_entries_need_no_code() -> void:
	var catalogue: CoworkerCatalogue = CATALOGUE.duplicate()
	var style := CoworkerStyle.new()
	style.slot = "hair"
	style.id = "mohawk"
	style.for_women = false
	var rule := CoworkerAvoidedLook.new()
	rule.traits = {"hair": ["mohawk"], "shoes": ["office"]}
	catalogue.styles = CATALOGUE.styles.duplicate()
	catalogue.styles.append(style)
	catalogue.avoided_looks = [rule]
	assert_has(catalogue.options_for("hair"), "mohawk")
	var times_worn := 0
	for roll: int in ROLLS:
		for look: CoworkerLook in CoworkerPicker.cast(catalogue, _crowd(roll, 2), []):
			if look.picks["hair"] == "mohawk":
				times_worn += 1
				assert_eq(look.gender, MAN)
				assert_eq(look.picks["shoes"], "sneakers")
	assert_gt(times_worn, 0)


func _request(roll_seed: int) -> CoworkerLook:
	var request := CoworkerLook.new()
	request.roll_seed = roll_seed
	return request


func _crowd(roll: int, size: int) -> Array[CoworkerLook]:
	var requests: Array[CoworkerLook] = []
	for i: int in size:
		requests.append(_request(roll * 1000 + i))
	return requests


func _cast(requests: Array[CoworkerLook]) -> Array[CoworkerLook]:
	return CoworkerPicker.cast(CATALOGUE, requests, [])


func _accessories(look: CoworkerLook) -> Array[String]:
	var worn: Array[String] = []
	for key: String in CoworkerLook.ACCESSORY_KEYS:
		if look.picks[key] != CoworkerCatalogue.NONE:
			worn.append(look.picks[key])
	return worn


func _count_different(looks: Array[CoworkerLook], key: String) -> int:
	var values: Dictionary[String, bool] = {}
	for look: CoworkerLook in looks:
		values[look.picks[key]] = true
	return values.size()


func _count_women(looks: Array[CoworkerLook]) -> int:
	return looks.filter(func(look: CoworkerLook) -> bool: return look.gender == WOMAN).size()
