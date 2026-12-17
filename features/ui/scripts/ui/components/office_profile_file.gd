class_name OfficeProfileFile
extends Control

## The personnel file: a taped memo over the menu with the clocked-in profile's record, the
## list of profiles to switch to, and the steps to make a new one. A 40% dim covers and
## blocks everything behind it, and focus stays inside. It shows what it is given and emits
## what the player asked for; the main menu does the switching and saving.
##
## Views: FILE (stats and floor record), SWITCH (profiles on this PC), CODE (participant
## code entry), CONFIRM_CODE (catches a typo before a new file is made) and LANGUAGE (chosen
## once per profile). Esc, B and a click on the dim go back one view, and close from the
## view the file opened on.

signal closed
## Any button-like answer, so the owner can play its click.
signal click_requested
signal switch_requested(profile_id: String)
## The player entered a valid code, or "" for no code. The owner answers with
## confirm_new_code, choose_language or by switching to the existing profile.
signal code_submitted(participant_code: String)
signal create_requested(participant_code: String, language: PlayerProfile.Language)
signal open_folder_requested

enum View { NONE, FILE, SWITCH, CODE, CONFIRM_CODE, LANGUAGE }

## Where the code field keeps its tape focus ring while pointer mode hides it.
const FIELD_FOCUS_META := &"office_field_focus"
const CARD_WIDTH := 480.0
## Wider with large text, so floor details stay on one line and the file fits at 720 px.
const LARGE_TEXT_CARD_WIDTH := 560.0
## The file view: the ID card column, the gap, and the record column.
const ID_CARD_WIDTH := 196.0
const LARGE_TEXT_ID_CARD_WIDTH := 228.0
const RECORD_WIDTH := 440.0
const LARGE_TEXT_RECORD_WIDTH := 500.0
const FILE_COLUMN_GAP := 20
const ID_CARD_PADDING := 14.0
const ID_CARD_RADIUS := 10
const ID_PHOTO_SIZE := Vector2(88.0, 96.0)
const ID_AVATAR_SIZE := 64.0
const ID_AVATAR_LINE := 3.0
const CARD_BORDER := 2
const CARD_RADIUS := 12
const CARD_PADDING := 24.0
const DIM_ALPHA := 0.4
const TITLE_TEXT_SIZE := 24
const ID_CODE_TEXT_SIZE := 28
const BODY_TEXT_SIZE := 16
const SMALL_TEXT_SIZE := 14
const STAT_VALUE_TEXT_SIZE := 26
const BUTTON_TEXT_SIZE := 17
const LIST_BUTTON_TEXT_SIZE := 16
const FIELD_TEXT_SIZE := 20
const BUTTON_SIZE := Vector2(150.0, 44.0)
const LANGUAGE_BUTTON_HEIGHT := 56.0
const BUTTON_GAP := 12
const LIST_GAP := 8
const STAT_GAP := 8
const STAT_COLUMNS := 3
const LARGE_TEXT_STAT_COLUMNS := 2
const STAT_PADDING := Vector2(10.0, 8.0)
const FIELD_PADDING := Vector2(12.0, 8.0)
const FOCUS_TAPE_WIDTH := 3
const SECTION_GAP := 16.0
const LINE_GAP := 8.0
## Lists longer than this scroll inside a fixed height, so the memo fits at 720 px.
const MAX_LIST_ROWS := 4
const SCROLL_BAR_GAP := 16
const MAX_FLOOR_ROWS := 2
const FLOOR_ROW_HEIGHT := 44.0
const LARGE_TEXT_FLOOR_ROW_HEIGHT := 52.0
const TAPE_SIZE := Vector2(96.0, 24.0)
const TAPE_ALPHA := 0.85
const TAPE_TILT_DEGREES := 3.0
## Fixed, so the torn ends are the same every time and never shimmer.
const TAPE_SEED := 9203
const TAPE_TEETH := 6
const OPEN_SECONDS := 0.18
const OPEN_DROP := 12.0
const MONTHS: PackedStringArray = [
	"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
]

