extends Control

## The floor directory (docs/ux/level_map.md): the rail with the SELECTED FLOOR card on the
## left and a scrolling building board of all the floors in the office, floor 30 at the top
## and floor 1 at the bottom. It reads each floor's state from LevelProgress and enters a
## floor only through it (FloorEntry), so a locked floor is refused in logic, not only by its
## look. It never decides whether a floor is open.

const MAIN_MENU_SCENE := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const MainMenuScript := preload("res://features/ui/scripts/ui/main_menu.gd")
const RAIL_WIDTH := 380.0
const BACKDROP_SIZE := Vector2(920.0, 720.0)
const BOARD_WIDTH := 600.0
const BOARD_MARGIN_Y := 24.0
const BOARD_PADDING := 16
const BOARD_BORDER := 3
const BOARD_RADIUS := 10
const BOARD_SHADOW_SIZE := 8
const BOARD_SHADOW_OFFSET := Vector2(0, 5)
## Keeps every focus ring and hover shadow inside the board's clip (level_map.md, Layout).
const RING_MARGIN := 6
## The 2 px between the ring room and the scrollbar. ScrollContainer ignores
## scrollbar_v_separation in SCROLL_MODE_RESERVE, so the ring room carries the gap itself.
const SCROLLBAR_GAP := 2
const SCROLLBAR_WIDTH := 10.0
const FLOOR_GAP := 8.0
## Room kept above and below a focused tile, and above a chapter band after a jump.
const SCROLL_CLEARANCE := 16.0
const SUBTITLE_GAP := 20.0
const LARGE_TEXT_SUBTITLE_GAP := 16.0
const HEADING_RULE_GAP := 6.0
const RULE_HEIGHT := 2.0
const CARD_GAP := 12.0
const PROGRESS_GAP := 12.0
const LARGE_TEXT_PROGRESS_GAP := 8.0
const HINTS_GAP := 16.0
const LARGE_TEXT_HINTS_GAP := 12.0
const SECTION_TEXT_SIZE := 14
const PROGRESS_TEXT_SIZE := 14
const BACK_ICON_BOX := 24.0
const BACK_EDGE_PADDING := 20.0

const HEADING_TEXT := "FLOOR DIRECTORY"
const SUBTITLE_TEXT := "Each approved floor opens the next."
const SECTION_TEXT := "SELECTED FLOOR"
const BACK_TEXT := "BACK"
const NOBODY_TEXT := "Nobody is clocked in."
const LOAD_ERROR_TEXT := "That floor's files are missing. Try another floor."

## The floor number of each tile, and each floor's state, from LevelProgress.
var _tiles: Dictionary[int, OfficeFloorTile] = {}
var _states: Dictionary[int, OfficeFloorTile.Progress] = {}
var _bands: Dictionary[int, OfficeDirectoryBand] = {}
var _profile: PlayerProfile
var _settings: Node
var _large_text := false
## The tile that last had focus: Right and Tab from BACK return to it.
var _last_tile: OfficeFloorTile
## The tile under the pointer, only tracked while the pointer is the most recent input.
var _hovered_tile: OfficeFloorTile
## Where the pointer was when the card last followed it or a navigation input arrived.
var _hover_rest := Vector2.ZERO
## True from an accepted floor entry until the scene changes: input is ignored.
var _loading := false

@onready var _office_dressing: TextureRect = $OfficeDressing
@onready var _rail: Panel = $Rail
@onready var _branding: OfficeMenuBranding = %Branding
@onready var _subtitle_gap: Control = %SubtitleGap
@onready var _section_label: Label = %SectionHeading
@onready var _card: OfficeFloorCard = %FloorCard
@onready var _progress_gap: Control = %ProgressGap
@onready var _progress_label: Label = %ProgressLine
@onready var _back_button: OfficePaperButton = %BackButton
@onready var _hints_gap: Control = %HintsGap
@onready var _hints: OfficeControlHints = %ControlHints
@onready var _board: PanelContainer = $Board
@onready var _scroll: ScrollContainer = %Scroll
@onready var _floors: VBoxContainer = %Floors
@onready var _status_note: OfficeStatusNote = $StatusNote


