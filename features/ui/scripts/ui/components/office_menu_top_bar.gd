class_name OfficeMenuTopBar
extends Control

## The title screen's top-right bar: a dark tray hanging from the ceiling beam with the
## profile chip, the notices bell and the settings gear. The bell and gear are icon-only, so
## each shows its word in a label pill under the tray on hover or focus (one pill at a time)
## and carries it as its accessible name. The bell's red badge counts unread notices. The
## bar shows what it is given and emits what the player asked for.

signal profile_requested
signal notices_requested
signal settings_requested
## Any button-like activation, so the owner can play its click.
signal click_requested

const PROFILE_ITEM := &"profile"
const NOTICES_ITEM := &"notices"
const SETTINGS_ITEM := &"settings"
## The tray's right edge is this far from the screen's right edge.
const RIGHT_INSET := 16.0
const TRAY_BORDER := 3
const TRAY_RADIUS := 12
const TRAY_SHADOW_ALPHA := 0.42
const TRAY_SHADOW_SIZE := 6
const TRAY_SHADOW_OFFSET := Vector2(0, 3)
const TRAY_PADDING := Vector2(10.0, 6.0)
const ITEM_GAP := 8
const ICON_BUTTON_SIZE := Vector2(40.0, 40.0)
const PILL_GAP := 6.0
const PILL_BORDER := 2
const PILL_RADIUS := 9
const PILL_PADDING := Vector2(10.0, 4.0)
const PILL_TEXT_SIZE := 14
## The badge shows a digit up to this count and "9+" past it.
const MAX_BADGE_COUNT := 9

var _unread := 0
## The chip's accessible description without the open-list note.
var _chip_description := ""
var _large_text := false
var _pill_suppressed := false
var _hovered: OfficePaperButton
var _return_target: Control
var _first_rail: Control
var _last_rail: Control
var _tray: PanelContainer
var _row: HBoxContainer
var _chip: OfficeProfileChip
var _bell: OfficePaperButton
var _gear: OfficePaperButton
var _pill: PanelContainer
var _pill_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_right = -RIGHT_INSET
	offset_top = 0.0
	_tray = PanelContainer.new()
	_tray.name = "Tray"
	_tray.mouse_filter = Control.MOUSE_FILTER_PASS
	_tray.add_theme_stylebox_override(&"panel", _tray_style())
	add_child(_tray)
	_row = HBoxContainer.new()
	_row.name = "Items"
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override(&"separation", ITEM_GAP)
	_tray.add_child(_row)
	_chip = OfficeProfileChip.new()
	_chip.name = "ProfileChip"
	_chip.action_id = PROFILE_ITEM
	_add_item(_chip)
	_bell = _icon_button(NOTICES_ITEM, OfficeIcons.BELL)
	_bell.name = "NoticesBell"
	_add_item(_bell)
	_gear = _icon_button(SETTINGS_ITEM, OfficeIcons.SETTINGS)
	_gear.name = "SettingsGear"
	_gear.accessibility_name = "Settings"
	_add_item(_gear)
	_build_pill()
	set_unread_count(0)
	_tray.minimum_size_changed.connect(_fit)
	_fit()


## The chip's accessible description: description, plus "List open." while the drop-down is
## open.
static func chip_description(description: String, open: bool) -> String:
	if not open:
		return description
	return "List open." if description.is_empty() else "%s List open." % description


## The badge's text: "" for 0 or less (no badge), the digit up to 9, then "9+".
static func badge_text(count: int) -> String:
	if count <= 0:
		return ""
	return str(count) if count <= MAX_BADGE_COUNT else "%d+" % MAX_BADGE_COUNT


## The bell's label pill: "NOTICES", or "NOTICES · 3 NEW" with unread notices.
static func notices_pill_text(count: int) -> String:
	if count <= 0:
		return "NOTICES"
	return "NOTICES · %s NEW" % badge_text(count)


## The bell's accessible name: "Notices", "Notices, 3 unread", "Notices, 9 or more unread".
static func notices_accessible_name(count: int) -> String:
	if count <= 0:
		return "Notices"
	if count > MAX_BADGE_COUNT:
		return "Notices, %d or more unread" % MAX_BADGE_COUNT
	return "Notices, %d unread" % count


## caption is what the chip reads; mode picks its avatar and chevron.
func set_profile(caption: String, mode: OfficeProfileChip.Mode) -> void:
	_chip.set_profile(caption, mode)


## The chip's tooltip and accessible name, and its accessible description.
func set_profile_accessibility(accessible_name: String, description: String) -> void:
	_chip.tooltip_text = accessible_name
	_chip.accessibility_name = accessible_name
	_chip_description = description
	_chip.accessibility_description = chip_description(description, _chip.is_open())


