class_name FloorDirectory
extends RefCounted

## The 30 office floors in number order, with their chapters, briefs (objective, concept and
## the four request kinds), interpreter needs and a proposed prerequisite graph. Floor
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

## Each floor's objective, floor 1 first, copied from the Objective row of its brief in
## docs/design/floor-challenge-guide.md.
const OBJECTIVES: Array[String] = [
	"Open the visitor register and welcome the first guests.",
	"Keep visitor counts current as guests arrive.",
	"Save an intake snapshot while the live visitor count changes.",
	"Add deliveries to existing stock.",
	"Calculate forms packed across boxes.",
	"Check invoices with base amounts and repeated fees.",
	"Resolve mismatched office totals.",
	"Find why an invoice requests too many pages. The work order requests three copies.",
	"Open the gate for a valid badge.",
	"Route visitors through one of two lanes.",
	"Send service tickets to the correct lane.",
	"Admit a visitor only when both checks pass.",
	"Permit access when a badge or escort is present.",
	"Process print jobs with a known number of repetitions.",
	"Track a running total across repeated batches.",
	"Process parcels until none remain.",
	"Fix a print run that repeats once too many.",
	"Organize stock records as an ordered collection.",
	"Retrieve a record from a specified position.",
	"Correct one stock entry without changing the others.",
	"Add new stock records as deliveries arrive.",
	"Find the number of records in each collection.",
	"Visit every record and calculate the total quantity.",
	"Count queued jobs with positive quantities and prepare the report.",
	"Restore the clearance system after finding its threshold misconfigured.",
	"Package a repeated office routine as a reusable procedure.",
	"Reuse one procedure with different job details.",
	"Find and update records by their named keys.",
	"Create reusable supply-bin objects that keep their own values.",
	"Trace a routine that repeats by calling itself until it reaches a stopping condition.",
]

## Each floor's concept, floor 1 first, copied from the Concept row of its brief.
const CONCEPTS: Array[String] = [
	"Variables and assignment.",
	"Reassignment practice.",
	"Assigning a value from another variable.",
	"Addition.",
	"Multiplication.",
	"Order of operations.",
	"Arithmetic integration. No new concept.",
	"Debugging a faulty numeric value.",
	"Conditional tests. Comparisons are introduced as part of if.",
	"else.",
	"elif.",
	"Logical and.",
	"Logical or.",
	"Counted for loop using range.",
	"Accumulator pattern. Reuses loops and addition.",
	"while loop.",
	"Debug a faulty loop value.",
	"Lists.",
	"List indexing.",
	"Updating a list item.",
	"append.",
	"len.",
	"for item in list. Reuses loops and accumulation.",
	"Integration. No new concept.",
	"Debug and integration. No new concept.",
	"Defining and calling a function without parameters.",
	"Function parameters, arguments, and returned values.",
	"Dictionaries and key-value pairs.",
	"Classes, objects, attributes, and methods.",
	"Recursion, base cases, recursive calls, and call-stack tracing.",
]

## Each floor's four request kinds, C1 to C4, copied from the "#### C1: Guided" style
## headings of its brief. Free text, for example "Debug, Main request, and Explain".
const CHALLENGE_KINDS: Array[Array] = [
	["Guided", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Debug"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Debug"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Act", "Act", "Act", "Main request and Explain"],
	["Act", "Act", "Act", "Debug, Main request, and Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Explain"],
	["Guided", "Act", "Act", "Debug, Main request, and Explain"],
]

## The first floor whose cards need interpreter features the game doesn't have yet:
## functions, dictionaries, classes and recursion. See "Interpreter support required for
## Floors 26-30" in docs/design/floor-challenge-guide.md. Every floor from here on needs them.
const FIRST_INTERPRETER_FLOOR := 26

## PROPOSAL ONLY, not used for unlocking. LevelProgress unlocks floors one after another
## (floor n opens once floor n - 1 is approved) and never reads this graph. Kept as a design
## proposal, see Open question 1 in docs/ux/level_map.md, which records it but is not its
## source. Read as: each floor's prerequisites, floor 1 first; a floor would open when ALL of
## them are approved. Every prerequisite is a lower floor number, so the graph has no cycles.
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


## The floor's objective, or "" for an invalid number.
static func objective_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	return OBJECTIVES[floor_number - 1]


## The floor's concept, or "" for an invalid number.
static func concept_for(floor_number: int) -> String:
	if not is_valid(floor_number):
		return ""
	return CONCEPTS[floor_number - 1]


## The floor's four request kinds, C1 first, for example ["Guided", "Act", "Act", "Explain"].
## A new array each call. Empty for an invalid number.
static func challenge_kinds_for(floor_number: int) -> Array[String]:
	var result: Array[String] = []
	if not is_valid(floor_number):
		return result
	for kind: String in CHALLENGE_KINDS[floor_number - 1]:
		result.append(kind)
	return result


## Whether the floor's cards need interpreter features the game doesn't support yet, so it
## can't be played. True for floors 26-30 today. False for an invalid number.
static func needs_interpreter(floor_number: int) -> bool:
	return is_valid(floor_number) and floor_number >= FIRST_INTERPRETER_FLOOR


## PROPOSAL ONLY, see PREREQUISITES: not used for unlocking. The floors that would all have to
## be approved before this one opens, ascending. Empty for floor 1 and for an invalid number.
static func prerequisites_for(floor_number: int) -> Array[int]:
	var result: Array[int] = []
	if not is_valid(floor_number):
		return result
	for prerequisite: int in PREREQUISITES[floor_number - 1]:
		result.append(prerequisite)
	result.sort()
	return result


## PROPOSAL ONLY, see PREREQUISITES. The floors that list this one as a prerequisite,
## ascending. Empty for an invalid number.
static func dependents_of(floor_number: int) -> Array[int]:
	var result: Array[int] = []
	if not is_valid(floor_number):
		return result
	for other: int in range(1, IDS.size() + 1):
		if PREREQUISITES[other - 1].has(floor_number):
			result.append(other)
	return result