func _ready() -> void:
	resized.connect(_layout)
	_style_rail()
	_style_board()
	_build_floors()
	_hints.set_rows(control_rows())
	_back_button.pressed.connect(_on_back_pressed)
	_follow_user_settings()
	_refresh_floors()
	_layout()
	_link_focus()
	var first := _tiles[first_focus_floor(_profile, FloorEntry.last_entered_floor)]
	FloorEntry.last_entered_floor = 0
	first.grab_focus()
	_show_card_for(first)
	_centre_on_first.call_deferred(first)


func _input(event: InputEvent) -> void:
	if _loading:
		if not (event is InputEventMouseMotion):
			get_viewport().set_input_as_handled()
		return
	var was_pointer := OfficeUiStyle.pointer_mode()
	OfficeUiStyle.track_focus_ring(event, get_tree())
	var device := MainMenuScript.input_device_of(event)
	if device != OfficeControlHints.InputDevice.NONE:
		_hints.set_input_device(device)
	if event is InputEventMouseMotion:
		_follow_pointer((event as InputEventMouseMotion).position)
	elif was_pointer and not OfficeUiStyle.pointer_mode():
		# A navigation input: the card goes back to the focused tile.
		_hover_rest = get_viewport().get_mouse_position()
		_hovered_tile = null
		_refresh_card()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		_return_to_menu()
	elif event.is_action_pressed(&"ui_page_up", true, true):
		get_viewport().set_input_as_handled()
		_jump_chapter(1)
	elif event.is_action_pressed(&"ui_page_down", true, true):
		get_viewport().set_input_as_handled()
		_jump_chapter(-1)


## The hint rows (level_map.md, Copy). Chapter has no controller buttons, so it hides there.
static func control_rows() -> Array[Dictionary]:
	return [
		{
			"keys": [OfficeIcons.ARROW_UP, OfficeIcons.ARROW_DOWN],
			"joypad_keys": [OfficeIcons.DPAD],
			"label": "Floors",
		},
		{"keys": ["ENTER"], "joypad_keys": ["(A)"], "label": "Go to floor"},
		{"keys": ["ESC"], "joypad_keys": ["(B)"], "label": "Back"},
		{"keys": ["PG UP", "PG DN"], "joypad_keys": [], "label": "Chapter"},
	]


## The state each floor shows, as LevelProgress reports it. The lowest unlocked, unapproved
## floor is next up; any other unlocked, unapproved floor (old saves) is open.
static func floor_state(profile: PlayerProfile, floor_number: int) -> OfficeFloorTile.Progress:
	return OfficeFloorTile.progress_for(
		LevelProgress.is_unlocked(profile, floor_number),
		LevelProgress.is_approved(profile, floor_number),
		LevelProgress.next_floor(profile) == floor_number
	)


## The floor that takes focus when the map opens. Never a locked floor: the floor just left,
## then the next-up floor, then the highest approved floor, then floor 1.
static func first_focus_floor(profile: PlayerProfile, returning_from: int) -> int:
	if (
		FloorDirectory.is_valid(returning_from)
		and LevelProgress.is_unlocked(profile, returning_from)
	):
		return returning_from
	var next_up := LevelProgress.next_floor(profile)
	if FloorDirectory.is_valid(next_up):
		return next_up
	for floor_number: int in range(FloorDirectory.count(), 0, -1):
		if LevelProgress.is_approved(profile, floor_number):
			return floor_number
	return 1


## Where Page Up (direction 1) or Page Down (-1) lands from floor_number: the highest floor
## of the chapter above or below. Past the top it is the top floor; past chapter 1, floor 1.
static func chapter_jump_target(floor_number: int, direction: int) -> int:
	var target_chapter := FloorDirectory.chapter_for(floor_number) + direction
	if target_chapter > FloorDirectory.chapter_count():
		return FloorDirectory.count()
	if target_chapter < 1:
		return 1
	return FloorDirectory.chapter_last_floor(target_chapter)