var _view := View.NONE
## The view the file opened on; going back from it closes the file.
var _entry_view := View.NONE
var _active: PlayerProfile
var _profiles: Array[PlayerProfile] = []
var _pending_code := ""
var _reduced_motion := false
var _large_text := false
var _open_tween: Tween
## How far above its resting place the memo is drawn while it slides in.
var _drop := 0.0
var _tape_outline := PackedVector2Array()
var _dim: ColorRect
var _holder: Control
var _card: PanelContainer
var _content: VBoxContainer
var _tape: Control
var _code_field: LineEdit
var _code_message: Label


func _ready() -> void:
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_dim = ColorRect.new()
	_dim.name = "Dim"
	_dim.color = Color(OfficeUiStyle.SIDEBAR, DIM_ALPHA)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)
	# Containers reset position and rotation, so the card and its tilted tape sit in a plain
	# holder that is centred and slid by hand.
	_holder = Control.new()
	_holder.name = "Memo"
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_card = PanelContainer.new()
	_card.name = "Card"
	_card.custom_minimum_size.x = CARD_WIDTH
	_card.add_theme_stylebox_override(&"panel", _card_style())
	_holder.add_child(_card)
	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.add_theme_constant_override(&"separation", 0)
	_card.add_child(_content)
	_build_tape()
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		click_requested.emit()
		_go_back()


## Opens on the file of active. With nobody clocked in it opens on the profile list, or on
## code entry when there are no profiles yet. profiles is every profile on this PC.
func open_for(active: PlayerProfile, profiles: Array[PlayerProfile]) -> void:
	_active = active
	_profiles = profiles
	_pending_code = ""
	if visible:
		return
	visible = true
	if _active != null:
		_entry_view = View.FILE
	elif not _profiles.is_empty():
		_entry_view = View.SWITCH
	else:
		_entry_view = View.CODE
	_show(_entry_view)
	_play_open()


## Opens straight on code entry, to make a new profile. BACK, Esc and B there close the file
## rather than going to another view.
func open_for_new_profile(active: PlayerProfile, profiles: Array[PlayerProfile]) -> void:
	_active = active
	_profiles = profiles
	_pending_code = ""
	if visible:
		return
	visible = true
	_entry_view = View.CODE
	_show(View.CODE)
	_play_open()


## Closes at once and emits closed if it was open.
func close() -> void:
	if not visible:
		return
	_kill_open_tween()
	visible = false
	_view = View.NONE
	_entry_view = View.NONE
	closed.emit()


func is_open() -> bool:
	return visible


func current_view() -> View:
	return _view


## After code_submitted, for a code with no file yet: asks before making one.
func confirm_new_code(participant_code: String) -> void:
	_pending_code = participant_code
	_show(View.CONFIRM_CODE)


## After code_submitted for the no-code profile, or once a new code is confirmed.
func choose_language(participant_code: String) -> void:
	_pending_code = participant_code
	_show(View.LANGUAGE)


## Returns to code entry with message under the field, for example when saving failed.
func show_code_problem(message: String) -> void:
	_show(View.CODE)
	_set_code_message(message)


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		_kill_open_tween()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	if is_node_ready() and _view != View.NONE:
		# The stat grid changes its column count, so the view is rebuilt, keeping any code
		# the player has typed.
		var typed := _code_field.text if _code_field != null else ""
		_show(_view)
		if _code_field != null:
			_code_field.text = typed
			_code_field.caret_column = typed.length()


## The focusable controls of the current view, in focus order.
func focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	_collect_focusable(_content, chain)
	return chain


## "12 Dec 2026", in the player's local time. Empty for 0.
static func date_text(unix_time: int) -> String:
	if unix_time <= 0:
		return ""
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var date := Time.get_date_dict_from_unix_time(unix_time + bias)
	return "%d %s %d" % [date["day"], MONTHS[int(date["month"]) - 1], date["year"]]


## "1 attempt", "3 attempts".
static func count_text(count: int, singular: String, plural: String) -> String:
	return "%d %s" % [count, singular if count == 1 else plural]


