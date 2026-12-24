class_name LevelMap
extends Control

## The floor directory (docs/ux/level_map.md): the rail with the SELECTED FLOOR card on the
## left and the branching board on the right, the Lift Lobby hub in the middle and one branch
## per chapter, each floor a node with its four requests (C1-C4) fanned beside it. It reads
## each floor's state from LevelProgress and only asks to enter: LevelProgress.check_entry
## decides first, the lift ride plays on OK, and FloorEntry.enter changes scene at the
## hand-off, so a locked or not-ready floor is refused in logic, not only by its look.
##
## Behind it the parked lift (OfficeLiftBackdrop, "Lift backdrop and arrival intro"): the first
## main-menu open of a session plays the intro ride up to the first-focus floor, later opens
## slide the UI in over the parked car, and GO TO FLOOR rides that same car.

signal floor_selected(floor_number: int)
signal challenge_selected(floor_number: int, index: int)
signal enter_requested(floor_number: int)
signal overview_toggled(on: bool)

## Where the map was opened from; it decides whether the intro plays (arrival_for).
enum OpenReason { MAIN_MENU, FROM_FLOOR }
## How the UI comes in on open.
enum Arrival { INTRO, UI_ONLY, INSTANT }

const MAIN_MENU_SCENE := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const MainMenuScript := preload("res://features/ui/scripts/ui/main_menu.gd")
const RAIL_WIDTH := 380.0
## The wider lift frame: the board's margins, left from the rail.
const BOARD_MARGIN_LEFT := 72.0
const BOARD_MARGIN_TOP := 72.0
const BOARD_MARGIN_RIGHT := 32.0
const BOARD_MARGIN_BOTTOM := 24.0
const LARGE_TEXT_BOARD_MARGIN_LEFT := 40.0
const LARGE_TEXT_BOARD_MARGIN_RIGHT := 24.0
## The UI over the lift: arrives in ARRIVAL_TIME (EASE_OUT), leaves in DEPART_TIME (EASE_IN);
## the intro starts the arrival at INTRO_UI_START. The board rises BOARD_RISE px as it arrives.
const ARRIVAL_TIME := 0.4
const DEPART_TIME := 0.25
const INTRO_UI_START := 2.0
const BOARD_RISE := 16.0
const INTRO_LIVE_TEXT := "Going up to the Floor Directory."
const BOARD_PADDING := 16.0
const BOARD_BORDER := 3
const BOARD_RADIUS := 10
const BOARD_SHADOW_SIZE := 6
const BOARD_SHADOW_OFFSET := Vector2(0, 5)
const HINT_BAND_GAP := 8.0
const HINT_BAND_HEIGHT := 48.0
const LARGE_TEXT_HINT_BAND_HEIGHT := 56.0
const TOOLBAR_INSET := 12.0
const KEY_GAP := 12.0
const TOOLBAR_HEIGHT := 40.0
const LARGE_TEXT_TOOLBAR_HEIGHT := 48.0
const TOOLBAR_MIN_WIDTH := 40.0
const TOOLBAR_TEXT_SIZE := 14
const SECTION_TEXT_SIZE := 14
const COUNT_TEXT_SIZE := 14
const BUTTON_HEIGHT := 44.0

const HEADING_TEXT := "FLOOR DIRECTORY"
const SECTION_TEXT := "SELECTED FLOOR"
const NOBODY_TEXT := "Nobody is clocked in."
const EVERY_FLOOR_TEXT := "Every floor is approved."
const REST_NOT_READY_TEXT := "Floors 1-%d approved. The rest are not ready yet."
const LOAD_ERROR_TEXT := "That floor's files are missing. Try another floor."
const NOT_READY_TEXT := "Not ready yet. This floor's cards can't run in the game."
const CANCELLED_TEXT := "Lift cancelled."
const OVERVIEW_ON_TEXT := "Overview on."
const OVERVIEW_OFF_TEXT := "Overview off."
const START_TEXT := "START"
const CHAPTER_TEXT := "CH"
const START_TOOLTIP := "Start, Lift Lobby (HOME / View)"

## Set by main_menu.gd before it opens the map, and by FloorEntry when a floor returns here.
static var open_reason := OpenReason.MAIN_MENU
## The full intro has started (or been skipped) this session.
static var intro_played := false

var _profile: PlayerProfile
var _settings: Node
var _states: Dictionary[int, OfficeFloorTile.Progress] = {}
var _large_text := false
var _reduce_motion := false
var _joypad := false
var _loading := false
var _riding_floor := 0
## The target the card shows: START, a floor (n, 0) or a request (n, 1-4).
var _selected := OfficeMapLayout.START
## Overview on/off is for screen readers only (level_map.md, Status note).
var _overview_announcer: Label
## The parked lift behind the UI, or null when lift_ride.tscn failed (OfficeDressing shows).
var _backdrop: OfficeLiftBackdrop
## How far the UI has arrived over the lift: 0 away (rail out, board clear, no dim), 1 in.
var _arrival := 1.0
var _arrival_tween: Tween
var _intro_running := false
## The target focused once the intro is over.
var _first_target := OfficeMapLayout.START

