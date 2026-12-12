class_name OfficeProfileDropDown
extends OfficeDropPanel

## The profile drop-down under the chip: who is on shift (information, not a control), the
## other profiles to switch to, VIEW PERSONNEL FILE and NEW PROFILE. It shows the profiles it
## is given and emits what the player picked; the main menu does the switching.

signal switch_requested(profile_id: String)
signal view_file_requested
signal new_profile_requested

const VIEW_FILE_ACTION := &"view_file"
const NEW_PROFILE_ACTION := &"new_profile"
const PROFILE_ACTION_PREFIX := "profile:"
const SECTION_GAP := 12.0
const LIST_LABEL_GAP := 8.0
const ROW_GAP := 8
const ROW_HEIGHT := 52.0
const LARGE_TEXT_ROW_HEIGHT := 61.0
const ROW_PADDING := Vector2(10.0, 5.0)
const AVATAR_GAP := 10
const CODE_TEXT_SIZE := 16
const RECORD_TEXT_SIZE := 14
## Lists longer than this scroll.
const MAX_VISIBLE_ROWS := 4
const SCROLL_BAR_GAP := 14
const ON_SHIFT_PADDING := 10.0
const ON_SHIFT_RADIUS := 9

var _active: PlayerProfile
var _profiles: Array[PlayerProfile] = []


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


func _build_content(parent: VBoxContainer) -> Control:
	parent.add_child(_build_on_shift())
	var others := other_profiles()
	var first_focus: Control
	if not others.is_empty():
		parent.add_child(_gap(SECTION_GAP))
		var label := _heading("SWITCH TO" if _active != null else "PICK YOUR PROFILE")
		label.name = "ListLabel"
		parent.add_child(label)
		parent.add_child(_gap(LIST_LABEL_GAP))
		var list := VBoxContainer.new()
		list.name = "Profiles"
		list.add_theme_constant_override(&"separation", ROW_GAP)
		for profile: PlayerProfile in others:
			var row := _profile_row(profile)
			list.add_child(row)
			if first_focus == null:
				first_focus = row
		parent.add_child(_list_area(list, others.size()))
	parent.add_child(_gap(SECTION_GAP))
	parent.add_child(_rule())
	parent.add_child(_gap(SECTION_GAP))
	if _active != null:
		var view_file := _button("VIEW PERSONNEL FILE", VIEW_FILE_ACTION, OfficeIcons.PROFILE)
		view_file.activated.connect(_on_activated)
		parent.add_child(view_file)
		parent.add_child(_gap(ROW_GAP))
		if first_focus == null:
			first_focus = view_file
	var new_profile := _button("NEW PROFILE", NEW_PROFILE_ACTION, OfficeIcons.PLUS)
	new_profile.activated.connect(_on_activated)
	parent.add_child(new_profile)
	return first_focus if first_focus != null else new_profile


## Who is on shift, on kraft card stock. Not focusable: the chip's accessible description
## carries the same words.
func _build_on_shift() -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "OnShift"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.KRAFT_LIGHT
	style.set_corner_radius_all(ON_SHIFT_RADIUS)
	style.set_content_margin_all(ON_SHIFT_PADDING)
	card.add_theme_stylebox_override(&"panel", style)
	if _active == null:
		var nobody := _label("Nobody is clocked in.", OfficeUiStyle.INK, RECORD_TEXT_SIZE)
		nobody.name = "Nobody"
		card.add_child(nobody)
		return card
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", AVATAR_GAP)
	card.add_child(row)
	row.add_child(OfficeAvatar.create(OfficeIcons.PERSON, _large_text))
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override(&"separation", 2)
	row.add_child(lines)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override(&"separation", 8)
	lines.add_child(top)
	var code := _one_line(profile_caption(_active), CODE_TEXT_SIZE, true)
	code.name = "Code"
	code.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(code)
	top.add_child(_tag("ON SHIFT", OfficeIcons.CHECK))
	var record := _label(record_line(_active), OfficeUiStyle.INK, RECORD_TEXT_SIZE)
	record.name = "Record"
	lines.add_child(record)
	return card


## A two-line paper button: the avatar, then the code and language over the record line.
func _profile_row(profile: PlayerProfile) -> OfficePaperButton:
	var row := OfficePaperButton.new()
	row.name = ("Profile_" + profile.id()).validate_node_name()
	row.action_id = StringName(PROFILE_ACTION_PREFIX + profile.id())
	row.surface = OfficePaperButton.Surface.PAPER
	row.text = ""
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.custom_minimum_size.y = LARGE_TEXT_ROW_HEIGHT if _large_text else ROW_HEIGHT
	row.accessibility_name = (
		"Switch to %s, %s. %s."
		% [profile.display_code(), profile.language_name(), record_line(profile)]
	)
	row.activated.connect(_on_activated)
	row.click_requested.connect(click_requested.emit)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override(&"margin_left", int(ROW_PADDING.x))
	margin.add_theme_constant_override(&"margin_right", int(ROW_PADDING.x))
	margin.add_theme_constant_override(&"margin_top", int(ROW_PADDING.y))
	margin.add_theme_constant_override(&"margin_bottom", int(ROW_PADDING.y))
	row.add_child(margin)
	var content := HBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override(&"separation", AVATAR_GAP)
	margin.add_child(content)
	content.add_child(OfficeAvatar.create(OfficeIcons.PERSON, _large_text))
	var lines := VBoxContainer.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.add_theme_constant_override(&"separation", 0)
	content.add_child(lines)
	lines.add_child(_one_line(profile_caption(profile), CODE_TEXT_SIZE, true))
	lines.add_child(_one_line(record_line(profile), RECORD_TEXT_SIZE, false))
	# A button can't size itself to children, so the row takes the height of its lines.
	margin.minimum_size_changed.connect(_fit_row.bind(row, margin))
	return row


func _fit_row(row: OfficePaperButton, margin: MarginContainer) -> void:
	var least := LARGE_TEXT_ROW_HEIGHT if _large_text else ROW_HEIGHT
	row.custom_minimum_size.y = maxf(least, margin.get_combined_minimum_size().y)


## The list, scrolling inside MAX_VISIBLE_ROWS rows when it is longer.
func _list_area(list: VBoxContainer, count: int) -> Control:
	if count <= MAX_VISIBLE_ROWS:
		return list
	var row_height := LARGE_TEXT_ROW_HEIGHT if _large_text else ROW_HEIGHT
	var scroll := ScrollContainer.new()
	scroll.name = "ProfileScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.focus_mode = Control.FOCUS_NONE
	scroll.custom_minimum_size.y = MAX_VISIBLE_ROWS * (row_height + ROW_GAP) - ROW_GAP
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The focus ring reaches 5 px past a row; the bar sits beyond it.
	margin.add_theme_constant_override(&"margin_left", 5)
	margin.add_theme_constant_override(&"margin_top", 5)
	margin.add_theme_constant_override(&"margin_bottom", 5)
	margin.add_theme_constant_override(&"margin_right", SCROLL_BAR_GAP)
	scroll.add_child(margin)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(list)
	scroll.custom_minimum_size.y += 10.0
	return scroll


## One line that ends in an ellipsis rather than wrapping.
func _one_line(caption: String, base_size: int, caps: bool) -> Label:
	var label := _label(caption, OfficeUiStyle.INK, base_size, caps)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.clip_text = true
	return label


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