func _go_back() -> void:
	match _view:
		View.SWITCH:
			if _active != null:
				_show(View.FILE)
			else:
				close()
		View.CODE:
			if _entry_view == View.CODE:
				close()
			elif not _profiles.is_empty():
				_show(View.SWITCH)
			elif _active != null:
				_show(View.FILE)
			else:
				close()
		View.CONFIRM_CODE:
			_show(View.CODE)
			_code_field.text = _pending_code
			_code_field.caret_column = _pending_code.length()
		View.LANGUAGE:
			if _pending_code.is_empty():
				_show(View.CODE)
			else:
				_show(View.CONFIRM_CODE)
		_:
			close()


func _show(view: View) -> void:
	_view = view
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_code_field = null
	_code_message = null
	var first_focus: Control
	match view:
		View.FILE:
			first_focus = _build_file()
		View.SWITCH:
			first_focus = _build_switch()
		View.CODE:
			first_focus = _build_code()
		View.CONFIRM_CODE:
			first_focus = _build_confirm_code()
		View.LANGUAGE:
			first_focus = _build_language()
	OfficeUiStyle.apply_large_text(_content, _large_text)
	_card.custom_minimum_size.x = _card_width()
	_link_focus(focus_chain())
	_layout_card()
	if first_focus != null and visible:
		first_focus.grab_focus()


## The ID card on the left, the stats and floor record on the right, CLOSE below both.
func _build_file() -> Control:
	_add_title("PERSONNEL FILE")
	_add_gap(LINE_GAP)
	var columns := HBoxContainer.new()
	columns.name = "Columns"
	columns.add_theme_constant_override(&"separation", FILE_COLUMN_GAP)
	_content.add_child(columns)
	columns.add_child(_build_id_card())
	var record := VBoxContainer.new()
	record.name = "Record"
	record.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	record.custom_minimum_size.x = (LARGE_TEXT_RECORD_WIDTH if _large_text else RECORD_WIDTH)
	record.add_theme_constant_override(&"separation", 0)
	columns.add_child(record)
	record.add_child(_build_stats())
	record.add_child(_gap(SECTION_GAP))
	record.add_child(_label("FLOOR RECORD", OfficeUiStyle.DISPLAY_FONT, SMALL_TEXT_SIZE, true))
	record.add_child(_gap(LINE_GAP))
	record.add_child(_build_floor_record())
	_add_gap(SECTION_GAP + 8.0)
	var close_button := _button("CLOSE", &"close", false, OfficeIcons.CLOSE)
	_add_button_row([close_button])
	return close_button


## A kraft staff ID: a tape header, a photo frame with the paper-doll silhouette, the code
## large, the language, the dates, and SWITCH at the foot.
func _build_id_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "IdCard"
	card.custom_minimum_size.x = LARGE_TEXT_ID_CARD_WIDTH if _large_text else ID_CARD_WIDTH
	card.add_theme_stylebox_override(&"panel", _id_card_style())
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 0)
	card.add_child(lines)
	var header := PanelContainer.new()
	header.name = "Header"
	header.add_theme_stylebox_override(&"panel", _id_header_style())
	var header_label := _centred(
		_label("STAFF ID", OfficeUiStyle.DISPLAY_FONT, SMALL_TEXT_SIZE, true)
	)
	header.add_child(header_label)
	lines.add_child(header)
	lines.add_child(_gap(SECTION_GAP))
	var photo_row := CenterContainer.new()
	photo_row.name = "Photo"
	var photo := PanelContainer.new()
	photo.custom_minimum_size = ID_PHOTO_SIZE
	photo.add_theme_stylebox_override(&"panel", _id_photo_style())
	var avatar := OfficeIconView.create(OfficeIcons.PERSON, ID_AVATAR_SIZE, ID_AVATAR_LINE)
	avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	photo.add_child(avatar)
	photo_row.add_child(photo)
	lines.add_child(photo_row)
	lines.add_child(_gap(LINE_GAP + 4.0))
	var code_label := _label(
		_active.display_code(), OfficeUiStyle.DISPLAY_FONT, ID_CODE_TEXT_SIZE, true
	)
	code_label.name = "Code"
	lines.add_child(_centred(code_label))
	var language := _label(_active.language_name(), OfficeUiStyle.BODY_FONT, BODY_TEXT_SIZE)
	language.name = "Language"
	lines.add_child(_centred(language))
	lines.add_child(_gap(LINE_GAP))
	var rule := ColorRect.new()
	rule.color = OfficeUiStyle.PAPER_EDGE
	rule.custom_minimum_size.y = 2.0
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_child(rule)
	lines.add_child(_gap(LINE_GAP))
	for line: String in [
		"Since %s" % date_text(_active.created_unix),
		"Last in %s" % date_text(_active.last_played_unix),
	]:
		lines.add_child(_centred(_label(line, OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE)))
	var spacer := _gap(SECTION_GAP)
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lines.add_child(spacer)
	var switch_button := _button("SWITCH", &"switch", false, OfficeIcons.SWITCH)
	switch_button.custom_minimum_size.x = 0.0
	switch_button.tooltip_text = "Switch profile"
	lines.add_child(switch_button)
	return card