@onready var _board: Panel = %Board
@onready var _view: Control = %Viewport
@onready var _map: OfficeFloorMap = %FloorMap
@onready var _toolbar: HBoxContainer = %Toolbar
@onready var _prev_button: OfficePaperButton = %PrevChapterButton
@onready var _hub_button: OfficePaperButton = %HubButton
@onready var _next_button: OfficePaperButton = %NextChapterButton
@onready var _overview_button: OfficePaperButton = %OverviewButton
@onready var _key: OfficeMapKey = %Key
@onready var _hint_band: PanelContainer = %HintBand
@onready var _hints: OfficeControlHints = %ControlHints
@onready var _rail: PanelContainer = %Rail
@onready var _branding: OfficeMenuBranding = %Branding
@onready var _section_label: Label = %SectionHeading
@onready var _count_label: Label = %ApprovedCount
@onready var _card: OfficeFloorCard = %FloorCard
@onready var _go_button: OfficePaperButton = %GoButton
@onready var _back_button: OfficePaperButton = %BackButton
@onready var _click: AudioStreamPlayer = %ButtonClickSfx
@onready var _status_note: OfficeStatusNote = $StatusNote
@onready var _ride_host: OfficeLiftRideHost = %LiftRideHost


func _ready() -> void:
	resized.connect(_layout)
	_overview_announcer = _make_announcer()
	_profile = _active_profile()
	_style()
	_hints.set_rows(control_rows())
	_map.floor_selected.connect(_on_floor_selected)
	_map.challenge_selected.connect(_on_challenge_selected)
	_map.enter_requested.connect(_on_enter_requested)
	_map.overview_toggled.connect(_on_overview_toggled)
	_prev_button.pressed.connect(_on_prev_chapter_pressed)
	_hub_button.pressed.connect(_on_hub_pressed)
	_next_button.pressed.connect(_on_next_chapter_pressed)
	_overview_button.toggled.connect(_on_overview_button_toggled)
	_go_button.pressed.connect(_on_go_pressed)
	_back_button.pressed.connect(_on_back_pressed)
	_ride_host.handed_off.connect(_on_ride_handed_off)
	_ride_host.cancelled.connect(_on_ride_cancelled)
	_status_note.visibility_changed.connect(_layout)
	_refresh_states()
	_joypad = OfficeControlHints.last_device == OfficeControlHints.InputDevice.JOYPAD
	_hints.set_input_device(OfficeControlHints.last_device)
	_follow_user_settings()
	_link_focus()
	_setup_backdrop()
	_layout()
	var first := Vector2i(first_focus_floor(_profile, FloorEntry.last_entered_floor), 0)
	if first.x == 0:
		first = OfficeMapLayout.START
	_first_target = first
	var arrival_kind := arrival_for(open_reason, intro_played, _reduce_motion, _backdrop != null)
	# The intro focuses only once the UI is in (or on skip), so it doesn't talk over the ride.
	_map.centre_on(first, false, arrival_kind != Arrival.INTRO)
	_show_card(first)
	_arrive(arrival_kind, first.x)


func _input(event: InputEvent) -> void:
	var was_pointer := OfficeUiStyle.pointer_mode()
	OfficeUiStyle.track_focus_ring(event, get_tree())
	var device := MainMenuScript.input_device_of(event)
	if device != OfficeControlHints.InputDevice.NONE:
		OfficeControlHints.last_device = device
		_hints.set_input_device(device)
		var joypad := device == OfficeControlHints.InputDevice.JOYPAD
		if joypad != _joypad:
			_joypad = joypad
			if _backdrop != null:
				_backdrop.set_skip_joypad(joypad)
			# The branch tips' "Next up" line names RB on a controller.
			_refresh_descriptions()
			_show_card(_selected)
	if was_pointer and not OfficeUiStyle.pointer_mode():
		_show_card(_selected)
	_consume_intro_input(event)


func _unhandled_input(event: InputEvent) -> void:
	if _loading or _ride_host.is_active():
		return
	if event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if _map.is_overview():
			_set_overview(false)
		else:
			_on_back_pressed()
	elif _is_action(event, [&"ui_page_up", &"map_prev_chapter"]):
		get_viewport().set_input_as_handled()
		_jump_chapter(-1)
	elif _is_action(event, [&"ui_page_down", &"map_next_chapter"]):
		get_viewport().set_input_as_handled()
		_jump_chapter(1)
	elif _is_action(event, [&"ui_home", &"map_hub"]):
		get_viewport().set_input_as_handled()
		_map.centre_on(OfficeMapLayout.START, true)
	elif _is_action(event, [&"map_overview"]):
		get_viewport().set_input_as_handled()
		_set_overview(not _map.is_overview())


static func _is_action(event: InputEvent, actions: Array[StringName]) -> bool:
	for action: StringName in actions:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			return true
	return false


## The hint band (level_map.md, Copy): five items, one keycap each, a controller cap for all.
static func control_rows() -> Array[Dictionary]:
	return [
		{"keys": ["ARROWS"], "joypad_keys": [OfficeIcons.DPAD], "label": "Move"},
		{"keys": ["ENTER"], "joypad_keys": ["(A)"], "label": "Go"},
		{"keys": ["ESC"], "joypad_keys": ["(B)"], "label": "Back"},
		{"keys": ["PG UP/DN"], "joypad_keys": ["LB/RB"], "label": "Chapter"},
		{"keys": ["Z"], "joypad_keys": ["(Y)"], "label": "Overview"},
	]


