class_name FloorDirectory
extends RefCounted

## The 30 office floors in number order, with their interpreter needs. Floor numbers
## start at 1. A floor's id is its scene's base name, for example &"floor_03_visitor_log_nook",
## and is the key of its record in PlayerProfile.floor_records. Floor 25 "B1 Core Systems" stays
## in number order.
##
## Each floor's brief (room name, objective, concept and its four challenges) is not copied
## here: it is read from the puzzles' floor file, features/puzzles/resources/puzzles/floors/
## floor_NN.tres, the same file the floor and the office memo use.
##
## Not the puzzle FloorCatalog in features/puzzles, which holds challenge configs.

const SCENE_FOLDER := "res://features/gameplay/scenes/levels"
const SCENE_EXTENSION := ".tscn"
## Each floor's brief, written for every code language by the puzzles feature.
const FLOOR_DATA_PATH := "res://features/puzzles/resources/puzzles/floors/floor_%02d.tres"
const FloorData := preload("res://features/puzzles/scripts/puzzles/floor_data.gd")

const IDS: Array[StringName] = [
	&"floor_01_guest_area",
	&"floor_02_reception_desk",
	&"floor_03_visitor_log_nook",
	&"floor_04_supply_counter",
	&"floor_05_copy_prep",
	&"floor_06_invoice_corner",
	&"floor_07_stock_reconciliation",
	&"floor_08_accounts_checkpoint",
	&"floor_09_badge_gate",
	&"floor_10_two_lane_entry",
	&"floor_11_priority_routing",
	&"floor_12_escort_checkpoint",
	&"floor_13_night_access",
	&"floor_14_copy_room",
	&"floor_15_mail_sorting",
	&"floor_16_loading_dock",
	&"floor_17_printer_station",
	&"floor_18_filing_nook",
	&"floor_19_cabinet_index",
	&"floor_20_records_update",
	&"floor_21_incoming_records",
	&"floor_22_inventory_count",
	&"floor_23_records_sweep",
	&"floor_24_dispatch_control",
	&"floor_25_b1_core_systems",
	&"floor_26_workflow_templates",
	&"floor_27_parameter_desk",
	&"floor_28_directory_archive",
	&"floor_29_prototype_workshop",
	&"floor_30_recursive_records_vault",
]

## The first floor whose cards need interpreter features the game doesn't have yet:
## functions, dictionaries, classes and recursion. See "Interpreter support required for
## Floors 26-30" in docs/design/floor-challenge-guide.md. Every floor from here on needs them.
const FIRST_INTERPRETER_FLOOR := 26

## Floor files already loaded, by floor number.
static var _briefs: Dictionary = {}


static func count() -> int:
	return IDS.size()


static func is_valid(floor_number: int) -> bool:
	return floor_number >= 1 and floor_number <= IDS.size()


## The floor's id, or &"" for a number outside 1 to count().
static func id_for(floor_number: int) -> StringName:
	if not is_valid(floor_number):
		return &""
	return IDS[floor_number - 1]


## The floor number with this id, or 0 if no floor has it.
static func number_for(floor_id: StringName) -> int:
	return IDS.find(floor_id) + 1


## "Visitor Log Nook", or "" for an invalid number.
static func title_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	var brief := brief_for(floor_number)
	return brief.room_name if brief != null else ""


## The floor's scene path, or "" for an invalid number.
static func scene_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	return SCENE_FOLDER.path_join(String(IDS[floor_number - 1]) + SCENE_EXTENSION)


## The floor's objective, or "" for an invalid number.
static func objective_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	var brief := brief_for(floor_number)
	return brief.objective if brief != null else ""


## The floor's concept, or "" for an invalid number.
static func concept_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	var brief := brief_for(floor_number)
	return brief.concept if brief != null else ""


## The floor's file from FLOOR_DATA_PATH, loaded once, or null for an invalid number or a
## missing file.
static func brief_for(floor_number: int) -> FloorData:
	if not is_valid(floor_number):
		return null
	if not _briefs.has(floor_number):
		_briefs[floor_number] = load(FLOOR_DATA_PATH % floor_number) as FloorData
	return _briefs[floor_number]


## Whether the floor's cards need interpreter features the game doesn't support yet, so it
## can't be played. True for floors 26-30 today. False for an invalid number.
static func needs_interpreter(floor_number: int) -> bool:
	return is_valid(floor_number) and floor_number >= FIRST_INTERPRETER_FLOOR