## Without profiles (previews and tests) the chip is hidden and the bar holds the bell and
## the gear only.
func set_profile_available(available: bool) -> void:
	_chip.visible = available
	_link_focus()


## The profile drop-down is open: the chip's chevron points up.
func set_profile_open(open: bool) -> void:
	_chip.set_open(open)
	_chip.accessibility_description = chip_description(_chip_description, open)


func set_unread_count(count: int) -> void:
	_unread = maxi(count, 0)
	_bell.badge_text = badge_text(_unread)
	_bell.accessibility_name = notices_accessible_name(_unread)
	_update_pill()


func item(id: StringName) -> OfficePaperButton:
	match id:
		PROFILE_ITEM:
			return _chip
		NOTICES_ITEM:
			return _bell
		SETTINGS_ITEM:
			return _gear
	return null


## The shown items, left to right.
func visible_items() -> Array[OfficePaperButton]:
	var shown: Array[OfficePaperButton] = []
	for button: OfficePaperButton in [_chip, _bell, _gear]:
		if button.visible:
			shown.append(button)
	return shown


## The first shown item: where Right from the rail and Tab past the rail lead.
func first_item() -> OfficePaperButton:
	return visible_items()[0]


## Focuses the item; false if it is hidden.
func focus_item(id: StringName) -> bool:
	var button := item(id)
	if button == null or not button.visible:
		return false
	button.grab_focus()
	return true


## The id of the focused item, or an empty StringName.
func focused_item() -> StringName:
	for button: OfficePaperButton in visible_items():
		if button.has_focus():
			return button.action_id
	return &""


## While false no item takes focus (a panel or memo is open). They stay clickable.
func set_focusable(enabled: bool) -> void:
	for button: OfficePaperButton in [_chip, _bell, _gear]:
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
	_update_pill()


## Hides the label pill while a panel or memo is open.
func set_pill_suppressed(suppressed: bool) -> void:
	_pill_suppressed = suppressed
	_update_pill()


## The pill's text while it shows, or "" while it is hidden.
func shown_pill_text() -> String:
	return _pill_label.text if _pill.visible else ""


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	OfficeUiStyle.apply_large_text(self, enabled)
	for button: OfficePaperButton in [_chip, _bell, _gear]:
		button.queue_redraw()
	_fit()
	_update_pill.call_deferred()


## The tray's rectangle in this bar's parent's coordinates.
func tray_rect() -> Rect2:
	return Rect2(position + _tray.position, _tray.size)


## An item's rectangle in this bar's parent's coordinates.
func item_rect(id: StringName) -> Rect2:
	var button := item(id)
	return Rect2(position + _tray.position + _row.position + button.position, button.size)


## Where Left and Down lead back to (the rail button that last had focus), and where Tab
## past the gear and Shift+Tab before the first item lead (the rail's first and last).
func set_rail_links(return_target: Control, first_rail: Control, last_rail: Control) -> void:
	_return_target = return_target
	_first_rail = first_rail
	_last_rail = last_rail
	_link_focus()


## Left/Right move between the shown items without wrapping; Left from the first item and
## Down from any item return to the rail; Up stays put. Tab runs chip, bell, gear, then the
## rail's first button; Shift+Tab from the first item goes to the rail's last.
func _link_focus() -> void:
	var items := visible_items()
	var count := items.size()
	for index: int in count:
		var button := items[index]
		var own := button.get_path_to(button)
		var back_to_rail := button.get_path_to(_return_target) if _return_target != null else own
		button.focus_neighbor_top = own
		button.focus_neighbor_bottom = back_to_rail
		button.focus_neighbor_left = (
			button.get_path_to(items[index - 1]) if index > 0 else back_to_rail
		)
		button.focus_neighbor_right = (
			button.get_path_to(items[index + 1]) if index < count - 1 else own
		)
		if index > 0:
			button.focus_previous = button.get_path_to(items[index - 1])
		elif _last_rail != null:
			button.focus_previous = button.get_path_to(_last_rail)
		if index < count - 1:
			button.focus_next = button.get_path_to(items[index + 1])
		elif _first_rail != null:
			button.focus_next = button.get_path_to(_first_rail)


func _add_item(button: OfficePaperButton) -> void:
	button.surface = OfficePaperButton.Surface.SIDEBAR
	button.activated.connect(_on_item_activated)
	button.click_requested.connect(click_requested.emit)
	button.mouse_entered.connect(_on_item_hovered.bind(button, true))
	button.mouse_exited.connect(_on_item_hovered.bind(button, false))
	button.focus_entered.connect(_update_pill)
	button.focus_exited.connect(_update_pill)
	_row.add_child(button)