## The state each floor shows, as LevelProgress reports it. A floor whose cards need
## interpreter features the game lacks is NOT READY whatever else is true (check_entry
## refuses it first). The lowest unlocked, unapproved playable floor is next up; next_floor
## is 0 once none is left, so then no floor is next up.
static func floor_state(profile: PlayerProfile, floor_number: int) -> OfficeFloorTile.Progress:
	return _state_with_next(profile, floor_number, LevelProgress.next_floor(profile))


static func _state_with_next(
	profile: PlayerProfile, floor_number: int, next_up: int
) -> OfficeFloorTile.Progress:
	if FloorDirectory.needs_interpreter(floor_number):
		return OfficeFloorTile.Progress.NOT_READY
	return OfficeFloorTile.progress_for(
		LevelProgress.is_unlocked(profile, floor_number),
		LevelProgress.is_approved(profile, floor_number),
		next_up != 0 and next_up == floor_number
	)


## The floor that takes focus when the map opens (level_map.md, First focus): after returning
## from a floor that is now approved, the next floor; otherwise the floor just left; otherwise
## the next floor. 0 means START: every floor approved, or the rest NOT READY. Never a locked
## or not-ready floor.
static func first_focus_floor(profile: PlayerProfile, returning_from: int) -> int:
	var returned := (
		FloorDirectory.is_valid(returning_from)
		and not FloorDirectory.needs_interpreter(returning_from)
		and LevelProgress.is_unlocked(profile, returning_from)
	)
	if returned and not LevelProgress.is_approved(profile, returning_from):
		return returning_from
	var next_up := LevelProgress.next_floor(profile)
	if FloorDirectory.is_valid(next_up):
		return next_up
	return 0


## Where Page Down (direction 1) or Page Up (-1) lands from a target's chapter: the first
## floor of the next or previous chapter, wrapping 7 -> 1 and 1 -> 7. From START (chapter
## 0) Page Down goes to chapter 1 and Page Up to chapter 7.
static func chapter_jump_target(chapter: int, direction: int) -> int:
	var chapters := FloorDirectory.chapter_count()
	var target := chapter + direction
	if chapter == 0:
		target = 1 if direction > 0 else chapters
	target = posmod(target - 1, chapters) + 1
	return FloorDirectory.chapter_first_floor(target)


## "3 of 30 approved", "All 30 approved", or "" with nobody clocked in.
static func count_text(profile: PlayerProfile) -> String:
	if profile == null:
		return ""
	var total := FloorDirectory.count()
	var approved := LevelProgress.approved_count(profile)
	if approved >= total:
		return "All %d approved" % total
	return "%d of %d approved" % [approved, total]


## START's card note: the next floor, every floor approved, the approved run when the rest are
## not ready (next_floor is 0 but not every floor is approved), or nobody clocked in.
static func hub_note(profile: PlayerProfile) -> String:
	if profile == null:
		return NOBODY_TEXT
	var next_up := LevelProgress.next_floor(profile)
	if next_up != 0:
		return "Your next floor is Floor %d." % next_up
	var approved := LevelProgress.approved_count(profile)
	if approved >= FloorDirectory.count():
		return EVERY_FLOOR_TEXT
	return REST_NOT_READY_TEXT % approved


## "Locked until Floor 3 is approved.", the same sentence as the card's note.
static func locked_text(blocking: int) -> String:
	return OfficeFloorCard.note_for(OfficeFloorTile.Progress.LOCKED, blocking)


## The refusal line for a check_entry result other than OK.
static func refusal_text(result: Error, _floor_number: int, blocking: int) -> String:
	match result:
		ERR_UNAVAILABLE:
			return NOT_READY_TEXT
		ERR_UNAUTHORIZED:
			return locked_text(blocking)
	return LOAD_ERROR_TEXT


## A floor's accessible description (level_map.md, Accessibility).
## A chapter end adds "Last floor of Chapter {c}."; an approved branch tip adds the way back
## to the trunk (trunk_return_line), naming RB when joypad.
static func floor_description(
	floor_number: int, state: OfficeFloorTile.Progress, blocking: int, joypad: bool = false
) -> String:
	var chapter := FloorDirectory.chapter_for(floor_number)
	var text := (
		"Chapter %d, %s. %s Concept: %s"
		% [
			chapter,
			FloorDirectory.chapter_title(chapter),
			FloorDirectory.objective_for(floor_number),
			FloorDirectory.concept_for(floor_number),
		]
	)
	if state == OfficeFloorTile.Progress.LOCKED and blocking > 0:
		text += " " + OfficeFloorCard.note_for(state, blocking)
	elif state == OfficeFloorTile.Progress.NOT_READY:
		text += " " + NOT_READY_TEXT
	if OfficeMapLayout.is_chapter_end(floor_number):
		text += " Last floor of Chapter %d." % chapter
	var trunk_line := chapter_end_note(floor_number, state, joypad)
	if not trunk_line.is_empty():
		text += " " + trunk_line
	return text