func _build_stats() -> GridContainer:
	var grid := GridContainer.new()
	grid.name = "Stats"
	grid.columns = LARGE_TEXT_STAT_COLUMNS if _large_text else STAT_COLUMNS
	grid.add_theme_constant_override(&"h_separation", STAT_GAP)
	grid.add_theme_constant_override(&"v_separation", STAT_GAP)
	var made := ProfileStats.predictions_made(_active)
	var guesses := (
		"%d of %d" % [ProfileStats.predictions_correct(_active), made] if made > 0 else "none yet"
	)
	var approved := ProfileStats.floors_approved(_active)
	var attempts := ProfileStats.attempts(_active)
	var hints := ProfileStats.hints_used(_active)
	var terms := ProfileStats.terms_met(_active)
	for stat: Array in [
		[str(approved), "floor approved" if approved == 1 else "floors approved"],
		[str(attempts), "attempt" if attempts == 1 else "attempts"],
		[str(hints), "hint used" if hints == 1 else "hints used"],
		[guesses, "first guesses right"],
		[str(terms), "notebook term" if terms == 1 else "notebook terms"],
	]:
		grid.add_child(_stat_card(stat[0], stat[1]))
	return grid


func _stat_card(value: String, caption: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "Stat" + caption.to_pascal_case()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override(&"panel", _stat_style())
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override(&"separation", 0)
	card.add_child(lines)
	# Stat text is short and stays on one line, so the grid sizes its columns to fit it.
	var value_label := _label(value, OfficeUiStyle.DISPLAY_FONT, STAT_VALUE_TEXT_SIZE)
	value_label.name = "Value"
	value_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	lines.add_child(value_label)
	var caption_label := _label(caption, OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE)
	caption_label.name = "Caption"
	caption_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	lines.add_child(caption_label)
	return card


func _build_floor_record() -> Control:
	if _active.floor_records.is_empty():
		return _label(
			"No floors yet. Your record fills in as you work.",
			OfficeUiStyle.BODY_FONT,
			SMALL_TEXT_SIZE
		)
	var rows := VBoxContainer.new()
	rows.name = "FloorRecord"
	rows.add_theme_constant_override(&"separation", LIST_GAP)
	for record: ProfileFloorRecord in _active.floor_records.values():
		rows.add_child(_floor_row(record))
	if _active.floor_records.size() <= MAX_FLOOR_ROWS:
		return rows
	var row_height := LARGE_TEXT_FLOOR_ROW_HEIGHT if _large_text else FLOOR_ROW_HEIGHT
	return _scroll(rows, MAX_FLOOR_ROWS * (row_height + LIST_GAP))


func _floor_row(record: ProfileFloorRecord) -> VBoxContainer:
	var row := VBoxContainer.new()
	row.add_theme_constant_override(&"separation", 2)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", BUTTON_GAP)
	row.add_child(top)
	# The components guide pairs APPROVED with a check glyph; work in progress gets an open dot.
	var glyph := OfficeIconView.create(
		OfficeIcons.CHECK if record.approved else OfficeIcons.OPEN_DOT,
		OfficeUiStyle.text_size(BODY_TEXT_SIZE, _large_text),
		2.0
	)
	glyph.name = "StateGlyph"
	top.add_child(glyph)
	var title := record.title if not record.title.is_empty() else String(record.floor_id)
	var title_label := _label(title, OfficeUiStyle.BODY_FONT, BODY_TEXT_SIZE)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# One line beside the state word; a long title ends in an ellipsis.
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.clip_text = true
	top.add_child(title_label)
	# A word, not a colour, carries the state.
	var state := "APPROVED" if record.approved else "IN PROGRESS"
	var state_label := _label(state, OfficeUiStyle.DISPLAY_FONT, SMALL_TEXT_SIZE, true)
	state_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(state_label)
	var details := PackedStringArray(
		[
			count_text(record.attempts, "attempt", "attempts"),
			count_text(record.hints_used, "hint", "hints"),
		]
	)
	match record.first_prediction:
		ProfileFloorRecord.Prediction.CORRECT:
			details.append("first guess right")
		ProfileFloorRecord.Prediction.WRONG:
			details.append("first guess missed")
	# Plain time on the floor, never rated or compared.
	details.append("%s on floor" % ProfileStats.time_text(record.seconds_on_floor))
	row.add_child(_label(" · ".join(details), OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE))
	return row


func _build_switch() -> Control:
	_add_title("WHO'S CLOCKING IN?")
	_add_body("Pick your profile. Each one keeps its own record.")
	_add_gap(SECTION_GAP)
	var list := VBoxContainer.new()
	list.name = "Profiles"
	list.add_theme_constant_override(&"separation", LIST_GAP)
	var first_focus: Control
	for profile: PlayerProfile in _profiles:
		var on_shift := _active != null and profile.id() == _active.id()
		var when := (
			"ON SHIFT"
			if on_shift
			else "LAST IN %s" % date_text(profile.last_played_unix).to_upper()
		)
		var caption := (
			"%s · %s · %s" % [profile.display_code(), profile.language_short_name(), when]
		)
		var button := _button(
			caption, StringName("profile:" + profile.id()), false, OfficeIcons.PERSON
		)
		button.text_size = LIST_BUTTON_TEXT_SIZE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(button)
		if first_focus == null or on_shift:
			first_focus = button
	if _profiles.size() > MAX_LIST_ROWS:
		_content.add_child(_scroll(list, MAX_LIST_ROWS * (BUTTON_SIZE.y + LIST_GAP)))
	else:
		_content.add_child(list)
	_add_gap(LIST_GAP)
	var new_button := _button("NEW PROFILE", &"new_profile", false, OfficeIcons.PLUS)
	new_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(new_button)
	_add_gap(SECTION_GAP + 8.0)
	var folder := _button("OPEN PROFILE FOLDER", &"open_folder", false, OfficeIcons.FOLDER)
	_add_button_row([folder, _back_button()])
	return first_focus if first_focus != null else new_button


func _build_code() -> Control:
	_add_title("CLOCK IN")
	_add_body("Type your participant code if you have one: 2 to 8 letters or numbers, like E01.")
	_add_gap(SECTION_GAP)
	_code_field = LineEdit.new()
	_code_field.name = "CodeField"
	_code_field.max_length = ProfileRoster.CODE_MAX_LENGTH * 2
	_code_field.placeholder_text = "E01"
	_code_field.custom_minimum_size.y = BUTTON_SIZE.y + 8.0
	_code_field.caret_blink = true
	_code_field.keep_editing_on_text_submit = true
	_code_field.tooltip_text = "Participant code"
	_style_field(_code_field)
	_code_field.text_changed.connect(_on_code_changed)
	_code_field.text_submitted.connect(_on_code_entered)
	_code_field.gui_input.connect(_on_code_field_input)
	_content.add_child(_code_field)
	_add_gap(LINE_GAP)
	_code_message = _label("", OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE)
	_code_message.name = "CodeMessage"
	_code_message.visible = false
	_content.add_child(_code_message)
	_add_gap(LINE_GAP)
	var no_code := _button("NO CODE, JUST PLAY", &"no_code", false, OfficeIcons.FORWARD)
	no_code.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(no_code)
	_add_gap(SECTION_GAP + 8.0)
	var row: Array[OfficePaperButton] = []
	if not _profiles.is_empty() or _active != null:
		row.append(_back_button())
	else:
		row.append(_button("CANCEL", &"back", false, OfficeIcons.CLOSE))
	row.append(_button("CLOCK IN", &"clock_in", true, OfficeIcons.CHECK))
	_add_button_row(row)
	return _code_field


func _build_confirm_code() -> Control:
	_add_title("NEW PROFILE?")
	_add_body("No file for %s yet. Start a new profile?" % _pending_code)
	_add_gap(SECTION_GAP + 8.0)
	var check := _button("CHECK CODE", &"back", false, OfficeIcons.BACK)
	_add_button_row([check, _button("START PROFILE", &"start_profile", true, OfficeIcons.PLUS)])
	return check


func _build_language() -> Control:
	_add_title("PICK YOUR LANGUAGE")
	_add_body("You'll keep this language for this profile. Every floor shows its code in it.")
	_add_gap(SECTION_GAP)
	var first_focus: OfficePaperButton
	for language: PlayerProfile.Language in PlayerProfile.LANGUAGE_NAMES:
		var caption := PlayerProfile.LANGUAGE_NAMES[language].to_upper()
		var button := _button(
			caption, StringName("language:%d" % language), false, OfficeIcons.CODE
		)
		button.custom_minimum_size.y = LANGUAGE_BUTTON_HEIGHT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content.add_child(button)
		_add_gap(LIST_GAP)
		if first_focus == null:
			first_focus = button
	_add_gap(SECTION_GAP)
	_add_button_row([_back_button()])
	return first_focus


func _on_button_activated(action: StringName) -> void:
	var action_text := String(action)
	if action_text.begins_with("profile:"):
		var profile_id := action_text.trim_prefix("profile:")
		if _active != null and profile_id == _active.id():
			_show(View.FILE)
		else:
			switch_requested.emit(profile_id)
		return
	if action_text.begins_with("language:"):
		var language := int(action_text.trim_prefix("language:")) as PlayerProfile.Language
		create_requested.emit(_pending_code, language)
		return
	match action:
		&"close":
			close()
		&"back":
			_go_back()
		&"switch":
			_show(View.SWITCH)
		&"new_profile":
			_show(View.CODE)
		&"open_folder":
			open_folder_requested.emit()
		&"no_code":
			code_submitted.emit("")
		&"clock_in":
			_submit_code()
		&"start_profile":
			choose_language(_pending_code)


func _submit_code() -> void:
	var participant_code := _code_field.text
	if not ProfileRoster.is_valid_code(participant_code):
		_set_code_message("Codes are 2 to 8 letters or numbers, like E01.")
		_code_field.grab_focus()
		return
	_pending_code = participant_code
	code_submitted.emit(participant_code)


func _on_code_entered(_text: String) -> void:
	click_requested.emit()
	_submit_code()


## The field keeps Esc for itself, so it would never reach _unhandled_input; here it goes
## back like everywhere else in the memo.
func _on_code_field_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel", false, true):
		_code_field.accept_event()
		click_requested.emit()
		_go_back()


## Keeps the field to code characters in upper case as the player types.
func _on_code_changed(new_text: String) -> void:
	var normalized := ProfileRoster.normalize_code(new_text)
	if normalized != new_text:
		var caret := _code_field.caret_column
		_code_field.text = normalized
		_code_field.caret_column = mini(caret, normalized.length())
	_set_code_message("")


func _set_code_message(message: String) -> void:
	if _code_message == null:
		return
	_code_message.text = message
	_code_message.visible = not message.is_empty()


## Redraws the code field's ring after the focus-visible state changes
## (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	if is_instance_valid(_code_field):
		_apply_field_focus(_code_field)


## The tape ring after keyboard or controller navigation; none in pointer mode, where the
## blinking caret shows the field is active.
func _apply_field_focus(field: LineEdit) -> void:
	var ring: StyleBox = field.get_meta(FIELD_FOCUS_META)
	var shown := ring if OfficeUiStyle.focus_ring_visible() else StyleBoxEmpty.new()
	field.add_theme_stylebox_override(&"focus", shown)


func _on_dim_input(event: InputEvent) -> void:
	if OfficeUiStyle.is_left_press(event):
		_dim.accept_event()
		click_requested.emit()
		_go_back()


func _play_open() -> void:
	_kill_open_tween()
	if _reduced_motion:
		return
	_set_drop(-OPEN_DROP)
	_holder.modulate.a = 0.0
	_dim.modulate.a = 0.0
	_open_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.set_parallel()
	# The offset, not the position, is tweened, so _layout_card keeps the card centred while
	# its wrapped text settles.
	_open_tween.tween_method(_set_drop, -OPEN_DROP, 0.0, OPEN_SECONDS)
	_open_tween.tween_property(_holder, "modulate:a", 1.0, OPEN_SECONDS)
	_open_tween.tween_property(_dim, "modulate:a", 1.0, OPEN_SECONDS)


func _kill_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	_open_tween = null
	_drop = 0.0
	_holder.modulate.a = 1.0
	_dim.modulate.a = 1.0
	_layout_card()


func _set_drop(drop: float) -> void:
	_drop = drop
	_layout_card()


func _layout_card() -> void:
	if _card == null:
		return
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - TAPE_SIZE.x) * 0.5, -TAPE_SIZE.y * 0.5)


