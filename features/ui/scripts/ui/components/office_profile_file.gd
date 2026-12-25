@tool
class_name OfficeProfileFile
extends Control

## Shows what it is given and emits what the player asked for; the owner does the switching
## and saving. Going back from the view the file opened on closes it.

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

const LIST_BUTTON_SCENE := preload("res://features/ui/scenes/ui/components/office_list_button.tscn")
const CARD_WIDTH := 480.0
## Wider with large text, so floor details stay on one line and the file fits at 720 px.
const LARGE_TEXT_CARD_WIDTH := 560.0
const LIST_BUTTON_TEXT_SIZE := 16
const FIELD_TEXT_SIZE := 20
const LANGUAGE_BUTTON_HEIGHT := 56.0
const LIST_GAP := 8
## Longer profile lists scroll, so the memo fits at 720 px.
const MAX_LIST_ROWS := 4
const LIST_ROW_HEIGHT := 44.0
const OPEN_SECONDS := 0.18
const OPEN_DROP := 12.0
const MONTHS: PackedStringArray = [
	"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
]

## The view the editor shows; the game picks its own.
@export var preview_view := View.FILE:
	set(value):
		preview_view = value
		if Engine.is_editor_hint() and is_node_ready():
			_show_only(value)
			_layout_card()
@export var field_focus_ring: StyleBoxFlat

var _view := View.NONE
var _entry_view := View.NONE
var _active: PlayerProfile
var _profiles: Array[PlayerProfile] = []
var _pending_code := ""
var _reduced_motion := false
var _large_text := false
var _open_tween: Tween
## How far above its resting place the memo is drawn while it slides in.
var _drop := 0.0

@onready var _dim: ColorRect = $Dim
@onready var _holder: Control = $Memo
@onready var _card: PanelContainer = $Memo/Card
@onready var _tape: OfficeTornTape = $Memo/Tape
@onready var _views: Dictionary[View, VBoxContainer] = {
	View.FILE: $Memo/Card/Views/File,
	View.SWITCH: $Memo/Card/Views/Switch,
	View.CODE: $Memo/Card/Views/Code,
	View.CONFIRM_CODE: $Memo/Card/Views/ConfirmCode,
	View.LANGUAGE: $Memo/Card/Views/Language,
}
@onready var _record: OfficePersonnelRecord = $Memo/Card/Views/File/PersonnelRecord
@onready var _close_button: OfficePaperButton = $Memo/Card/Views/File/Buttons/Close
@onready var _short_list: VBoxContainer = $Memo/Card/Views/Switch/Profiles
@onready var _scroll: ScrollContainer = $Memo/Card/Views/Switch/ProfileScroll
@onready var _long_list: VBoxContainer = $Memo/Card/Views/Switch/ProfileScroll/Margin/Rows
@onready var _new_profile: OfficePaperButton = $Memo/Card/Views/Switch/NewProfile
@onready var _code_field: LineEdit = $Memo/Card/Views/Code/CodeField
@onready var _code_message: OfficeLabel = $Memo/Card/Views/Code/CodeMessage
@onready var _code_back: OfficePaperButton = $Memo/Card/Views/Code/Buttons/Back
@onready var _confirm_body: OfficeLabel = $Memo/Card/Views/ConfirmCode/Body
@onready var _check_code: OfficePaperButton = $Memo/Card/Views/ConfirmCode/Buttons/CheckCode
@onready var _languages: VBoxContainer = $Memo/Card/Views/Language/Languages


func _ready() -> void:
	resized.connect(_layout_card)
	_card.minimum_size_changed.connect(_layout_card)
	_style_field()
	if Engine.is_editor_hint():
		_add_language_buttons()
		_show_only(preview_view)
		_layout_card()
		return
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	visible = false
	_dim.gui_input.connect(_on_dim_input)
	for button: Node in _card.find_children("*", "Button", true, false):
		_connect_button(button as OfficePaperButton)
	_add_language_buttons()
	# The rows only have positions once both have been laid out.
	_long_list.sort_children.connect(_scroll_to_focus.call_deferred)
	_scroll.get_v_scroll_bar().changed.connect(_scroll_to_focus.call_deferred)
	_code_field.max_length = ProfileRoster.CODE_MAX_LENGTH * 2
	_code_field.text_changed.connect(_on_code_changed)
	_code_field.text_submitted.connect(_on_code_entered)
	_code_field.gui_input.connect(_on_code_field_input)


func _notification(what: int) -> void:
	# Keeps the editor preview's font overrides out of the saved scene.
	if what == NOTIFICATION_EDITOR_PRE_SAVE and is_node_ready():
		OfficeUiStyle.clear_text(_code_field)
	elif what == NOTIFICATION_EDITOR_POST_SAVE and is_node_ready():
		_style_field()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		click_requested.emit()
		_go_back()


## With nobody clocked in it opens on the profile list, or on code entry when there are no
## profiles yet. profiles is every profile on this PC.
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


## Opens straight on code entry; going back from there closes the file.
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
		var typed := _code_field.text
		_show(_view)
		_code_field.text = typed
		_code_field.caret_column = typed.length()