## The line an approved branch tip adds to its card note and description; "" otherwise.
static func chapter_end_note(
	floor_number: int, state: OfficeFloorTile.Progress, joypad: bool
) -> String:
	if state != OfficeFloorTile.Progress.APPROVED:
		return ""
	return OfficeMapLayout.trunk_return_line(floor_number, joypad)


## Tries to enter floor_number. On OK from LevelProgress.check_entry the lift ride starts and
## the scene changes at its hand-off; any other result shows its refusal and plays no ride.
func activate_floor(floor_number: int) -> Error:
	if _loading or _ride_host.is_active():
		return ERR_BUSY
	var node := _map.floor_node(floor_number)
	var result := LevelProgress.check_entry(_profile, floor_number)
	match result:
		OK:
			enter_requested.emit(floor_number)
			_start_ride(floor_number)
		ERR_UNAVAILABLE:
			_show_card(Vector2i(floor_number, 0))
			_status_note.set_status_strip(NOT_READY_TEXT, node, _view)
		ERR_UNAUTHORIZED:
			if _states.get(floor_number) != OfficeFloorTile.Progress.LOCKED:
				_states[floor_number] = OfficeFloorTile.Progress.LOCKED
				_map.set_states(_states, LevelProgress.approved_count(_profile))
			_show_card(Vector2i(floor_number, 0))
			_status_note.set_status_strip(locked_text(_blocking(floor_number)), node, _view)
		_:
			_status_note.set_status_strip(LOAD_ERROR_TEXT, node, _view)
	return result


func map() -> OfficeFloorMap:
	return _map


func card() -> OfficeFloorCard:
	return _card


func ride_host() -> OfficeLiftRideHost:
	return _ride_host


func status_note() -> OfficeStatusNote:
	return _status_note


## The Tab order: START, floors 1-30, the toolbar, GO TO FLOOR, BACK, then round again.
func tab_order() -> Array[Control]:
	var order: Array[Control] = _map.tab_stops()
	order.append_array([_prev_button, _hub_button, _next_button, _overview_button])
	order.append_array([_go_button, _back_button])
	return order


func _start_ride(floor_number: int) -> void:
	_riding_floor = floor_number
	_status_note.hide_note()
	_card.show_floor(
		floor_number,
		_states.get(floor_number, OfficeFloorTile.Progress.OPEN),
		_blocking(floor_number),
		OfficeFloorCard.loading_note(floor_number)
	)
	_map.set_input_locked(true)
	if _backdrop == null:
		_rail.visible = false
	else:
		# The UI leaves over DEPART_TIME while the same car sets off (no ink, no cut).
		_tween_arrival(0.0, DEPART_TIME, Tween.EASE_IN)
	_ride_host.start(floor_number, _reduce_motion, _large_text, _joypad)
	if _backdrop != null:
		_backdrop.redraw()


func _on_ride_handed_off(floor_number: int, preloaded: PackedScene) -> void:
	_loading = true
	var result := FloorEntry.enter(get_tree(), _profile, floor_number, preloaded)
	if result == OK:
		return
	_loading = false
	_end_ride()
	if _backdrop != null:
		_backdrop.park(floor_number, DEPART_TIME)
	var node := _map.floor_node(floor_number)
	_map.focus_target(Vector2i(floor_number, 0), false)
	_status_note.set_status_strip(
		refusal_text(result, floor_number, _blocking(floor_number)), node, _view
	)


func _on_ride_cancelled(floor_number: int) -> void:
	_end_ride()
	if _backdrop != null:
		# The host parked the car; it turns back to the backdrop framing as the UI returns.
		_backdrop.park(_backdrop.ride().parked_floor, DEPART_TIME)
	_map.focus_target(
		_selected if _selected.x == floor_number else Vector2i(floor_number, 0), false
	)
	_show_card(_selected)
	_status_note.set_status_strip(CANCELLED_TEXT, _map.control_for(_selected), _view)


func _end_ride() -> void:
	_ride_host.close()
	_rail.visible = true
	_tween_arrival(1.0, DEPART_TIME, Tween.EASE_OUT)
	_map.set_input_locked(false)
	_riding_floor = 0


func _on_enter_requested(floor_number: int) -> void:
	_play_click()
	activate_floor(floor_number)


func _on_go_pressed() -> void:
	_play_click()
	var floor_number := _selected.x
	if _selected == OfficeMapLayout.START:
		floor_number = LevelProgress.next_floor(_profile) if _profile != null else 0
		if floor_number == 0:
			# Every floor approved, the rest not ready, or nobody clocked in.
			_status_note.set_status_strip(hub_note(_profile), _go_button, _view)
			return
	activate_floor(floor_number)


func _on_back_pressed() -> void:
	_play_click()
	_return_to_menu()


func _return_to_menu() -> void:
	if _loading:
		return
	MainMenuScript.focus_on_open = OfficeMenuRail.NEW_GAME_ACTION
	_loading = true
	if get_tree().change_scene_to_file(MAIN_MENU_SCENE) != OK:
		_loading = false
		MainMenuScript.focus_on_open = &""


func _on_prev_chapter_pressed() -> void:
	_play_click()
	_jump_chapter(-1)