## Up/Down and Tab/Shift+Tab run through the view's controls and wrap, so focus never leaves
## the memo. Left/Right do the same except in the code field, where they move the caret.
func _link_focus(chain: Array[Control]) -> void:
	var count := chain.size()
	for index: int in count:
		var control := chain[index]
		var previous := control.get_path_to(chain[(index - 1 + count) % count])
		var next := control.get_path_to(chain[(index + 1) % count])
		control.focus_neighbor_top = previous
		control.focus_previous = previous
		control.focus_neighbor_bottom = next
		control.focus_next = next
		var own := control.get_path_to(control)
		control.focus_neighbor_left = own if control is LineEdit else previous
		control.focus_neighbor_right = own if control is LineEdit else next


func _collect_focusable(node: Node, chain: Array[Control]) -> void:
	for child: Node in node.get_children():
		if child is Control and (child as Control).focus_mode == Control.FOCUS_ALL:
			chain.append(child as Control)
		elif not child is OfficePaperButton:
			_collect_focusable(child, chain)


func _add_title(caption: String) -> void:
	var title := _label(caption, OfficeUiStyle.DISPLAY_FONT, TITLE_TEXT_SIZE, true)
	title.name = "Title"
	_content.add_child(title)
	_add_gap(LINE_GAP)


