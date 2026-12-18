@tool
class_name CoworkerStyle
extends Resource

## One mix-and-match part for the background coworkers: a drawing plus the rules for when
## random picks may use it. The drawing is found by name, "<slot>_<id>_front.svg" and
## "<slot>_<id>_back.svg" in the catalogue's parts folder; the back file is optional.

@export_enum("base", "face", "hair", "shirt", "trousers", "shoes", "accessory") var slot := "hair":
	set(value):
		slot = value
		resource_name = key()  # Names the entry in the catalogue's list.
## Style part of the file name, such as "button_up". The Inspector shows it as "Button Up".
@export var id := "":
	set(value):
		id = value
		resource_name = key()
@export var for_women := true
@export var for_men := true
## How often random picks choose this style compared with the others (1 is normal).
@export_range(0.05, 5.0, 0.05) var weight := 1.0
## Styles this one needs, as "<slot>_<id>". For each slot listed, the coworker must wear one
## of the listed styles. Empty means it goes with everything.
@export var only_with := PackedStringArray()


func key() -> String:
	return "%s_%s" % [slot, id]


func goes_with(other: CoworkerStyle) -> bool:
	var slot_is_limited := false
	for needed: String in only_with:
		if needed == other.key():
			return true
		if needed.begins_with(other.slot + "_"):
			slot_is_limited = true
	return not slot_is_limited