func _on_next_chapter_pressed() -> void:
	_play_click()
	_jump_chapter(1)


func _on_hub_pressed() -> void:
	_play_click()
	_map.centre_on(OfficeMapLayout.START, true)


func _on_overview_button_toggled(on: bool) -> void:
	_play_click()
	_set_overview(on)


func _set_overview(on: bool) -> void:
	_map.set_overview(on)


func _on_overview_toggled(on: bool) -> void:
	if _overview_button.button_pressed != on:
		_overview_button.set_pressed_no_signal(on)
	_overview_button.icon_id = OfficeIcons.BOX_CHECKED if on else OfficeIcons.BOX_EMPTY
	_announce_overview(OVERVIEW_ON_TEXT if on else OVERVIEW_OFF_TEXT)
	overview_toggled.emit(on)


func _jump_chapter(direction: int) -> void:
	var chapter := (
		0 if _selected == OfficeMapLayout.START else FloorDirectory.chapter_for(_selected.x)
	)
	_map.focus_target(Vector2i(chapter_jump_target(chapter, direction), 0))


func _on_floor_selected(floor_number: int) -> void:
	var target := OfficeMapLayout.START if floor_number == 0 else Vector2i(floor_number, 0)
	_show_card(target)
	if floor_number > 0:
		floor_selected.emit(floor_number)


func _on_challenge_selected(floor_number: int, index: int) -> void:
	_show_card(Vector2i(floor_number, index))
	challenge_selected.emit(floor_number, index)


func _show_card(target: Vector2i) -> void:
	_selected = target
	if target == OfficeMapLayout.START or not FloorDirectory.is_valid(target.x):
		_selected = OfficeMapLayout.START
		_card.show_hub(hub_note(_profile))
		return
	var state: OfficeFloorTile.Progress = _states.get(target.x, OfficeFloorTile.Progress.LOCKED)
	_card.show_floor(
		target.x, state, _blocking(target.x), "", target.y, _card_extra(target.x, state)
	)


## The lines a chapter end adds under its card note: "End of Chapter {c}" and, on an approved
## branch tip, the way back to the trunk.
func _card_extra(floor_number: int, state: OfficeFloorTile.Progress) -> String:
	if not OfficeMapLayout.is_chapter_end(floor_number):
		return ""
	var lines := PackedStringArray([OfficeMapLayout.chapter_end_line(floor_number)])
	var trunk_line := chapter_end_note(floor_number, state, _joypad)
	if not trunk_line.is_empty():
		lines.append(trunk_line)
	return "\n".join(lines)


## Reads every floor's state from LevelProgress and the count from the profile.
## next_floor is read once here rather than once per floor.
func _refresh_states() -> void:
	_states.clear()
	var next_up := LevelProgress.next_floor(_profile)
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		_states[floor_number] = _state_with_next(_profile, floor_number, next_up)
	var approved := LevelProgress.approved_count(_profile) if _profile != null else 0
	_map.set_states(_states, approved)
	_refresh_descriptions()
	_count_label.text = count_text(_profile)


## Each floor's and request's accessible description, from the current states and device.
func _refresh_descriptions() -> void:
	for floor_number: int in _states:
		var state: OfficeFloorTile.Progress = _states[floor_number]
		_map.set_description(
			Vector2i(floor_number, 0),
			floor_description(floor_number, state, _blocking(floor_number), _joypad)
		)
		var kinds := FloorDirectory.challenge_kinds_for(floor_number)
		for index: int in range(1, kinds.size() + 1):
			_map.set_description(
				Vector2i(floor_number, index),
				OfficeMapLayout.request_accessible_description(kinds[index - 1])
			)


func _blocking(floor_number: int) -> int:
	if _profile == null:
		return maxi(1, floor_number - 1)
	return LevelProgress.blocking_floor(_profile, floor_number)


func _active_profile() -> PlayerProfile:
	if not is_inside_tree():
		return null
	var session := get_node_or_null(^"/root/ProfileSession")
	if session == null or not session.has_method(&"active_profile"):
		return null
	return session.call(&"active_profile") as PlayerProfile


## Tab and Shift+Tab run hub -> floors 1-30 -> toolbar -> GO TO FLOOR -> BACK and wrap. The
## map's own arrows decide everything else, so Godot's spatial focus never moves focus there.
func _link_focus() -> void:
	var order := tab_order()
	for index: int in order.size():
		var control := order[index]
		control.focus_next = order[(index + 1) % order.size()].get_path()
		control.focus_previous = order[posmod(index - 1, order.size())].get_path()
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var floor_control := _map.floor_node(floor_number)
		for index: int in range(1, OfficeMapLayout.REQUEST_COUNT + 1):
			var request := _map.request_node(floor_number, index)
			request.focus_next = floor_control.focus_next
			request.focus_previous = floor_control.get_path()
	for button: Control in [_prev_button, _hub_button, _next_button, _overview_button]:
		var own := button.get_path()
		button.focus_neighbor_top = own
		button.focus_neighbor_bottom = own
	_go_button.focus_neighbor_top = _go_button.get_path()
	_go_button.focus_neighbor_bottom = _back_button.get_path()
	_back_button.focus_neighbor_top = _go_button.get_path()
	_back_button.focus_neighbor_bottom = _back_button.get_path()
	for button: Control in [_go_button, _back_button]:
		button.focus_neighbor_left = button.get_path()
		button.focus_neighbor_right = button.get_path()
	_prev_button.focus_neighbor_left = _prev_button.get_path()
	_overview_button.focus_neighbor_right = _overview_button.get_path()


