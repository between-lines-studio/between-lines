class_name LevelMap
extends Control

## The floor directory (docs/ux/level_map.md): the rail with the SELECTED FLOOR card on the
## left and the branching board on the right, laid out in level_map.tscn and styled by
## level_map_theme.tres. It reads each floor's state from LevelProgress and only asks to enter:
## LevelProgress.check_entry decides first, the lift ride plays on OK, and FloorEntry.enter
## changes scene at the hand-off, so a locked or not-ready floor is refused in logic, not only
## by its look.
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
const BASE_THEME := preload("res://features/ui/resources/themes/level_map_theme.tres")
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
## The last floor of each chapter off the trunk; once approved, its card points back to it.
const BRANCH_TIPS: Array[int] = [13, 17, 24, 27]
const REQUESTS_IN_ORDER_TEXT := "Requests run in order. Go to floor starts at C1."

const NOBODY_TEXT := "Nobody is clocked in."
const EVERY_FLOOR_TEXT := "Every floor is approved."
const REST_NOT_READY_TEXT := "Floors 1-%d approved. The rest are not ready yet."
const LOAD_ERROR_TEXT := "That floor's files are missing. Try another floor."
const NOT_READY_TEXT := OfficeFloorCard.NOT_READY_NOTE
const CANCELLED_TEXT := "Lift cancelled."
const OVERVIEW_ON_TEXT := "Overview on."
const OVERVIEW_OFF_TEXT := "Overview off."

## Set by main_menu.gd before it opens the map, and by FloorEntry when a floor returns here.
static var open_reason := OpenReason.MAIN_MENU
## The full intro has started (or been skipped) this session.
static var intro_played := false

var _profile: PlayerProfile
var _settings: Node
var _states: Dictionary[int, OfficeFloorNode.Progress] = {}
var _large_text := false
var _reduce_motion := false
var _joypad := false
var _loading := false
## The target the card shows: START, a floor (n, 0) or a request (n, 1-4).
var _selected := OfficeFloorMap.START
## The parked lift behind the UI, or null when lift_ride.tscn failed (OfficeDressing shows).
var _backdrop: OfficeLiftBackdrop
## How far the UI has arrived over the lift: 0 away (rail out, board clear, no dim), 1 in.
var _arrival := 1.0
var _arrival_tween: Tween
var _intro_running := false
## The target focused once the intro is over.
var _first_target := OfficeFloorMap.START

@onready var _board: Panel = %Board
@onready var _view: Control = %Viewport
@onready var _map: OfficeFloorMap = %FloorMap
@onready var _toolbar: HBoxContainer = %Toolbar
@onready var _prev_button: OfficePaperButton = %PrevChapterButton
@onready var _hub_button: OfficePaperButton = %HubButton
@onready var _next_button: OfficePaperButton = %NextChapterButton
@onready var _overview_button: OfficePaperButton = %OverviewButton
@onready var _key: Control = %Key
@onready var _hints: OfficeControlHints = %ControlHints
@onready var _rail: PanelContainer = %Rail
@onready var _branding: OfficeMenuBranding = %Branding
@onready var _count_label: Label = %ApprovedCount
@onready var _card: OfficeFloorCard = %FloorCard
@onready var _go_button: OfficePaperButton = %GoButton
@onready var _back_button: OfficePaperButton = %BackButton
@onready var _click: AudioStreamPlayer = %ButtonClickSfx
@onready var _status_note: OfficeStatusNote = %StatusNote
@onready var _ride_host: OfficeLiftRideHost = %LiftRideHost
@onready var _overview_announcer: Label = %OverviewAnnouncer


