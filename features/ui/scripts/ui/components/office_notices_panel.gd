class_name OfficeNoticesPanel
extends OfficeDropPanel

## The notices panel under the bell: the active profile's notices, newest first, or a line
## saying the tray is empty, and CLOSE. The list is one focusable scroll area that scrolls
## 40 px per Up/Down and hands focus to CLOSE at either end. It shows the notices it is
## given; the owner marks them read.

const CLOSE_ACTION := &"close"
const HEADING_GAP := 12.0
const CLOSE_GAP := 16.0
const CARD_GAP := 8.0
const TITLE_TEXT_SIZE := 16
const BODY_SIZE := 14
const TAG_GAP := 6
## Lists longer than this scroll.
const MAX_VISIBLE_CARDS := 3
const SCROLL_STEP := 40.0
const SCROLL_BAR_GAP := 12
const LIST_INSET := 8
const CLOSE_BUTTON_WIDTH := 150.0
const EMPTY_TEXT := "Nothing in your inbox tray yet."

## Each entry: title, body, date (already formatted) and is_new.
var _entries: Array[Dictionary] = []
var _scroll: ScrollContainer
var _list: VBoxContainer
var _list_frame: MarginContainer
var _close_button: OfficePaperButton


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


func list_scroll() -> ScrollContainer:
	return _scroll


func _build_content(parent: VBoxContainer) -> Control:
	_scroll = null
	_list = null
	parent.add_child(_heading("NOTICES"))
	parent.add_child(_gap(HEADING_GAP))
	if _entries.is_empty():
		var empty := _label(EMPTY_TEXT, OfficeUiStyle.INK, BODY_SIZE)
		empty.name = "Empty"
		parent.add_child(empty)
	else:
		parent.add_child(_build_list())
	parent.add_child(_gap(CLOSE_GAP))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	_close_button = _button("CLOSE", CLOSE_ACTION, OfficeIcons.CLOSE)
	_close_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_close_button.custom_minimum_size.x = CLOSE_BUTTON_WIDTH
	_close_button.activated.connect(_on_close_activated)
	# Focus lands on CLOSE when the tray is empty; its description reads out why.
	_close_button.accessibility_description = EMPTY_TEXT if _entries.is_empty() else ""
	row.add_child(_close_button)
	return _scroll if _scroll != null else _close_button


func _build_list() -> Control:
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	# The frame draws the focus ring outside the scroll area, which clips its own drawing.
	_list_frame = MarginContainer.new()
	_list_frame.name = "ListFrame"
	_list_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list_frame.draw.connect(_draw_list_focus)
	_scroll = ScrollContainer.new()
	_scroll.name = "List"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.focus_mode = Control.FOCUS_ALL
	_scroll.accessibility_name = "Notices list"
	_scroll.gui_input.connect(_on_list_input)
	_scroll.focus_entered.connect(_list_frame.queue_redraw)
	_scroll.focus_exited.connect(_list_frame.queue_redraw)
	_list_frame.add_child(_scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var scrolls := _entries.size() > MAX_VISIBLE_CARDS
	# Keeps the cards clear of the focus ring drawn around the list.
	margin.add_theme_constant_override(&"margin_left", LIST_INSET)
	margin.add_theme_constant_override(&"margin_top", LIST_INSET)
	margin.add_theme_constant_override(&"margin_bottom", LIST_INSET)
	margin.add_theme_constant_override(
		&"margin_right", LIST_INSET + (SCROLL_BAR_GAP if scrolls else 0)
	)
	_scroll.add_child(margin)
	_list = VBoxContainer.new()
	_list.name = "Cards"
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_theme_constant_override(&"separation", 0)
	margin.add_child(_list)
	for index: int in _entries.size():
		if index > 0:
			_list.add_child(_gap(CARD_GAP))
			_list.add_child(_rule())
			_list.add_child(_gap(CARD_GAP))
		_list.add_child(_notice_card(_entries[index]))
	_list.minimum_size_changed.connect(_fit_list)
	_fit_list.call_deferred()
	return _list_frame


func _notice_card(entry: Dictionary) -> VBoxContainer:
	var card := VBoxContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_theme_constant_override(&"separation", 2)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override(&"separation", TAG_GAP)
	card.add_child(top)
	if bool(entry.get("is_new", false)):
		top.add_child(_tag("NEW"))
	var title := _label(str(entry.get("title", "")), OfficeUiStyle.INK, TITLE_TEXT_SIZE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.clip_text = true
	top.add_child(title)
	var body := str(entry.get("body", ""))
	if not body.is_empty():
		card.add_child(_label(body, OfficeUiStyle.INK, BODY_SIZE))
	var date := str(entry.get("date", ""))
	if not date.is_empty():
		card.add_child(_label(date, OfficeUiStyle.KRAFT_DARK, BODY_SIZE))
	return card


## Shows every card up to MAX_VISIBLE_CARDS; past that the list scrolls.
func _fit_list() -> void:
	if _list == null or not is_instance_valid(_list):
		return
	var height := 0.0
	var cards := 0
	for child: Node in _list.get_children():
		var control := child as Control
		if control is VBoxContainer:
			cards += 1
			if cards > MAX_VISIBLE_CARDS:
				break
		height += control.get_combined_minimum_size().y
	_scroll.custom_minimum_size.y = ceilf(height + 2.0 * LIST_INSET)


## Redraws the list ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	if _scroll != null and is_instance_valid(_list_frame):
		_list_frame.queue_redraw()


func _draw_list_focus() -> void:
	# Focus-visible: the list never looks pressed, so only the input mode hides its ring.
	if _scroll == null or not OfficeUiStyle.draws_focus_ring(_scroll, false):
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