func _add_body(caption: String) -> void:
	var body := _label(caption, OfficeUiStyle.BODY_FONT, BODY_TEXT_SIZE)
	body.name = "Body"
	_content.add_child(body)


func _add_button_row(buttons: Array[OfficePaperButton]) -> void:
	var row := HBoxContainer.new()
	row.name = "Buttons"
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override(&"separation", BUTTON_GAP)
	for button: OfficePaperButton in buttons:
		row.add_child(button)
	_content.add_child(row)


func _add_gap(height: float) -> void:
	_content.add_child(_gap(height))


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


## The file is two columns wide; every other view is a single column.
func _card_width() -> float:
	if _view == View.FILE:
		var id_width := LARGE_TEXT_ID_CARD_WIDTH if _large_text else ID_CARD_WIDTH
		var record_width := LARGE_TEXT_RECORD_WIDTH if _large_text else RECORD_WIDTH
		return id_width + FILE_COLUMN_GAP + record_width + 2.0 * (CARD_PADDING + CARD_BORDER)
	return LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH


func _label(caption: String, base: Font, base_size: int, caps: bool = false) -> Label:
	return OfficeUiStyle.make_label(caption, OfficeUiStyle.INK, base, base_size, caps)


func _centred(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _back_button() -> OfficePaperButton:
	return _button("BACK", &"back", false, OfficeIcons.BACK)


func _button(
	caption: String, action: StringName, primary: bool, icon: StringName = &""
) -> OfficePaperButton:
	var button := OfficePaperButton.new()
	# Named after the action, so the name stays the same when the caption changes.
	button.name = String(action).replace(":", "_").to_pascal_case().validate_node_name()
	button.text = caption
	button.action_id = action
	button.primary = primary
	button.icon_id = icon
	button.surface = OfficePaperButton.Surface.PAPER
	button.text_size = BUTTON_TEXT_SIZE
	button.custom_minimum_size = BUTTON_SIZE
	button.activated.connect(_on_button_activated)
	button.click_requested.connect(click_requested.emit)
	return button


func _scroll(content: Control, height: float) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.focus_mode = Control.FOCUS_NONE
	scroll.custom_minimum_size.y = height
	# The scroll bar is drawn over the content's right edge, so the content stops short of it.
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override(&"margin_right", SCROLL_BAR_GAP)
	scroll.add_child(margin)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(content)
	return scroll


## Cream with an ink border, like the card; focus adds a tape ring outside the border.
func _style_field(field: LineEdit) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = OfficeUiStyle.CREAM
	normal.border_color = OfficeUiStyle.INK
	normal.set_border_width_all(CARD_BORDER)
	normal.set_corner_radius_all(OfficePaperButton.RADIUS)
	normal.content_margin_left = FIELD_PADDING.x
	normal.content_margin_right = FIELD_PADDING.x
	normal.content_margin_top = FIELD_PADDING.y
	normal.content_margin_bottom = FIELD_PADDING.y
	field.add_theme_stylebox_override(&"normal", normal)
	field.add_theme_stylebox_override(&"read_only", normal)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = OfficeUiStyle.TAPE
	focus.set_border_width_all(FOCUS_TAPE_WIDTH)
	focus.set_expand_margin_all(FOCUS_TAPE_WIDTH)
	focus.set_corner_radius_all(OfficePaperButton.RADIUS + FOCUS_TAPE_WIDTH)
	field.set_meta(FIELD_FOCUS_META, focus)
	_apply_field_focus(field)
	field.add_theme_color_override(&"font_color", OfficeUiStyle.INK)
	field.add_theme_color_override(&"font_placeholder_color", OfficeUiStyle.KRAFT_DARK)
	field.add_theme_color_override(&"caret_color", OfficeUiStyle.INK)
	OfficeUiStyle.style_text(field, OfficeUiStyle.BODY_FONT, FIELD_TEXT_SIZE, true)


func _build_tape() -> void:
	_tape_outline = OfficeConfirmMemo.torn_tape_outline(TAPE_SIZE, TAPE_SEED, TAPE_TEETH)
	_tape = Control.new()
	_tape.name = "Tape"
	_tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tape.size = TAPE_SIZE
	_tape.pivot_offset = TAPE_SIZE * 0.5
	_tape.rotation = deg_to_rad(TAPE_TILT_DEGREES)
	_tape.draw.connect(_draw_tape)
	_holder.add_child(_tape)


func _draw_tape() -> void:
	_tape.draw_colored_polygon(_tape_outline, Color(OfficeUiStyle.TAPE, TAPE_ALPHA))


func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(CARD_RADIUS)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(CARD_PADDING + CARD_BORDER)
	return style


## Kraft card stock with an ink edge, so the ID reads as a separate card on the cream memo.
func _id_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.KRAFT_LIGHT
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(ID_CARD_RADIUS)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	style.set_content_margin_all(ID_CARD_PADDING + CARD_BORDER)
	return style


## A tape strip across the top of the ID; ink on tape is 10.28:1.
func _id_header_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.TAPE
	style.set_corner_radius_all(4)
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


func _id_photo_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(6)
	return style


func _stat_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.KRAFT_LIGHT
	style.border_color = OfficeUiStyle.PAPER_EDGE
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(OfficePaperButton.RADIUS)
	style.content_margin_left = STAT_PADDING.x + CARD_BORDER
	style.content_margin_right = STAT_PADDING.x + CARD_BORDER
	style.content_margin_top = STAT_PADDING.y + CARD_BORDER
	style.content_margin_bottom = STAT_PADDING.y + CARD_BORDER
	return style
