@tool
class_name CoworkerLook
extends RefCounted

## What one background coworker looks like. Also used for a half-finished look: any key
## missing from picks is still open for CoworkerPicker to fill in.

enum Gender { ANY, WOMAN, MAN }

const COLOUR_SUFFIX := "_colour"
const ACCESSORY_KEYS: Array[String] = ["accessory_1", "accessory_2"]
const STYLE_KEYS: Array[String] = [
	"base", "face", "hair", "shirt", "trousers", "shoes", "accessory_1", "accessory_2"
]
const COLOUR_KEYS: Array[String] = [
	"skin_colour",
	"hair_colour",
	"eye_colour",
	"shirt_colour",
	"trousers_colour",
	"shoes_colour",
	"accent_colour",
]

## The same number always leads to the same random preferences.
var roll_seed := 0
var gender := Gender.ANY
## Style ids and colour names by key, from STYLE_KEYS and COLOUR_KEYS.
var picks: Dictionary[String, String] = {}


static func is_colour(key: String) -> bool:
	return key.ends_with(COLOUR_SUFFIX)


static func channel_of(key: String) -> String:
	return key.trim_suffix(COLOUR_SUFFIX)


static func slot_of(key: String) -> String:
	return "accessory" if key in ACCESSORY_KEYS else key


func copy() -> CoworkerLook:
	var twin := CoworkerLook.new()
	twin.roll_seed = roll_seed
	twin.gender = gender
	twin.picks = picks.duplicate()
	return twin


func styles(catalogue: CoworkerCatalogue) -> Array[CoworkerStyle]:
	var worn: Array[CoworkerStyle] = []
	for key: String in STYLE_KEYS:
		var style := catalogue.find_style(slot_of(key), picks.get(key, "") as String)
		if style != null and not worn.has(style):
			worn.append(style)
	return worn


## Two people with the same signature look identical. Eye colour is left out because
## nobody can tell people apart by it across an office.
func signature() -> String:
	var accessories := PackedStringArray()
	var parts := PackedStringArray()
	for key: String in STYLE_KEYS + COLOUR_KEYS:
		if key in ACCESSORY_KEYS:
			accessories.append(picks.get(key, "") as String)
		elif key != "eye_colour":
			parts.append(picks.get(key, "") as String)
	accessories.sort()
	return "|".join(parts + accessories)