func _ready() -> void:
	_profile = _active_profile()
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
	_status_note.visibility_changed.connect(_reserve_map_corner)
	_view.resized.connect(_reserve_map_corner)
	_refresh_states()
	_joypad = OfficeControlHints.last_device == OfficeControlHints.InputDevice.JOYPAD
	_hints.set_input_device(OfficeControlHints.last_device)
	_follow_user_settings()
	_link_focus()
	_setup_backdrop()
	var first := Vector2i(first_focus_floor(_profile, FloorEntry.last_entered_floor), 0)
	if first.x == 0:
		first = OfficeFloorMap.START
	_first_target = first
	var arrival_kind := arrival_for(open_reason, intro_played, _reduce_motion, _backdrop != null)
	# The intro focuses only once the UI is in (or on skip), so it doesn't talk over the ride.
	_map.centre_on(first, false, arrival_kind != Arrival.INTRO)
	_show_card(first)
	_arrive(arrival_kind, first.x)
	_reserve_map_corner.call_deferred()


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
	if _loading or _ride_host.is_active() or event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if _map.is_overview():
			_map.set_overview(false)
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
		_map.centre_on(OfficeFloorMap.START, true)
	elif _is_action(event, [&"map_overview"]):
		get_viewport().set_input_as_handled()
		_map.set_overview(not _map.is_overview())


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
static func floor_state(profile: PlayerProfile, floor_number: int) -> OfficeFloorNode.Progress:
	return _state_with_next(profile, floor_number, LevelProgress.next_floor(profile))


static func _state_with_next(
	profile: PlayerProfile, floor_number: int, next_up: int
) -> OfficeFloorNode.Progress:
	if FloorDirectory.needs_interpreter(floor_number):
		return OfficeFloorNode.Progress.NOT_READY
	if LevelProgress.is_approved(profile, floor_number):
		return OfficeFloorNode.Progress.APPROVED
	if not LevelProgress.is_unlocked(profile, floor_number):
		return OfficeFloorNode.Progress.LOCKED
	if next_up != 0 and next_up == floor_number:
		return OfficeFloorNode.Progress.NEXT_UP
	return OfficeFloorNode.Progress.OPEN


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


## The chapter's last floor: 8, 13, 17, 24, 25, 27 and 30.
static func is_chapter_end(floor_number: int) -> bool:
	if not FloorDirectory.is_valid(floor_number):
		return false
	var chapter := FloorDirectory.chapter_for(floor_number)
	return floor_number == FloorDirectory.chapter_last_floor(chapter)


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
	return OfficeFloorCard.note_for(OfficeFloorNode.Progress.LOCKED, blocking)


## The refusal line for a check_entry result other than OK.
static func refusal_text(result: Error, _floor_number: int, blocking: int) -> String:
	match result:
		ERR_UNAVAILABLE:
			return NOT_READY_TEXT
		ERR_UNAUTHORIZED:
			return locked_text(blocking)
	return LOAD_ERROR_TEXT