## "2 of 30 floors approved", "All 30 floors approved" or "Nobody is clocked in."
static func progress_text(profile: PlayerProfile) -> String:
	if profile == null:
		return NOBODY_TEXT
	var total := FloorDirectory.count()
	var approved := LevelProgress.approved_count(profile)
	if approved >= total:
		return "All %d floors approved" % total
	return "%d of %d floors approved" % [approved, total]


## "Floor 4 is locked. Get Floor 3 approved first."
static func locked_text(floor_number: int, blocking: int) -> String:
	return "Floor %d is locked. Get Floor %d approved first." % [floor_number, blocking]


## Up and Down run through the floors without wrapping; Left, Tab and Shift+Tab reach BACK.
## The board is one stop in the Tab order. Floor 30 is the top tile, floor 1 the bottom.
func _link_focus() -> void:
	var back_path := _back_button.get_path()
	for floor_number: int in _tiles:
		var tile := _tiles[floor_number]
		var above := _tiles.get(floor_number + 1, tile) as OfficeFloorTile
		var below := _tiles.get(floor_number - 1, tile) as OfficeFloorTile
		tile.focus_neighbor_top = above.get_path()
		tile.focus_neighbor_bottom = below.get_path()
		tile.focus_neighbor_left = back_path
		tile.focus_neighbor_right = tile.get_path()
		tile.focus_next = back_path
		tile.focus_previous = back_path
	_back_button.focus_neighbor_top = back_path
	_back_button.focus_neighbor_bottom = back_path
	_back_button.focus_neighbor_left = back_path
	_link_back_to(_last_tile if _last_tile != null else _tiles[1])


func _link_back_to(tile: OfficeFloorTile) -> void:
	var tile_path := tile.get_path()
	_back_button.focus_neighbor_right = tile_path
	_back_button.focus_next = tile_path
	_back_button.focus_previous = tile_path


func _build_floors() -> void:
	var roof := OfficeDirectoryBand.create(OfficeDirectoryBand.Kind.ROOF)
	_floors.add_child(roof)
	_floors.add_child(_gap(FLOOR_GAP))
	for chapter: int in range(FloorDirectory.chapter_count(), 0, -1):
		var band := OfficeDirectoryBand.create(OfficeDirectoryBand.Kind.CHAPTER, chapter)
		_bands[chapter] = band
		_floors.add_child(band)
		var first := FloorDirectory.chapter_first_floor(chapter)
		for floor_number: int in range(FloorDirectory.chapter_last_floor(chapter), first - 1, -1):
			var tile := OfficeFloorTile.new()
			tile.name = "Floor%02d" % floor_number
			tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tile.configure(
				floor_number,
				FloorDirectory.title_for(floor_number),
				OfficeFloorTile.Progress.LOCKED
			)
			tile.pressed.connect(_on_tile_pressed.bind(tile))
			tile.focus_entered.connect(_on_tile_focused.bind(tile))
			_tiles[floor_number] = tile
			_floors.add_child(tile)
			_floors.add_child(_gap(FLOOR_GAP))
	_floors.add_child(OfficeDirectoryBand.create(OfficeDirectoryBand.Kind.GROUND))
	_scroll.accessibility_name = "Floor directory, %d floors" % FloorDirectory.count()


## Reads every floor's state from LevelProgress and the progress line from the profile.
func _refresh_floors() -> void:
	_profile = _active_profile()
	for floor_number: int in _tiles:
		_set_state(floor_number, floor_state(_profile, floor_number))
	_progress_label.text = progress_text(_profile)


func _set_state(floor_number: int, state: OfficeFloorTile.Progress) -> void:
	_states[floor_number] = state
	var tile := _tiles[floor_number]
	tile.set_progress(state)
	tile.accessibility_name = OfficeFloorTile.accessible_name(
		floor_number, FloorDirectory.title_for(floor_number), state
	)
	tile.accessibility_description = OfficeFloorTile.accessible_description(
		state, FloorDirectory.chapter_for(floor_number), _blocking(floor_number)
	)


func _blocking(floor_number: int) -> int:
	return LevelProgress.blocking_floor(_profile, floor_number)