func _play_click() -> void:
	if _click != null and _click.stream != null:
		_click.play()


## The rail at the left, the board in board_rect() (the wider lift frame), the viewport inside
## its padding with the hint band under it, and the toolbar and KEY card top-right. The arrival
## over the lift offsets the rail and board; at 1 both sit exactly where they rest.
func _layout() -> void:
	if not is_node_ready():
		return
	var board_rect := board_rect_for(size, _large_text)
	_board.size = board_rect.size
	_place_arrival()
	var band_height := LARGE_TEXT_HINT_BAND_HEIGHT if _large_text else HINT_BAND_HEIGHT
	var inner := Rect2(
		Vector2(BOARD_PADDING, BOARD_PADDING), board_rect.size - Vector2.ONE * BOARD_PADDING * 2.0
	)
	_view.position = inner.position
	_view.size = Vector2(inner.size.x, inner.size.y - band_height - HINT_BAND_GAP)
	_hint_band.position = Vector2(inner.position.x, _view.position.y + _view.size.y + HINT_BAND_GAP)
	_hint_band.size = Vector2(inner.size.x, band_height)
	var toolbar_size := _toolbar.get_combined_minimum_size()
	_toolbar.size = toolbar_size
	_toolbar.position = Vector2(_view.size.x - TOOLBAR_INSET - toolbar_size.x, TOOLBAR_INSET)
	var key_size := _key.get_combined_minimum_size()
	_key.size = key_size
	_key.position = Vector2(
		_view.size.x - TOOLBAR_INSET - key_size.x, _toolbar.position.y + toolbar_size.y + KEY_GAP
	)
	var reserved: Array[Rect2] = [
		Rect2(_toolbar.position, toolbar_size), Rect2(_key.position, key_size)
	]
	# While a note shows, the strip along the viewport's bottom is out of the camera safe area.
	var strip := _status_note.strip_height() if _status_note.is_strip() else 0.0
	_map.set_reserved_rects(reserved, strip)


func _style() -> void:
	var board := StyleBoxFlat.new()
	board.bg_color = OfficeUiStyle.SIDEBAR
	board.border_color = OfficeUiStyle.KRAFT_DARK
	board.set_border_width_all(BOARD_BORDER)
	board.set_corner_radius_all(BOARD_RADIUS)
	board.shadow_color = OfficeUiStyle.SHADOW
	board.shadow_size = BOARD_SHADOW_SIZE
	board.shadow_offset = BOARD_SHADOW_OFFSET
	board.anti_aliasing = true
	_board.add_theme_stylebox_override(&"panel", board)
	OfficeLiftBackdrop.add_keyline(_board, BOARD_RADIUS, false)
	var band := StyleBoxFlat.new()
	band.bg_color = OfficeUiStyle.SIDEBAR_EDGE
	band.border_color = OfficeUiStyle.PAPER_EDGE
	band.border_width_top = 1
	band.content_margin_left = 12
	band.content_margin_right = 12
	_hint_band.add_theme_stylebox_override(&"panel", band)
	var rail := StyleBoxFlat.new()
	rail.bg_color = OfficeUiStyle.SIDEBAR
	rail.border_color = OfficeUiStyle.KRAFT_DARK
	rail.border_width_right = OfficeMenuRail.EDGE_WIDTH
	rail.shadow_color = OfficeUiStyle.SHADOW
	rail.shadow_size = OfficeMenuRail.SHADOW_SIZE
	rail.shadow_offset = OfficeMenuRail.SHADOW_OFFSET
	_rail.add_theme_stylebox_override(&"panel", rail)
	OfficeLiftBackdrop.add_keyline(_rail, 0, true)
	_branding.title_text = HEADING_TEXT
	_section_label.text = SECTION_TEXT
	_section_label.add_theme_color_override(&"font_color", OfficeUiStyle.TAPE)
	OfficeUiStyle.style_text(_section_label, OfficeUiStyle.DISPLAY_FONT, SECTION_TEXT_SIZE, true)
	_count_label.add_theme_color_override(&"font_color", OfficeUiStyle.QUIET_TEXT)
	OfficeUiStyle.style_text(_count_label, OfficeUiStyle.BODY_FONT, COUNT_TEXT_SIZE)
	_go_button.icon_id = OfficeIcons.FORWARD
	_back_button.icon_id = OfficeIcons.BACK
	for button: OfficePaperButton in [_go_button, _back_button]:
		button.custom_minimum_size.y = BUTTON_HEIGHT
		button.accessibility_name = button.text.capitalize()
	# "← CH" is the BACK icon then "CH"; "CH →" is "CH" then the FORWARD icon; START has none.
	_prev_button.text = CHAPTER_TEXT
	_hub_button.text = START_TEXT
	_next_button.text = CHAPTER_TEXT
	_prev_button.icon_id = OfficeIcons.BACK
	_hub_button.icon_id = &""
	_next_button.icon_id = OfficeIcons.FORWARD
	_next_button.icon_after_text = true
	_prev_button.centre_icon_group = true
	_next_button.centre_icon_group = true
	_overview_button.icon_id = OfficeIcons.BOX_EMPTY
	_prev_button.tooltip_text = "Previous chapter"
	_hub_button.tooltip_text = START_TOOLTIP
	_next_button.tooltip_text = "Next chapter"
	_overview_button.tooltip_text = "Overview"
	_prev_button.accessibility_name = "Previous chapter"
	_hub_button.accessibility_name = "Start"
	_next_button.accessibility_name = "Next chapter"
	_overview_button.accessibility_name = "Overview"
	_style_toolbar()


