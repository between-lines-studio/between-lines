extends GutTest

## Combinations that random picks must never make, but hand-made picks may.

const CATALOGUE := preload("res://features/world/resources/characters/coworker_catalogue.tres")
const NAMED_CHARACTERS: Dictionary[String, Dictionary] = {
	"manager":
	{
		"hair": "short",
		"hair_colour": "Dark Brown",
		"shirt": "button_up",
		"shirt_colour": "Sage",
		"accessory_1": "tie",
		"accent_colour": "Mustard",
	},
	"ben":
	{
		"hair": "curls",
		"hair_colour": "Black",
		"shirt_colour": "Teal",
		"trousers_colour": "Khaki",
	},
	"moe":
	{
		"hair": "cropped",
		"hair_colour": "Black",
		"face": "beard",
		"shirt_colour": "Brick",
	},
	"hana":
	{
		"hair": "bun",
		"hair_colour": "Dark Brown",
		"accessory_2": "glasses",
		"shirt_colour": "Plum",
	},
}


func test_avoided_looks_never_come_up() -> void:
	for roll: int in 300:
		var crowd: Array[CoworkerLook] = []
		for i: int in 6:
			crowd.append(_request(roll * 1000 + i))
		for look: CoworkerLook in CoworkerPicker.cast(CATALOGUE, crowd, []):
			_assert_nothing_avoided(look)


func test_avoided_looks_stay_away_when_almost_picked_by_hand() -> void:
	# All but one trait of each named character by hand: the open one must dodge.
	for who: String in NAMED_CHARACTERS:
		for open_key: String in NAMED_CHARACTERS[who]:
			for roll: int in 40:
				var request := _request(roll)
				request.picks.assign(NAMED_CHARACTERS[who])
				request.picks.erase(open_key)
				if who == "moe":
					request.gender = CoworkerLook.Gender.MAN
				var look := _cast(request)
				if who == "manager" and open_key == "shirt":
					# A hand-picked tie needs this shirt, which matters more.
					assert_eq(look.picks["shirt"], "button_up")
				else:
					_assert_nothing_avoided(look)


func test_rules_hold_around_single_hand_made_picks() -> void:
	var cases: Array[Dictionary] = [
		{"accessory_1": "glasses"},
		{"face": "lashes"},
		{"skin_colour": "Deep"},
		{"hair_colour": "Chestnut"},
		{"accessory_1": "tie", "shirt_colour": "Brick"},
		{"accessory_2": "tie", "accent_colour": "Red"},
		{"accent_colour": "Red", "shirt_colour": "Brick", "shirt": "button_up"},
	]
	for picks: Dictionary in cases:
		for roll: int in 100:
			var request := _request(roll)
			request.picks.assign(picks)
			_assert_nothing_avoided(_cast(request))


func test_named_characters_can_be_made_by_hand() -> void:
	for who: String in NAMED_CHARACTERS:
		var request := _request(1)
		request.picks.assign(NAMED_CHARACTERS[who])
		var look := _cast(request)
		for key: String in NAMED_CHARACTERS[who]:
			assert_eq(look.picks[key], NAMED_CHARACTERS[who][key])


func _request(roll_seed: int) -> CoworkerLook:
	var request := CoworkerLook.new()
	request.roll_seed = roll_seed
	return request


func _cast(request: CoworkerLook) -> CoworkerLook:
	return CoworkerPicker.cast(CATALOGUE, [request], [])[0]


func _accessories(look: CoworkerLook) -> Array[String]:
	var worn: Array[String] = []
	for key: String in CoworkerLook.ACCESSORY_KEYS:
		if look.picks[key] != CoworkerCatalogue.NONE:
			worn.append(look.picks[key])
	return worn


func _assert_nothing_avoided(look: CoworkerLook) -> void:
	# Spelled out instead of reading the catalogue, so a lost catalogue entry fails too.
	var picks := look.picks
	var worn := _accessories(look)
	var dark_hair: bool = picks["hair_colour"] in ["Black", "Dark Brown"]
	var tie := worn.has("tie")
	var glasses := worn.has("glasses")
	var shirt_colour := picks["shirt_colour"]
	var hair := picks["hair"]
	assert_false(
		tie and picks["accent_colour"] == "Red" and shirt_colour == "Brick", "red on brick"
	)
	assert_false(glasses and picks["face"] == "lashes", "glasses with lashes")
	assert_false(
		picks["hair_colour"] == "Chestnut" and picks["skin_colour"] == "Deep", "hair like skin"
	)
	assert_false(
		(
			hair == "short"
			and picks["hair_colour"] in ["Dark Brown", "Chestnut"]
			and picks["shirt"] == "button_up"
			and shirt_colour == "Sage"
			and tie
			and picks["accent_colour"] == "Mustard"
		),
		"like the Manager"
	)
	assert_false(
		(
			hair == "curls"
			and dark_hair
			and shirt_colour == "Teal"
			and picks["trousers_colour"] == "Khaki"
		),
		"like Ben"
	)
	assert_false(
		hair == "cropped" and dark_hair and picks["face"] == "beard" and shirt_colour == "Brick",
		"like Moe"
	)
	assert_false(hair == "bun" and dark_hair and glasses and shirt_colour == "Plum", "like Hana")
