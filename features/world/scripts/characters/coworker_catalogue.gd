@tool
class_name CoworkerCatalogue
extends Resource

## Every style and colour a background coworker can have. To add a style, put its SVG in
## parts_folder, set the SVG to "Keep File (exported as is)" in the Import dock, and add an
## entry to styles. Styles in the same slot are drawn in the order they are listed.

## Option for an accessory slot that stays empty.
const NONE := "none"

@export_dir var parts_folder := ""
@export var styles: Array[CoworkerStyle] = []
## Combinations that random picks stay away from.
@export var avoided_looks: Array[CoworkerAvoidedLook] = []
@export_group("Accessories")
## Chance that each accessory slot left on Random is filled. Which accessory it gets depends
## on the accessories' weights.
@export_range(0.0, 1.0, 0.01) var accessory_1_chance := 0.5
@export_range(0.0, 1.0, 0.01) var accessory_2_chance := 0.3
@export_group("Colours")
@export var skin_colours: Dictionary[String, Color] = {}
@export var hair_colours: Dictionary[String, Color] = {}
@export var eye_colours: Dictionary[String, Color] = {}
@export var shirt_colours: Dictionary[String, Color] = {}
@export var trousers_colours: Dictionary[String, Color] = {}
@export var shoes_colours: Dictionary[String, Color] = {}
@export var accent_colours: Dictionary[String, Color] = {}


func styles_in(slot: String) -> Array[CoworkerStyle]:
	var found: Array[CoworkerStyle] = []
	for style: CoworkerStyle in styles:
		if style != null and style.slot == slot:
			found.append(style)
	return found


func find_style(slot: String, id: String) -> CoworkerStyle:
	for style: CoworkerStyle in styles_in(slot):
		if style.id == id:
			return style
	return null


func colours_for(channel: String) -> Dictionary[String, Color]:
	var colours: Dictionary[String, Color] = get(channel + "_colours")
	return colours


## How likely a key left on Random is to get anything at all: 1 for all but accessories.
func chance_of(key: String) -> float:
	match key:
		"accessory_1":
			return accessory_1_chance
		"accessory_2":
			return accessory_2_chance
	return 1.0


## Everything that can be picked for a CoworkerLook key: style ids or colour names.
func options_for(key: String) -> PackedStringArray:
	if CoworkerLook.is_colour(key):
		return PackedStringArray(colours_for(CoworkerLook.channel_of(key)).keys())
	var slot := CoworkerLook.slot_of(key)
	var options := PackedStringArray()
	if slot == "accessory":
		options.append(NONE)
	for style: CoworkerStyle in styles_in(slot):
		options.append(style.id)
	return options


func part_path(style: CoworkerStyle, view: String) -> String:
	return parts_folder.path_join("%s_%s.svg" % [style.key(), view])


## Mistakes that would leave a part undrawn, in words for the editor's warning icon.
## Import settings can only be checked inside the project, not in an exported game.
func find_problems() -> PackedStringArray:
	var problems := PackedStringArray()
	for style: CoworkerStyle in styles:
		if style == null:
			problems.append("The coworker catalogue has an empty style entry.")
			continue
		var front := part_path(style, "front")
		if not FileAccess.file_exists(front):
			problems.append("The catalogue lists %s, but there is no %s." % [style.key(), front])
		for path: String in [front, part_path(style, "back")]:
			if FileAccess.file_exists(path) and not _is_kept_as_is(path):
				problems.append(
					(
						"%s will be missing from exported games. Select it, choose " % path
						+ '"Keep File (exported as is)" in the Import dock and reimport.'
					)
				)
	return problems


func _is_kept_as_is(path: String) -> bool:
	var settings := ConfigFile.new()
	if settings.load(path + ".import") != OK:
		return false
	return settings.get_value("remap", "importer", "") == "keep"