func _active_profile() -> PlayerProfile:
	# ProfileSession is an autoload without a class_name, so call it by name and type the
	# result; previews and tests may run without it.
	var session := get_node_or_null(^"/root/ProfileSession")
	if session == null or not session.has_method(&"active_profile"):
		return null
	return session.call(&"active_profile") as PlayerProfile


func _on_tile_focused(tile: OfficeFloorTile) -> void:
	_last_tile = tile
	_link_back_to(tile)
	_scroll_into_view(tile)
	if not OfficeUiStyle.pointer_mode() or _hovered_tile == null or _hovered_tile == tile:
		_show_card_for(tile)


## Every floor goes through FloorEntry.enter (LevelProgress.try_enter), locked ones too, so a
## stale look can never let the player in. Locked: the note sits just above the tile. Missing
## files: the load-error note.
func _on_tile_pressed(tile: OfficeFloorTile) -> void:
	if _loading:
		return
	_play_click()
	activate_floor(tile.floor_number)


## Tries to enter floor_number and shows the answer; returns FloorEntry.enter's result.
func activate_floor(floor_number: int) -> Error:
	var tile: OfficeFloorTile = _tiles[floor_number]
	var result := FloorEntry.enter(get_tree(), _profile, floor_number)
	match result:
		OK:
			_loading = true
			_status_note.hide_note()
			_card.show_floor(
				floor_number,
				_states[floor_number],
				_blocking(floor_number),
				OfficeFloorCard.loading_note(floor_number)
			)
		ERR_UNAUTHORIZED:
			if _states[floor_number] != OfficeFloorTile.Progress.LOCKED:
				_set_state(floor_number, OfficeFloorTile.Progress.LOCKED)
			_show_card_for(tile)
			_status_note.set_status_under(
				locked_text(floor_number, _blocking(floor_number)), tile, _scroll, _make_room_above
			)
		_:
			_status_note.set_status_under(LOAD_ERROR_TEXT, tile, _scroll, _make_room_above)
	return result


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


func _jump_chapter(direction: int) -> void:
	var from := _last_tile if _last_tile != null else _tiles[1]
	var target := _tiles[chapter_jump_target(from.floor_number, direction)]
	if target != from or not target.has_focus():
		target.grab_focus()
	_scroll_for_chapter(target)


## The card shows the hovered tile only after real pointer movement over the board; with the
## pointer off the board, or after any navigation input, it shows the focused tile.
func _follow_pointer(pointer: Vector2) -> void:
	if not OfficeUiStyle.pointer_mode():
		return
	if pointer.distance_to(_hover_rest) < OfficeUiStyle.POINTER_JITTER:
		return
	_hover_rest = pointer
	var hovered: OfficeFloorTile = null
	if _scroll.get_global_rect().has_point(pointer):
		for tile: OfficeFloorTile in _tiles.values():
			if tile.get_global_rect().has_point(pointer):
				hovered = tile
				break
	if hovered != _hovered_tile:
		_hovered_tile = hovered
		_refresh_card()


func _refresh_card() -> void:
	var shown := _hovered_tile if OfficeUiStyle.pointer_mode() else null
	if shown == null:
		shown = _focused_tile()
	if shown != null:
		_show_card_for(shown)


func _focused_tile() -> OfficeFloorTile:
	var owner_control := get_viewport().gui_get_focus_owner()
	if owner_control is OfficeFloorTile:
		return owner_control as OfficeFloorTile
	return _last_tile


func _show_card_for(tile: OfficeFloorTile) -> void:
	var floor_number := tile.floor_number
	_card.show_floor(floor_number, _states[floor_number], _blocking(floor_number))


## All focus scrolling lives here (follow_focus is off, so nothing undoes a chapter jump):
## the tile comes fully into view with SCROLL_CLEARANCE above and below. Floor 30 scrolls to
## the top so the roof cap shows whole; floor 1 to the bottom so the ground strip shows.
func _scroll_into_view(tile: OfficeFloorTile) -> void:
	if _scroll_to_end(tile):
		return
	var top := _content_top(tile) - SCROLL_CLEARANCE
	var bottom := _content_top(tile) + tile.size.y + SCROLL_CLEARANCE
	var view := _scroll.size.y
	var current := float(_scroll.scroll_vertical)
	if top < current:
		_set_scroll(top)
	elif bottom > current + view:
		_set_scroll(bottom - view)


