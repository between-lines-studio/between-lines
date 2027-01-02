@tool
class_name OfficeNoticesPanel
extends OfficeDropPanel

const CARD_SCENE := preload("res://features/ui/scenes/ui/components/office_notice_card.tscn")
const DIVIDER_SCENE := preload("res://features/ui/scenes/ui/components/office_divider.tscn")
## Lists longer than this scroll.
const MAX_VISIBLE_CARDS := 3
const SCROLL_STEP := 40.0
const SCROLL_BAR_GAP := 12
const LIST_INSET := 8

## Each entry: title, body, date (already formatted) and is_new.
var _entries: Array[Dictionary] = []

@onready var _empty: OfficeLabel = $Holder/Card/Content/Empty
@onready var _list_frame: MarginContainer = $Holder/Card/Content/ListFrame
@onready var _scroll: ScrollContainer = $Holder/Card/Content/ListFrame/List
@onready var _list_margin: MarginContainer = $Holder/Card/Content/ListFrame/List/Margin
@onready var _list: VBoxContainer = $Holder/Card/Content/ListFrame/List/Margin/Cards
@onready var _close_button: OfficePaperButton = $Holder/Card/Content/CloseRow/Close


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	# The frame draws the focus ring because the scroll area clips its own drawing.
	_list_frame.draw.connect(_draw_list_focus)
	_scroll.gui_input.connect(_on_list_input)
	_scroll.focus_entered.connect(_list_frame.queue_redraw)
	_scroll.focus_exited.connect(_list_frame.queue_redraw)
	_list.minimum_size_changed.connect(_fit_list)
	_close_button.activated.connect(_on_close_activated)
	_close_button.click_requested.connect(click_requested.emit)


## A notice as the panel shows it. is_new keeps its unread state from when the panel opened.
static func entry_for(notice: ProfileNotice) -> Dictionary:
	return {
		"title": notice.title,
		"body": notice.body,
		"date": _short_date(notice.created_unix),
		"is_new": not notice.read,
	}


## "12 Dec": the date without its year.
static func _short_date(unix_time: int) -> String:
	var full := OfficeProfileFile.date_text(unix_time)
	var parts := full.split(" ")
	return " ".join(parts.slice(0, 2)) if parts.size() >= 2 else full


func set_entries(entries: Array[Dictionary]) -> void:
	_entries = entries.duplicate(true)
	refresh()


func entries() -> Array[Dictionary]:
	return _entries.duplicate(true)


func close_button() -> OfficePaperButton:
	return _close_button


## Null while the tray is empty.
func list_scroll() -> ScrollContainer:
	return null if _entries.is_empty() else _scroll


func _fill_content() -> Control:
	var is_empty := _entries.is_empty()
	_empty.visible = is_empty
	_list_frame.visible = not is_empty
	# Focus lands on CLOSE when the tray is empty; its description reads out why.
	_close_button.accessibility_description = _empty.text if is_empty else ""
	_clear(_list)
	if is_empty:
		return _close_button
	_scroll.scroll_vertical = 0
	var scrolls := _entries.size() > MAX_VISIBLE_CARDS
	_list_margin.add_theme_constant_override(
		&"margin_right", LIST_INSET + (SCROLL_BAR_GAP if scrolls else 0)
	)
	for index: int in _entries.size():
		if index > 0:
			_list.add_child(DIVIDER_SCENE.instantiate())
		var card: OfficeNoticeCard = CARD_SCENE.instantiate()
		_list.add_child(card)
		card.show_entry(_entries[index], _large_text)
	_fit_list.call_deferred()
	return _scroll


## Shows every card up to MAX_VISIBLE_CARDS; past that the list scrolls.
func _fit_list() -> void:
	var height := 0.0
	var cards := 0
	for child: Node in _list.get_children():
		if child is OfficeNoticeCard:
			cards += 1
			if cards > MAX_VISIBLE_CARDS:
				break
		height += (child as Control).get_combined_minimum_size().y
	_scroll.custom_minimum_size.y = ceilf(height + 2.0 * LIST_INSET)


## Called through OfficeUiStyle.FOCUS_RING_GROUP.
func refresh_focus_ring() -> void:
	_list_frame.queue_redraw()


func _draw_list_focus() -> void:
	# Focus-visible: the list never looks pressed, so only the input mode hides its ring.
	if not OfficeUiStyle.draws_focus_ring(_scroll, false):
		return
	var rect := Rect2(Vector2.ZERO, _list_frame.size)
	var tape := StyleBoxFlat.new()
	tape.draw_center = false
	tape.border_color = OfficeUiStyle.TAPE
	tape.set_border_width_all(OfficePaperButton.FOCUS_TAPE_WIDTH)
	tape.set_expand_margin_all(
		OfficePaperButton.FOCUS_TAPE_WIDTH + OfficePaperButton.FOCUS_INK_WIDTH
	)
	tape.set_corner_radius_all(OfficePaperButton.RADIUS)
	var ink := StyleBoxFlat.new()
	ink.draw_center = false
	ink.border_color = OfficeUiStyle.INK
	ink.set_border_width_all(OfficePaperButton.FOCUS_INK_WIDTH)
	ink.set_expand_margin_all(OfficePaperButton.FOCUS_INK_WIDTH)
	ink.set_corner_radius_all(OfficePaperButton.RADIUS)
	_list_frame.draw_style_box(tape, rect)
	_list_frame.draw_style_box(ink, rect)


## Up/Down scroll by SCROLL_STEP; at either end they move on to CLOSE.
func _on_list_input(event: InputEvent) -> void:
	var down := event.is_action_pressed(&"ui_down", true, true)
	var up := event.is_action_pressed(&"ui_up", true, true)
	if not down and not up:
		return
	_scroll.accept_event()
	var bar := _scroll.get_v_scroll_bar()
	var top := _scroll.scroll_vertical <= 0
	var bottom := _scroll.scroll_vertical >= int(bar.max_value - bar.page) - 1
	if (down and bottom) or (up and top):
		_close_button.grab_focus()
		return
	_scroll.scroll_vertical += int(SCROLL_STEP if down else -SCROLL_STEP)


func _on_close_activated(_action: StringName) -> void:
	close()