func _style_toolbar() -> void:
	var height := LARGE_TEXT_TOOLBAR_HEIGHT if _large_text else TOOLBAR_HEIGHT
	for button: OfficePaperButton in [_prev_button, _hub_button, _next_button, _overview_button]:
		button.custom_minimum_size = Vector2(TOOLBAR_MIN_WIDTH, height)
		button.add_theme_font_size_override(
			&"font_size", OfficeUiStyle.text_size(TOOLBAR_TEXT_SIZE, _large_text)
		)


func _follow_user_settings() -> void:
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings == null:
		return
	_settings.connect(&"setting_changed", _on_setting_changed)
	_apply_reduce_motion(_settings.get(&"reduce_motion"))
	_apply_large_text(_settings.get(&"large_text"))


func _on_setting_changed(key: StringName) -> void:
	match key:
		&"reduce_motion":
			_apply_reduce_motion(_settings.get(&"reduce_motion"))
		&"large_text":
			_apply_large_text(_settings.get(&"large_text"))


func _apply_reduce_motion(enabled: bool) -> void:
	_reduce_motion = enabled
	_map.reduce_motion = enabled
	_status_note.set_reduced_motion(enabled)
	if _backdrop != null:
		_backdrop.set_reduce_motion(enabled)
		if enabled:
			_skip_intro()


func _apply_large_text(enabled: bool) -> void:
	_large_text = enabled
	if _backdrop != null:
		_backdrop.set_large_text(enabled)
	_branding.set_large_text(enabled)
	OfficeUiStyle.apply_large_text(_section_label, enabled)
	OfficeUiStyle.apply_large_text(_count_label, enabled)
	_card.set_large_text(enabled)
	_hints.set_large_text(enabled)
	_status_note.set_large_text(enabled)
	_map.set_large_text(enabled)
	_key.set_large_text(enabled)
	_ride_host.set_large_text(enabled)
	_style_toolbar()
	_layout()


## Test hooks: the screen without UserSettings.
func set_reduce_motion_for_test(enabled: bool) -> void:
	_apply_reduce_motion(enabled)


func set_large_text_for_test(enabled: bool) -> void:
	_apply_large_text(enabled)


## A polite live label the screen reader hears but nobody sees: in the tree and visible, so it
## is exposed, but fully transparent and 1 px, behind everything.
func _make_announcer() -> Label:
	var label := Label.new()
	label.name = "OverviewAnnouncer"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.size = Vector2.ONE
	label.modulate = Color(1, 1, 1, 0)
	label.accessibility_live = AccessibilityServer.LIVE_POLITE
	add_child(label)
	move_child(label, 0)
	return label


## Overview on/off: announced, never shown. Cleared first so a repeat is announced again.
func _announce_overview(text: String) -> void:
	_overview_announcer.text = ""
	_overview_announcer.set_deferred(&"text", text)


func overview_announcement() -> String:
	return _overview_announcer.text


## How the UI comes in (level_map.md, When the intro plays): never an intro with reduce_motion
## (the UI is in at once) or without the backdrop (as before it); the full intro on the session's
## first main-menu open; otherwise the UI slides in over the parked car.
static func arrival_for(
	reason: OpenReason, played: bool, reduce_motion: bool, backdrop_ok: bool
) -> Arrival:
	if reduce_motion or not backdrop_ok:
		return Arrival.INSTANT
	if reason == OpenReason.MAIN_MENU and not played:
		return Arrival.INTRO
	return Arrival.UI_ONLY


## The board's rect in the wider lift frame for a canvas of that size (level_map.md, Wider lift
## frame): 72/72/32/24 from the rail and edges, 40 and 24 left and right with large_text.
static func board_rect_for(canvas: Vector2, large_text: bool) -> Rect2:
	var left := LARGE_TEXT_BOARD_MARGIN_LEFT if large_text else BOARD_MARGIN_LEFT
	var right := LARGE_TEXT_BOARD_MARGIN_RIGHT if large_text else BOARD_MARGIN_RIGHT
	return Rect2(
		Vector2(RAIL_WIDTH + left, BOARD_MARGIN_TOP),
		Vector2(
			canvas.x - RAIL_WIDTH - left - right, canvas.y - BOARD_MARGIN_TOP - BOARD_MARGIN_BOTTOM
		)
	)


func is_intro_running() -> bool:
	return _intro_running


func arrival() -> float:
	return _arrival