## After a chapter jump the chapter's band sits SCROLL_CLEARANCE below the board's top, with
## the tile under it. Chapter 7 (floor 30) goes to the very top, floor 1 to the very bottom.
func _scroll_for_chapter(tile: OfficeFloorTile) -> void:
	if _scroll_to_end(tile):
		return
	var band := _bands[FloorDirectory.chapter_for(tile.floor_number)]
	_set_scroll(_content_top(band) - SCROLL_CLEARANCE)


## On open the first tile sits in the middle of the board, or as close as the ends allow;
## floor 30 and floor 1 follow the same end rule as every other scroll.
func _centre_on_first(tile: OfficeFloorTile) -> void:
	# The board's content settles over a frame after it is built.
	await get_tree().process_frame
	if not is_instance_valid(tile):
		return
	if _scroll_to_end(tile):
		return
	_set_scroll(_content_top(tile) + tile.size.y * 0.5 - _scroll.size.y * 0.5)


## The end rule: the top floor (its chapter band is the highest) scrolls to 0 so the roof cap
## is never cut off; floor 1 scrolls to the end so the ground strip shows. True if it applied.
func _scroll_to_end(tile: OfficeFloorTile) -> bool:
	if tile.floor_number == FloorDirectory.count():
		_set_scroll(0.0)
		return true
	if tile.floor_number == 1:
		_set_scroll(_floors.get_parent_control().get_combined_minimum_size().y)
		return true
	return false


## The status note's make-room request: scroll the board up by amount px, instantly.
func _make_room_above(amount: float) -> void:
	_set_scroll(float(_scroll.scroll_vertical) - amount)


func _set_scroll(value: float) -> void:
	_scroll.scroll_vertical = roundi(maxf(value, 0.0))


## A board child's top in the scrolled content's coordinates.
func _content_top(control: Control) -> float:
	return control.global_position.y - _floors.get_parent_control().global_position.y


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


func _style_rail() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.KRAFT_DARK
	style.border_width_right = OfficeMenuRail.EDGE_WIDTH
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = OfficeMenuRail.SHADOW_SIZE
	style.shadow_offset = OfficeMenuRail.SHADOW_OFFSET
	_rail.add_theme_stylebox_override(&"panel", style)
	_branding.configure(_branding.brand_text, HEADING_TEXT, SUBTITLE_TEXT)
	_section_label.add_theme_stylebox_override(&"normal", OfficeUiStyle.zero_margin())
	_section_label.add_theme_color_override(&"font_color", OfficeUiStyle.TAPE)
	OfficeUiStyle.style_text(_section_label, OfficeUiStyle.DISPLAY_FONT, SECTION_TEXT_SIZE, true)
	_section_label.text = SECTION_TEXT
	_progress_label.add_theme_stylebox_override(&"normal", OfficeUiStyle.zero_margin())
	_progress_label.add_theme_color_override(&"font_color", OfficeUiStyle.KRAFT_LIGHT)
	OfficeUiStyle.style_text(_progress_label, OfficeUiStyle.BODY_FONT, PROGRESS_TEXT_SIZE)
	_back_button.text = BACK_TEXT
	_back_button.icon_id = OfficeIcons.BACK
	_back_button.icon_box = BACK_ICON_BOX
	_back_button.edge_padding = BACK_EDGE_PADDING