## The focusable controls of the current view, in focus order.
func focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	if _view != View.NONE:
		_collect_focusable(_views[_view], chain)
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
	_show_only(view)
	var first_focus: Control
	match view:
		View.FILE:
			_record.show_profile(_active, _large_text)
			first_focus = _close_button
		View.SWITCH:
			first_focus = _fill_profiles()
		View.CODE:
			first_focus = _reset_code()
		View.CONFIRM_CODE:
			_confirm_body.text = "No file for %s yet. Start a new profile?" % _pending_code
			first_focus = _check_code
		View.LANGUAGE:
			first_focus = _languages.get_child(0)
	if view != View.NONE:
		OfficeUiStyle.apply_large_text(_views[view], _large_text)
	# The file view is as wide as its two columns.
	var width := LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH
	_card.custom_minimum_size.x = 0.0 if view == View.FILE else width
	_link_focus(focus_chain())
	_layout_card()
	if first_focus != null and visible:
		first_focus.grab_focus()


func _scroll_to_focus() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	if focused != null and _long_list.is_ancestor_of(focused):
		_scroll.ensure_control_visible(focused)


func _show_only(view: View) -> void:
	for key: View in _views:
		_views[key].visible = key == view


## Returns the row to focus: the profile on shift, else the first.
func _fill_profiles() -> OfficePaperButton:
	for list: VBoxContainer in [_short_list, _long_list]:
		for child: Node in list.get_children():
			list.remove_child(child)
			child.queue_free()
	var scrolls := _profiles.size() > MAX_LIST_ROWS
	_short_list.visible = not scrolls
	_scroll.visible = scrolls
	_scroll.scroll_vertical = 0
	_scroll.custom_minimum_size.y = MAX_LIST_ROWS * (LIST_ROW_HEIGHT + LIST_GAP)
	var first_focus: OfficePaperButton
	for profile: PlayerProfile in _profiles:
		var on_shift := _active != null and profile.id() == _active.id()
		var last_in := "LAST IN %s" % date_text(profile.last_played_unix).to_upper()
		var button: OfficePaperButton = LIST_BUTTON_SCENE.instantiate()
		button.name = ("Profile_" + profile.id()).validate_node_name()
		button.text = (
			"%s · %s · %s"
			% [
				profile.display_code(),
				profile.language_short_name(),
				"ON SHIFT" if on_shift else last_in,
			]
		)
		button.action_id = StringName("profile:" + profile.id())
		button.text_size = LIST_BUTTON_TEXT_SIZE
		_connect_button(button)
		(_long_list if scrolls else _short_list).add_child(button)
		if first_focus == null or on_shift:
			first_focus = button
	return first_focus if first_focus != null else _new_profile


func _reset_code() -> LineEdit:
	_code_field.text = ""
	_set_code_message("")
	var can_go_back := not _profiles.is_empty() or _active != null
	_code_back.text = "BACK" if can_go_back else "CANCEL"
	_code_back.icon_id = OfficeIcons.BACK if can_go_back else OfficeIcons.CLOSE
	return _code_field


func _add_language_buttons() -> void:
	for language: PlayerProfile.Language in PlayerProfile.LANGUAGE_NAMES:
		var button: OfficePaperButton = LIST_BUTTON_SCENE.instantiate()
		button.name = "Language%d" % language
		button.text = PlayerProfile.LANGUAGE_NAMES[language].to_upper()
		button.action_id = StringName("language:%d" % language)
		button.icon_id = OfficeIcons.CODE
		button.custom_minimum_size.y = LANGUAGE_BUTTON_HEIGHT
		_connect_button(button)
		_languages.add_child(button)


func _connect_button(button: OfficePaperButton) -> void:
	button.activated.connect(_on_button_activated)
	button.click_requested.connect(click_requested.emit)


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


## The field keeps Esc for itself, so it would never reach _unhandled_input.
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
	_code_message.text = message
	_code_message.visible = not message.is_empty()


## Called through OfficeUiStyle.FOCUS_RING_GROUP. In pointer mode the blinking caret shows
## the field is active instead.
func refresh_focus_ring() -> void:
	var ring: StyleBox = (
		field_focus_ring if OfficeUiStyle.focus_ring_visible() else StyleBoxEmpty.new()
	)
	_code_field.add_theme_stylebox_override(&"focus", ring)


func _style_field() -> void:
	OfficeUiStyle.style_text(_code_field, OfficeUiStyle.BODY_FONT, FIELD_TEXT_SIZE, true)
	if not Engine.is_editor_hint():
		refresh_focus_ring()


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
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - _tape.size.x) * 0.5, -_tape.size.y * 0.5)


## Left/Right move like Up/Down, except in the code field, where they move the caret.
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
		var control := child as Control
		if control == null or not control.visible:
			continue
		if control.focus_mode == Control.FOCUS_ALL:
			chain.append(control)
		elif not control is OfficePaperButton:
			_collect_focusable(control, chain)