## A floor's accessible description (level_map.md, Accessibility). A chapter end adds
## "Last floor of Chapter {c}."; an approved branch tip adds the way back to the trunk
## (chapter_end_note), naming RB when joypad.
static func floor_description(
	floor_number: int, state: OfficeFloorNode.Progress, blocking: int, joypad: bool = false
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
	if state == OfficeFloorNode.Progress.LOCKED and blocking > 0:
		text += " " + OfficeFloorCard.note_for(state, blocking)
	elif state == OfficeFloorNode.Progress.NOT_READY:
		text += " " + NOT_READY_TEXT
	if is_chapter_end(floor_number):
		text += " Last floor of Chapter %d." % chapter
	var trunk_line := chapter_end_note(floor_number, state, joypad)
	if not trunk_line.is_empty():
		text += " " + trunk_line
	return text


## "Next up: Floor 14, back on the trunk. PG DN or CH → goes there." for an approved branch tip
## (13, 17, 24, 27); joypad names the RB button. "" otherwise.
static func chapter_end_note(
	floor_number: int, state: OfficeFloorNode.Progress, joypad: bool
) -> String:
	if state != OfficeFloorNode.Progress.APPROVED or floor_number not in BRANCH_TIPS:
		return ""
	var next := FloorDirectory.chapter_first_floor(FloorDirectory.chapter_for(floor_number) + 1)
	var how := "RB goes there." if joypad else "PG DN or CH → goes there."
	return "Next up: Floor %d, back on the trunk. %s" % [next, how]


## How the UI comes in (level_map.md, When the intro plays): never an intro with reduce_motion
## (the UI is in at once) or without the backdrop; the full intro on the session's first
## main-menu open; otherwise the UI slides in over the parked car.
static func arrival_for(
	reason: OpenReason, played: bool, reduce_motion: bool, backdrop_ok: bool
) -> Arrival:
	if reduce_motion or not backdrop_ok:
		return Arrival.INSTANT
	if reason == OpenReason.MAIN_MENU and not played:
		return Arrival.INTRO
	return Arrival.UI_ONLY


## level_map_theme.tres with every text size up to 24 px scaled for large_text.
static func large_text_theme() -> Theme:
	var large := BASE_THEME.duplicate() as Theme
	for type: StringName in large.get_font_size_type_list():
		for item: StringName in large.get_font_size_list(type):
			var base_size := large.get_font_size(item, type)
			large.set_font_size(item, type, OfficeUiStyle.text_size(base_size, true))
	return large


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
			if _states.get(floor_number) != OfficeFloorNode.Progress.LOCKED:
				_states[floor_number] = OfficeFloorNode.Progress.LOCKED
				_map.set_states(_states, LevelProgress.approved_count(_profile))
			_show_card(Vector2i(floor_number, 0))
			_status_note.set_status_strip(locked_text(_blocking(floor_number)), node, _view)
		_:
			_status_note.set_status_strip(LOAD_ERROR_TEXT, node, _view)
	return result


func _start_ride(floor_number: int) -> void:
	_status_note.hide_note()
	_card.show_floor(
		floor_number,
		_states.get(floor_number, OfficeFloorNode.Progress.OPEN),
		_blocking(floor_number),
		OfficeFloorCard.loading_note(floor_number)
	)
	_map.set_input_locked(true)
	if _backdrop == null:
		_rail.visible = false
	else:
		# The UI leaves over DEPART_TIME while the same car sets off (no ink, no cut).
		_tween_arrival(0.0, DEPART_TIME, Tween.EASE_IN)
	_ride_host.start(floor_number, _reduce_motion, _joypad)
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
	_map.focus_target(Vector2i(floor_number, 0), false)
	_status_note.set_status_strip(
		refusal_text(result, floor_number, _blocking(floor_number)),
		_map.floor_node(floor_number),
		_view
	)


func _on_ride_cancelled(floor_number: int) -> void:
	_end_ride()
	if _backdrop != null:
		# The host parked the car; it turns back to the backdrop framing as the UI returns.
		_backdrop.park(_backdrop.ride().parked_floor, DEPART_TIME)
	var target := _selected if _selected.x == floor_number else Vector2i(floor_number, 0)
	_map.focus_target(target, false)
	_show_card(_selected)
	_status_note.set_status_strip(CANCELLED_TEXT, _map.control_for(_selected), _view)


func _end_ride() -> void:
	_ride_host.close()
	_rail.visible = true
	_tween_arrival(1.0, DEPART_TIME, Tween.EASE_OUT)
	_map.set_input_locked(false)


func _on_enter_requested(floor_number: int) -> void:
	_play_click()
	activate_floor(floor_number)


func _on_go_pressed() -> void:
	_play_click()
	var floor_number := _selected.x
	if _selected == OfficeFloorMap.START:
		floor_number = LevelProgress.next_floor(_profile) if _profile != null else 0
		if floor_number == 0:
			# Every floor approved, the rest not ready, or nobody clocked in.
			_status_note.set_status_strip(hub_note(_profile), _go_button, _view)
			return
	activate_floor(floor_number)


func _on_back_pressed() -> void:
	_play_click()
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
	_map.centre_on(OfficeFloorMap.START, true)


func _on_overview_button_toggled(on: bool) -> void:
	_play_click()
	_map.set_overview(on)


func _on_overview_toggled(on: bool) -> void:
	if _overview_button.button_pressed != on:
		_overview_button.set_pressed_no_signal(on)
	_overview_button.icon_id = OfficeIcons.BOX_CHECKED if on else OfficeIcons.BOX_EMPTY
	_announce(OVERVIEW_ON_TEXT if on else OVERVIEW_OFF_TEXT)
	overview_toggled.emit(on)


func _jump_chapter(direction: int) -> void:
	var chapter := 0
	if _selected != OfficeFloorMap.START:
		chapter = FloorDirectory.chapter_for(_selected.x)
	_map.focus_target(Vector2i(chapter_jump_target(chapter, direction), 0))


func _on_floor_selected(floor_number: int) -> void:
	_show_card(Vector2i(floor_number, 0))
	if floor_number > 0:
		floor_selected.emit(floor_number)


func _on_challenge_selected(floor_number: int, index: int) -> void:
	_show_card(Vector2i(floor_number, index))
	challenge_selected.emit(floor_number, index)


func _show_card(target: Vector2i) -> void:
	_selected = target
	if target == OfficeFloorMap.START or not FloorDirectory.is_valid(target.x):
		_selected = OfficeFloorMap.START
		_card.show_hub(hub_note(_profile))
		return
	var state: OfficeFloorNode.Progress = _states.get(target.x, OfficeFloorNode.Progress.LOCKED)
	var extra := _card_extra(target.x, state)
	_card.show_floor(target.x, state, _blocking(target.x), "", target.y, extra)


## The lines a chapter end adds under its card note: "End of Chapter {c}" and, on an approved
## branch tip, the way back to the trunk.
func _card_extra(floor_number: int, state: OfficeFloorNode.Progress) -> String:
	if not is_chapter_end(floor_number):
		return ""
	var chapter := FloorDirectory.chapter_for(floor_number)
	var lines := PackedStringArray(["End of Chapter %d" % chapter])
	var trunk_line := chapter_end_note(floor_number, state, _joypad)
	if not trunk_line.is_empty():
		lines.append(trunk_line)
	return "\n".join(lines)


## Reads every floor's state from LevelProgress and the count from the profile. next_floor is
## read once here rather than once per floor.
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
		var state: OfficeFloorNode.Progress = _states[floor_number]
		var blocking := _blocking(floor_number)
		_map.set_description(
			Vector2i(floor_number, 0), floor_description(floor_number, state, blocking, _joypad)
		)
		var kinds := FloorDirectory.challenge_kinds_for(floor_number)
		for index: int in range(1, kinds.size() + 1):
			var kind_text := OfficeFloorCard.request_description(kinds[index - 1])
			_map.set_description(
				Vector2i(floor_number, index), "%s %s" % [kind_text, REQUESTS_IN_ORDER_TEXT]
			)


func _blocking(floor_number: int) -> int:
	if _profile == null:
		return maxi(1, floor_number - 1)
	return LevelProgress.blocking_floor(_profile, floor_number)


func _active_profile() -> PlayerProfile:
	var session := get_node_or_null(^"/root/ProfileSession")
	if session == null or not session.has_method(&"active_profile"):
		return null
	return session.call(&"active_profile") as PlayerProfile


## Tab and Shift+Tab run START -> floors 1-30 -> toolbar -> GO TO FLOOR -> BACK and wrap; a
## request tabs on as its floor does. Arrows on the map follow office_floor_map.tscn's focus
## neighbours; the buttons' arrows stay inside their own group.
func _link_focus() -> void:
	var order: Array[Control] = _map.tab_stops()
	order.append_array([_prev_button, _hub_button, _next_button, _overview_button])
	order.append_array([_go_button, _back_button])
	for index: int in order.size():
		var control := order[index]
		control.focus_next = order[(index + 1) % order.size()].get_path()
		control.focus_previous = order[posmod(index - 1, order.size())].get_path()
	for floor_number: int in range(1, FloorDirectory.count() + 1):
		var floor_control := _map.floor_node(floor_number)
		for index: int in range(1, 5):
			var request := _map.request_node(floor_number, index)
			request.focus_next = floor_control.focus_next
			request.focus_previous = floor_control.get_path()
	for button: Control in [_prev_button, _hub_button, _next_button, _overview_button]:
		button.focus_neighbor_top = button.get_path()
		button.focus_neighbor_bottom = button.get_path()
	for button: Control in [_go_button, _back_button]:
		button.focus_neighbor_left = button.get_path()
		button.focus_neighbor_right = button.get_path()
	_go_button.focus_neighbor_top = _go_button.get_path()
	_go_button.focus_neighbor_bottom = _back_button.get_path()
	_back_button.focus_neighbor_top = _go_button.get_path()
	_back_button.focus_neighbor_bottom = _back_button.get_path()
	_prev_button.focus_neighbor_left = _prev_button.get_path()
	_overview_button.focus_neighbor_right = _overview_button.get_path()


func _play_click() -> void:
	if _click.stream != null:
		_click.play()


## Tells the map what the toolbar and KEY card cover, and the strip a status note covers.
func _reserve_map_corner() -> void:
	var origin := _view.global_position
	var reserved: Array[Rect2] = []
	for control: Control in [_toolbar, _key]:
		var rect := control.get_global_rect()
		rect.position -= origin
		reserved.append(rect)
	var strip := _status_note.strip_height() if _status_note.is_strip() else 0.0
	_map.set_reserved_rects(reserved, strip)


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


## large_text: the theme's text sizes grow (large_text_theme), the shared components rescale
## themselves, and the board takes the narrower side margins.
func _apply_large_text(enabled: bool) -> void:
	_large_text = enabled
	theme = large_text_theme() if enabled else BASE_THEME
	OfficeUiStyle.apply_large_text(self, enabled)
	_branding.set_large_text(enabled)
	_hints.set_large_text(enabled)
	_status_note.set_large_text(enabled)
	_place_arrival()
	_reserve_map_corner.call_deferred()


## A polite live line the screen reader hears but nobody sees. Cleared first so a repeat is
## announced again.
func _announce(text: String) -> void:
	_overview_announcer.text = ""
	_overview_announcer.set_deferred(&"text", text)


## Puts the lift behind the UI. Without lift_ride.tscn OfficeDressing shows instead, with no
## intro and no error.
func _setup_backdrop() -> void:
	var backdrop: OfficeLiftBackdrop = %LiftBackdrop
	if not backdrop.load_ride():
		backdrop.visible = false
		backdrop.dim.visible = false
		%OfficeDressing.visible = true
		return
	_backdrop = backdrop
	_ride_host.use_backdrop(_backdrop, _backdrop.ride())
	_backdrop.set_reduce_motion(_reduce_motion)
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
	_announce(INTRO_LIVE_TEXT)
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
	if _map.focused_target() == OfficeFloorMap.NONE:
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
## BOARD_RISE lower at 0. The board keeps the wider lift frame's margins (level_map.md).
func _place_arrival() -> void:
	var rise := BOARD_RISE * (1.0 - _arrival)
	var left := LARGE_TEXT_BOARD_MARGIN_LEFT if _large_text else BOARD_MARGIN_LEFT
	var right := LARGE_TEXT_BOARD_MARGIN_RIGHT if _large_text else BOARD_MARGIN_RIGHT
	_board.offset_left = RAIL_WIDTH + left
	_board.offset_right = -right
	_board.offset_top = BOARD_MARGIN_TOP + rise
	_board.offset_bottom = -BOARD_MARGIN_BOTTOM + rise
	_rail.offset_left = -RAIL_WIDTH * (1.0 - _arrival)
	_rail.offset_right = _rail.offset_left + RAIL_WIDTH