## The board is the rail's material: sidebar fill, a kraft_dark border and a soft shadow. Its
## scrollbar is 10 px: a kraft_dark grabber on a sidebar_edge track.
func _style_board() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.KRAFT_DARK
	style.set_border_width_all(BOARD_BORDER)
	style.set_corner_radius_all(BOARD_RADIUS)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = BOARD_SHADOW_SIZE
	style.shadow_offset = BOARD_SHADOW_OFFSET
	style.set_content_margin_all(BOARD_PADDING)
	_board.add_theme_stylebox_override(&"panel", style)
	_scroll.add_theme_stylebox_override(&"panel", StyleBoxEmpty.new())
	_scroll.add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	var bar := _scroll.get_v_scroll_bar()
	bar.add_theme_stylebox_override(&"scroll", _bar_style(OfficeUiStyle.SIDEBAR_EDGE))
	bar.add_theme_stylebox_override(&"scroll_focus", _bar_style(OfficeUiStyle.SIDEBAR_EDGE))
	for state: StringName in [&"grabber", &"grabber_highlight", &"grabber_pressed"]:
		bar.add_theme_stylebox_override(state, _bar_style(OfficeUiStyle.KRAFT_DARK))
	var ring_room := _floors.get_parent() as MarginContainer
	for side: StringName in [&"margin_left", &"margin_top", &"margin_right", &"margin_bottom"]:
		ring_room.add_theme_constant_override(side, RING_MARGIN)
	ring_room.add_theme_constant_override(&"margin_right", RING_MARGIN + SCROLLBAR_GAP)


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(roundi(SCROLLBAR_WIDTH * 0.5))
	style.content_margin_left = SCROLLBAR_WIDTH * 0.5
	style.content_margin_right = SCROLLBAR_WIDTH * 0.5
	return style


## The office art covers the area right of the rail, as on the main menu, and the board
## stands centred in it, 24 px from the top and bottom.
func _layout() -> void:
	var stage_width := maxf(size.x - RAIL_WIDTH, 1.0)
	var art_scale := maxf(stage_width / BACKDROP_SIZE.x, size.y / BACKDROP_SIZE.y)
	var art_size := BACKDROP_SIZE * art_scale
	_office_dressing.position = Vector2(
		RAIL_WIDTH + (stage_width - art_size.x) * 0.5, size.y - art_size.y
	)
	_office_dressing.size = art_size
	var board_left := RAIL_WIDTH + maxf(0.0, (stage_width - BOARD_WIDTH) * 0.5)
	_board.position = Vector2(board_left, BOARD_MARGIN_Y)
	_board.size = Vector2(BOARD_WIDTH, maxf(size.y - BOARD_MARGIN_Y * 2.0, 1.0))


func _follow_user_settings() -> void:
	# Previews and tests may run without the autoload; the screen then uses its defaults.
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings == null:
		return
	_settings.connect(&"setting_changed", _on_setting_changed)
	_status_note.set_reduced_motion(_settings.get(&"reduce_motion"))
	_apply_large_text(_settings.get(&"large_text"))


func _on_setting_changed(key: StringName) -> void:
	match key:
		&"reduce_motion":
			_status_note.set_reduced_motion(_settings.get(&"reduce_motion"))
		&"large_text":
			_apply_large_text(_settings.get(&"large_text"))


func _apply_large_text(enabled: bool) -> void:
	_large_text = enabled
	_branding.set_large_text(enabled)
	OfficeUiStyle.apply_large_text(_section_label, enabled)
	OfficeUiStyle.apply_large_text(_progress_label, enabled)
	OfficeUiStyle.apply_large_text(_back_button, enabled)
	_card.set_large_text(enabled)
	_hints.set_large_text(enabled)
	_status_note.set_large_text(enabled)
	_subtitle_gap.custom_minimum_size.y = LARGE_TEXT_SUBTITLE_GAP if enabled else SUBTITLE_GAP
	_progress_gap.custom_minimum_size.y = LARGE_TEXT_PROGRESS_GAP if enabled else PROGRESS_GAP
	_hints_gap.custom_minimum_size.y = LARGE_TEXT_HINTS_GAP if enabled else HINTS_GAP
	OfficeUiStyle.apply_large_text(_floors, enabled)
	for band: Node in _floors.get_children():
		if band is OfficeDirectoryBand:
			(band as OfficeDirectoryBand).set_large_text(enabled)


func _play_click() -> void:
	$ButtonClickSfx.stop()
	$ButtonClickSfx.play()