func _icon_button(id: StringName, icon: StringName) -> OfficePaperButton:
	var button := OfficePaperButton.new()
	button.action_id = id
	button.icon_id = icon
	button.icon_only = true
	button.custom_minimum_size = ICON_BUTTON_SIZE
	# No tooltip: the label pill already shows the word, and a tooltip could cover it.
	button.tooltip_text = ""
	return button


func _on_item_activated(id: StringName) -> void:
	match id:
		PROFILE_ITEM:
			profile_requested.emit()
		NOTICES_ITEM:
			notices_requested.emit()
		SETTINGS_ITEM:
			settings_requested.emit()


func _on_item_hovered(button: OfficePaperButton, entered: bool) -> void:
	if entered:
		_hovered = button
	elif _hovered == button:
		_hovered = null
	_update_pill()


## The pill text of a bar item, or "" for the chip, which has none.
func _pill_text_for(button: OfficePaperButton) -> String:
	if button == _bell:
		return notices_pill_text(_unread)
	if button == _gear:
		return "SETTINGS"
	return ""


## Shows or hides the focus-only pill when the focus-visible state changes
## (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	_update_pill()


## At most one pill: the hovered item's while the pointer is over the bar, otherwise the
## focused item's while its focus ring shows. None while a panel or memo is open.
func _update_pill() -> void:
	if _pill == null:
		return
	var target: OfficePaperButton = _hovered
	if target == null:
		# The focused button's pill shows only while the focus ring does (focus-visible).
		for button: OfficePaperButton in [_bell, _gear]:
			if button.has_focus() and OfficeUiStyle.focus_ring_visible():
				target = button
	var text := "" if target == null or _pill_suppressed else _pill_text_for(target)
	_pill.visible = not text.is_empty()
	if text.is_empty():
		return
	_pill_label.text = text
	_pill.size = _pill.get_combined_minimum_size()
	var button_rect := Rect2(_tray.position + _row.position + target.position, target.size)
	var x := button_rect.get_center().x - _pill.size.x * 0.5
	# The screen edge is RIGHT_INSET past this bar, so the pill stays RIGHT_INSET clear of it
	# by ending at the bar's right edge.
	x = minf(x, size.x - _pill.size.x)
	_pill.position = Vector2(x, _tray.position.y + _tray.size.y + PILL_GAP).round()


func _build_pill() -> void:
	_pill = PanelContainer.new()
	_pill.name = "LabelPill"
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.TAPE
	style.set_border_width_all(PILL_BORDER)
	style.set_corner_radius_all(PILL_RADIUS)
	style.content_margin_left = PILL_PADDING.x + PILL_BORDER
	style.content_margin_right = PILL_PADDING.x + PILL_BORDER
	style.content_margin_top = PILL_PADDING.y + PILL_BORDER
	style.content_margin_bottom = PILL_PADDING.y + PILL_BORDER
	_pill.add_theme_stylebox_override(&"panel", style)
	add_child(_pill)
	_pill_label = OfficeUiStyle.make_label(
		"", OfficeUiStyle.CREAM, OfficeUiStyle.BODY_FONT, PILL_TEXT_SIZE, true
	)
	_pill_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_pill.add_child(_pill_label)


## The bar is exactly as big as its tray, anchored to the top right and growing left.
func _fit() -> void:
	var tray_size := _tray.get_combined_minimum_size()
	offset_left = offset_right - tray_size.x
	offset_bottom = offset_top + tray_size.y
	_tray.position = Vector2.ZERO
	_tray.size = tray_size
	_update_pill()


## sidebar, with a kraft_dark edge on the left, right and bottom; the window edge frames the
## top. Rounded at the bottom only.
func _tray_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.SIDEBAR
	style.border_color = OfficeUiStyle.KRAFT_DARK
	style.border_width_left = TRAY_BORDER
	style.border_width_right = TRAY_BORDER
	style.border_width_bottom = TRAY_BORDER
	style.corner_radius_bottom_left = TRAY_RADIUS
	style.corner_radius_bottom_right = TRAY_RADIUS
	style.shadow_color = Color(OfficeUiStyle.SIDEBAR_EDGE, TRAY_SHADOW_ALPHA)
	style.shadow_size = TRAY_SHADOW_SIZE
	style.shadow_offset = TRAY_SHADOW_OFFSET
	style.content_margin_left = TRAY_PADDING.x
	style.content_margin_right = TRAY_PADDING.x
	style.content_margin_top = TRAY_PADDING.y
	style.content_margin_bottom = TRAY_PADDING.y
	return style