func backdrop() -> OfficeLiftBackdrop:
	return _backdrop


## Puts the lift behind the UI: LiftBackdrop, then LiftDim, under everything; the intro's ink and
## skip plate over everything. Without it OfficeDressing stays, with no intro and no error.
func _setup_backdrop() -> void:
	_backdrop = OfficeLiftBackdrop.attach(self, _ride_host)
	if _backdrop == null:
		return
	_backdrop.set_reduce_motion(_reduce_motion)
	_backdrop.set_large_text(_large_text)
	_backdrop.set_skip_joypad(_joypad)
	_backdrop.paused_changed.connect(_on_backdrop_paused)


func _arrive(kind: Arrival, first_floor: int) -> void:
	match kind:
		Arrival.INTRO:
			intro_played = true
			_start_intro(first_floor)
		Arrival.UI_ONLY:
			# The idle shake waits for the UI to arrive, then fades in.
			var ride := _backdrop.ride()
			_backdrop.park(FloorEntry.last_entered_floor)
			_set_arrival(0.0)
			_tween_arrival(1.0, ARRIVAL_TIME, Tween.EASE_OUT)
			ride.set_shake_enabled(false)
			_arrival_tween.tween_callback(ride.set_shake_enabled.bind(true))
		Arrival.INSTANT:
			if _backdrop != null:
				_backdrop.park(FloorEntry.last_entered_floor)
			_set_arrival(1.0)


## The full intro (Intro sequence): the UI is away and unfocused until 2.0 s, then arrives with
## the camera's turn to the backdrop framing; the first press skips it.
func _start_intro(park_floor: int) -> void:
	_intro_running = true
	_set_arrival(0.0)
	_announce_overview(INTRO_LIVE_TEXT)
	_backdrop.ride().intro_finished.connect(_end_intro, CONNECT_ONE_SHOT)
	_backdrop.begin_intro(park_floor, _joypad)
	_kill_arrival()
	_arrival_tween = create_tween()
	_arrival_tween.tween_interval(INTRO_UI_START)
	_arrival_tween.tween_callback(_focus_first)
	_arrival_tween.tween_callback(_backdrop.hide_skip_plate)
	(
		_arrival_tween
		. tween_method(_set_arrival, 0.0, 1.0, ARRIVAL_TIME)
		. set_trans(Tween.TRANS_CUBIC)
		. set_ease(Tween.EASE_OUT)
	)
	if _backdrop.is_paused():
		_arrival_tween.pause()


## The skip: the car jumps to its parked end (which emits intro_finished), the UI is in at once.
func _skip_intro() -> void:
	if not _intro_running:
		return
	_backdrop.ride().finish_intro()
	_end_intro()


## The first focus, once, through the normal opening fit: as the UI starts to arrive, or on skip.
func _focus_first() -> void:
	if _map.focused_target() == OfficeMapLayout.NONE:
		_map.centre_on(_first_target)


func _end_intro() -> void:
	if not _intro_running:
		return
	_intro_running = false
	_kill_arrival()
	_set_arrival(1.0)
	_backdrop.end_intro()
	_focus_first()


## During the intro the first press only skips (OfficeLiftBackdrop.consume_skip).
func _consume_intro_input(event: InputEvent) -> void:
	if _backdrop != null and _backdrop.consume_skip(event, _intro_running):
		_skip_intro()


func _on_backdrop_paused(paused: bool) -> void:
	if _arrival_tween == null or not _arrival_tween.is_valid():
		return
	if paused:
		_arrival_tween.pause()
	else:
		_arrival_tween.play()


func _tween_arrival(to: float, seconds: float, ease_type: Tween.EaseType) -> void:
	_kill_arrival()
	if _backdrop == null:
		_set_arrival(1.0)
		return
	if _reduce_motion or seconds <= 0.0:
		_set_arrival(to)
		return
	_arrival_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)
	_arrival_tween.tween_method(_set_arrival, _arrival, to, seconds)
	if _backdrop.is_paused():
		_arrival_tween.pause()


## Stops the arrival where it is. A UI-only arrival holds the shake off until it ends, so a
## press that cuts it short (GO during the 0.4 s) must turn the shake back on here.
func _kill_arrival() -> void:
	if _arrival_tween != null:
		_arrival_tween.kill()
		_arrival_tween = null
	if _backdrop != null:
		_backdrop.ride().set_shake_enabled(true)


func _set_arrival(amount: float) -> void:
	_arrival = amount
	_board.modulate.a = amount
	if _backdrop != null:
		_backdrop.dim.modulate.a = amount
	_place_arrival()


## The rail and board at the arrival: both at rest at 1, the rail out left and the board
## BOARD_RISE lower at 0.
func _place_arrival() -> void:
	_board.position = (
		board_rect_for(size, _large_text).position + Vector2(0.0, BOARD_RISE * (1.0 - _arrival))
	)
	# Offsets, not position: setting position would bake a transient first-frame size into the
	# anchored rail's offsets.
	_rail.offset_left = -RAIL_WIDTH * (1.0 - _arrival)
	_rail.offset_right = _rail.offset_left + RAIL_WIDTH
	_rail.offset_top = 0.0
	_rail.offset_bottom = 0.0
