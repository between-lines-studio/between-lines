class_name FloorDirectory
extends RefCounted

## The 30 office floors in number order, with their chapters and prerequisite graph. Floor
## numbers start at 1. A floor's id is its scene's base name, for example
## &"floor_03_visitor_log_nook", and is the key of its record in PlayerProfile.floor_records.
## Names come from docs/design/floor-challenge-guide.md and match the scene files. Floor 25
## "B1 Core Systems" stays in number order.
##
## Not the puzzle FloorCatalog in features/puzzles, which holds challenge configs.

const SCENE_FOLDER := "res://features/gameplay/scenes/levels"
const SCENE_EXTENSION := ".tscn"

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

const TITLES: Array[String] = [
	"Guest Area",
	"Reception Desk",
	"Visitor Log Nook",
	"Supply Counter",
	"Copy Prep",
	"Invoice Corner",
	"Stock Reconciliation",
	"Accounts Checkpoint",
	"Badge Gate",
	"Two-Lane Entry",
	"Priority Routing",
	"Escort Checkpoint",
	"Night Access",
	"Copy Room",
	"Mail Sorting",
	"Loading Dock",
	"Printer Station",
	"Filing Nook",
	"Cabinet Index",
	"Records Update",
	"Incoming Records",
	"Inventory Count",
	"Records Sweep",
	"Dispatch Control",
	"B1 Core Systems",
	"Workflow Templates",
	"Parameter Desk",
	"Directory Archive",
	"Prototype Workshop",
	"Recursive Records Vault",
]

## The first floor of each chapter, chapter 1 first. A chapter runs to the floor before the
## next chapter's first floor.
const CHAPTER_FIRST_FLOORS: Array[int] = [1, 9, 14, 18, 25, 26, 28]

const CHAPTER_TITLES: Array[String] = [
	"Lobby and Administration",
	"Security and Access",
	"Copy and Mail Operations",
	"Records and Dispatch",
	"B1 Core Systems",
	"Reusable Procedures",
	"Structured Records and Repeated Patterns",
]

## One-line chapter names for the map's chapter bands, already in capitals.
const CHAPTER_SHORTS: Array[String] = [
	"LOBBY",
	"SECURITY",
	"COPY & MAIL",
	"RECORDS",
	"CORE SYSTEMS",
	"PROCEDURES",
	"STRUCTURED RECORDS",
]

## Each floor's prerequisites, floor 1 first, from the graph in docs/ux/level_map.md. A floor
## opens when ALL of them are approved. Floor 1 is the only start. Every prerequisite is a
## lower floor number, so the graph has no cycles.
const PREREQUISITES: Array[Array] = [
	[],
	[1],
	[2],
	[3],
	[3],
	[4, 5],
	[6],
	[7],
	[3],
	[9],
	[10],
	[9],
	[11, 12],
	[8],
	[14],
	[9, 14],
	[15, 16],
	[8],
	[18],
	[19],
	[19],
	[21],
	[17, 20, 22],
	[23],
	[13, 24],
	[25],
	[26],
	[25],
	[27],
	[28, 29],
]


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
	return TITLES[floor_number - 1]


## The floor's scene path, or "" for an invalid number.
static func scene_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	return SCENE_FOLDER.path_join(String(IDS[floor_number - 1]) + SCENE_EXTENSION)


## The chapter (1 to chapter_count()) the floor belongs to, or 0 for an invalid number.
static func chapter_for(floor_number: int) -> int:
	if not is_valid(floor_number):
		return 0
	var chapter := 0
	for first: int in CHAPTER_FIRST_FLOORS:
		if floor_number < first:
			break
		chapter += 1
	return chapter


static func chapter_count() -> int:
	return CHAPTER_FIRST_FLOORS.size()


static func is_valid_chapter(chapter: int) -> bool:
	return chapter >= 1 and chapter <= CHAPTER_FIRST_FLOORS.size()


## "Lobby and Administration", or "" for an invalid chapter.
static func chapter_title(chapter: int) -> String:
	if not is_valid_chapter(chapter):
		return ""
	return CHAPTER_TITLES[chapter - 1]


## "LOBBY", for the band "CH 1 · LOBBY", or "" for an invalid chapter.
static func chapter_short(chapter: int) -> String:
	if not is_valid_chapter(chapter):
		return ""
	return CHAPTER_SHORTS[chapter - 1]


## The chapter's first floor, or 0 for an invalid chapter.
static func chapter_first_floor(chapter: int) -> int:
	if not is_valid_chapter(chapter):
		return 0
	return CHAPTER_FIRST_FLOORS[chapter - 1]


## The chapter's last floor, or 0 for an invalid chapter.
static func chapter_last_floor(chapter: int) -> int:
	if not is_valid_chapter(chapter):
		return 0
	if chapter == CHAPTER_FIRST_FLOORS.size():
		return IDS.size()
	return CHAPTER_FIRST_FLOORS[chapter] - 1


## The floors that must all be approved before this one opens, ascending. Empty for floor 1
## and for an invalid number.
static func prerequisites_for(floor_number: int) -> Array[int]:
	var result: Array[int] = []
	if not is_valid(floor_number):
		return result
	for prerequisite: int in PREREQUISITES[floor_number - 1]:
		result.append(prerequisite)
	result.sort()
	return result


## The floors that list this one as a prerequisite, ascending. Empty for an invalid number.
static func dependents_of(floor_number: int) -> Array[int]:
	var result: Array[int] = []
	if not is_valid(floor_number):
		return result
	for other: int in range(1, IDS.size() + 1):
		if PREREQUISITES[other - 1].has(floor_number):
			result.append(other)
	return result
