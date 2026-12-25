@tool
class_name OfficeProfileDropDown
extends OfficeDropPanel

signal switch_requested(profile_id: String)
signal view_file_requested
signal new_profile_requested

const ROW_SCENE := preload("res://features/ui/scenes/ui/components/office_profile_row.tscn")
const VIEW_FILE_ACTION := &"view_file"
const NEW_PROFILE_ACTION := &"new_profile"
const PROFILE_ACTION_PREFIX := "profile:"
const ROW_GAP := 8
## Lists longer than this scroll.
const MAX_VISIBLE_ROWS := 4
## The scroll area's top and bottom margins, which leave room for a row's focus ring.
const SCROLL_INSET := 10.0

var _active: PlayerProfile
var _profiles: Array[PlayerProfile] = []

@onready var _nobody: OfficeLabel = $Holder/Card/Content/OnShift/Nobody
@onready var _on_shift_row: HBoxContainer = $Holder/Card/Content/OnShift/Row
@onready var _avatar: OfficeAvatar = $Holder/Card/Content/OnShift/Row/Avatar
@onready var _code: OfficeLabel = $Holder/Card/Content/OnShift/Row/Lines/Top/Code
@onready var _on_shift_tag: OfficeTag = $Holder/Card/Content/OnShift/Row/Lines/Top/OnShiftTag
@onready var _record: OfficeLabel = $Holder/Card/Content/OnShift/Row/Lines/Record
@onready var _others: VBoxContainer = $Holder/Card/Content/Others
@onready var _list_label: OfficeLabel = $Holder/Card/Content/Others/ListLabel
@onready var _short_list: VBoxContainer = $Holder/Card/Content/Others/Profiles
@onready var _scroll: ScrollContainer = $Holder/Card/Content/Others/ProfileScroll
@onready var _long_list: VBoxContainer = $Holder/Card/Content/Others/ProfileScroll/Margin/Profiles
@onready var _view_file: OfficePaperButton = $Holder/Card/Content/ViewFile
@onready var _view_file_gap: Control = $Holder/Card/Content/ViewFileGap
@onready var _new_profile: OfficePaperButton = $Holder/Card/Content/NewProfile


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	for button: OfficePaperButton in [_view_file, _new_profile]:
		button.activated.connect(_on_activated)
		button.click_requested.connect(click_requested.emit)


## "E01 · PYTHON", "NO CODE · JS / TS".
static func profile_caption(profile: PlayerProfile) -> String:
	return "%s · %s" % [profile.display_code(), profile.language_short_name()]


## The record line ("level"): "No floors yet", "1 floor approved", "N floors approved".
static func record_line(profile: PlayerProfile) -> String:
	if ProfileStats.floors_played(profile) == 0:
		return "No floors yet"
	return OfficeProfileFile.count_text(
		ProfileStats.floors_approved(profile), "floor approved", "floors approved"
	)


## active may be null (nobody clocked in). profiles is every profile on this PC, in the
## order the list shows them.
func set_profiles(active: PlayerProfile, profiles: Array[PlayerProfile]) -> void:
	_active = active
	_profiles = profiles
	refresh()


## The profiles the list offers: every one except the one on shift.
func other_profiles() -> Array[PlayerProfile]:
	var others: Array[PlayerProfile] = []
	for profile: PlayerProfile in _profiles:
		if _active == null or profile.id() != _active.id():
			others.append(profile)
	return others


func _fill_content() -> Control:
	_show_on_shift()
	var first_row := _show_others(other_profiles())
	_view_file.visible = _active != null
	_view_file_gap.visible = _active != null
	if first_row != null:
		return first_row
	return _view_file if _active != null else _new_profile


func _show_on_shift() -> void:
	_nobody.visible = _active == null
	_on_shift_row.visible = _active != null
	if _active == null:
		return
	_code.text = profile_caption(_active)
	_record.text = record_line(_active)
	_avatar.set_large_text(_large_text)
	_on_shift_tag.set_large_text(_large_text)


## Returns the first row, or null when there is nobody to switch to.
func _show_others(others: Array[PlayerProfile]) -> OfficeProfileRow:
	_clear(_short_list)
	_clear(_long_list)
	_others.visible = not others.is_empty()
	_list_label.text = "SWITCH TO" if _active != null else "PICK YOUR PROFILE"
	var scrolls := others.size() > MAX_VISIBLE_ROWS
	_short_list.visible = not scrolls
	_scroll.visible = scrolls
	_scroll.scroll_vertical = 0
	var row_height := OfficeProfileRow.height_for(_large_text)
	_scroll.custom_minimum_size.y = (
		MAX_VISIBLE_ROWS * (row_height + ROW_GAP) - ROW_GAP + SCROLL_INSET
	)
	var first_row: OfficeProfileRow
	for profile: PlayerProfile in others:
		var row := _add_row(profile, _long_list if scrolls else _short_list)
		if first_row == null:
			first_row = row
	return first_row


func _add_row(profile: PlayerProfile, list: VBoxContainer) -> OfficeProfileRow:
	var row: OfficeProfileRow = ROW_SCENE.instantiate()
	row.name = ("Profile_" + profile.id()).validate_node_name()
	row.action_id = StringName(PROFILE_ACTION_PREFIX + profile.id())
	row.accessibility_name = (
		"Switch to %s, %s. %s."
		% [profile.display_code(), profile.language_name(), record_line(profile)]
	)
	row.activated.connect(_on_activated)
	row.click_requested.connect(click_requested.emit)
	list.add_child(row)
	row.show_profile(profile_caption(profile), record_line(profile), _large_text)
	return row


func _on_activated(action: StringName) -> void:
	var action_text := String(action)
	if action_text.begins_with(PROFILE_ACTION_PREFIX):
		switch_requested.emit(action_text.trim_prefix(PROFILE_ACTION_PREFIX))
		return
	match action:
		VIEW_FILE_ACTION:
			view_file_requested.emit()
		NEW_PROFILE_ACTION:
			new_profile_requested.emit()
