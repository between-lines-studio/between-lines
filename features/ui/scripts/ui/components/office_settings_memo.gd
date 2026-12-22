class_name OfficeSettingsMemo
extends Control

## The settings memo (docs/ux/settings.md): a taped cream card over a 40% dim with sound,
## text and motion settings on the left and the controls, colour and about notes on the
## right. Every change applies and saves at once through the UserSettings autoload, which it
## finds itself, so the pause menu can reuse it unchanged. It listens to setting_changed, so
## a change made elsewhere stays in sync. Without UserSettings it says so and offers nothing
## that pretends to work. BACK, Esc, B and a click on the dim close it.

signal closed
## Any button-like answer, and each effects-volume step, so the owner can play its click.
signal click_requested

const CARD_WIDTH := 760.0
const LARGE_TEXT_CARD_WIDTH := 840.0
const COLUMN_WIDTH := 344.0
const LARGE_TEXT_COLUMN_WIDTH := 384.0
const COLUMN_GAP := 24
const CARD_BORDER := 2
const CARD_RADIUS := 12
## Includes the 2 px border, so two 344 px columns 24 apart make a 760 px card.
const CARD_PADDING := 24.0
## The card keeps at least this much room above and below it before its content scrolls.
const SCREEN_MARGIN := 16.0
const DIM_ALPHA := 0.4
const TITLE_TEXT_SIZE := 24
const SMALL_TEXT_SIZE := 14
const HEADING_TEXT_SIZE := 14
const TAG_TEXT_SIZE := 12
const TOGGLE_TEXT_SIZE := 17
const TITLE_GAP := 4.0
const SUBTITLE_GAP := 20.0
const SECTION_GAP := 20.0
const HEADING_RULE_GAP := 6.0
const RULE_GAP := 12.0
const RULE_HEIGHT := 2.0
const ROW_GAP := 8.0
const DESCRIPTION_GAP := 4.0
const NOTE_GAP := 8.0
const VERSION_GAP := 4.0
const BACK_GAP := 24.0
const TOGGLE_HEIGHT := 44.0
const ICON_BOX := 20.0
const BACK_SIZE := Vector2(150.0, 44.0)
const TAPE_SIZE := Vector2(96.0, 24.0)
const TAPE_ALPHA := 0.85
const TAPE_TILT_DEGREES := 2.0
## Fixed, so the torn ends are the same every time and never shimmer.
const TAPE_SEED := 6151
const TAPE_TEETH := 6
const OPEN_SECONDS := 0.18
const OPEN_DROP := 12.0
const MUSIC_ACTION := &"music_volume"
const SFX_ACTION := &"sfx_volume"
## UserSettings volumes run 0 to 100.
const VOLUME_MAX := 100.0
const LARGE_TEXT_ACTION := &"large_text"
const REDUCE_MOTION_ACTION := &"reduce_motion"
const BACK_ACTION := &"back"
const TOGGLES: Dictionary[StringName, Array] = {
	LARGE_TEXT_ACTION: ["LARGER TEXT", "Larger text", "Makes most text a fifth bigger."],
	REDUCE_MOTION_ACTION:
	["REDUCE MOTION", "Reduce motion", "Stills the office and makes menus appear at once."],
}
const UNAVAILABLE_TEXT := "These settings aren't available here."

var _settings: Node
var _reduced_motion := false
var _large_text := false
var _device := OfficeControlHints.InputDevice.KEYBOARD_MOUSE
var _control_rows: Array[Dictionary] = []
var _open_tween: Tween
## How far above its resting place the memo is drawn while it slides in.
var _drop := 0.0
var _tape_outline := PackedVector2Array()
var _dim: ColorRect
var _holder: Control
var _card: PanelContainer
var _scroll: ScrollContainer
var _content: VBoxContainer
var _tape: Control
var _music: OfficeVolumeSlider
var _sfx: OfficeVolumeSlider
var _toggles: Dictionary[StringName, OfficePaperButton] = {}
var _back: OfficePaperButton
var _hints: OfficeControlHints


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings != null:
		_settings.connect(&"setting_changed", _on_setting_changed)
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
	_card.add_theme_stylebox_override(&"panel", _card_style())
	_holder.add_child(_card)
	# A safety net: at the layout budget it never scrolls.
	_scroll = ScrollContainer.new()
	_scroll.name = "Scroll"
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_scroll.focus_mode = Control.FOCUS_NONE
	_card.add_child(_scroll)
	_content = VBoxContainer.new()
	_content.name = "Content"
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override(&"separation", 0)
	_scroll.add_child(_content)
	_build_tape()
	resized.connect(_layout_card)
	_content.minimum_size_changed.connect(_layout_card)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		click_requested.emit()
		close()


## Opens with focus on MUSIC (or BACK without UserSettings), dropping in unless motion is
## reduced.
func open() -> void:
	if visible:
		return
	visible = true
	_rebuild()
	var first: Control = _music if _music != null else _back
	first.grab_focus()
	_kill_open_tween()
	if _reduced_motion:
		return
	_set_drop(-OPEN_DROP)
	_holder.modulate.a = 0.0
	_dim.modulate.a = 0.0
	_open_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_open_tween.set_parallel()
	_open_tween.tween_method(_set_drop, -OPEN_DROP, 0.0, OPEN_SECONDS)
	_open_tween.tween_property(_holder, "modulate:a", 1.0, OPEN_SECONDS)
	_open_tween.tween_property(_dim, "modulate:a", 1.0, OPEN_SECONDS)


## Closes at once and emits closed if it was open.
func close() -> void:
	if not visible:
		return
	for key: StringName in [MUSIC_ACTION, SFX_ACTION]:
		var slider := volume_slider(key)
		if slider != null:
			slider.end_drag()
	_kill_open_tween()
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		_kill_open_tween()


## Widens the card and rebuilds it, keeping focus where it was.
func set_large_text(enabled: bool) -> void:
	if enabled == _large_text:
		return
	_large_text = enabled
	if is_node_ready() and visible:
		# Deferred: the toggle that changed the setting is still emitting its signal.
		_rebuild_keeping_focus.call_deferred()


func set_input_device(device: OfficeControlHints.InputDevice) -> void:
	if device == OfficeControlHints.InputDevice.NONE:
		return
	_device = device
	if _hints != null:
		_hints.set_input_device(device)


## The rows the CONTROLS section lists, in OfficeControlHints' format.
func set_control_rows(rows: Array[Dictionary]) -> void:
	_control_rows = rows.duplicate(true)
	if _hints != null:
		_hints.set_rows(_control_rows)


## The focusable controls in focus order.
func focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	if _music != null:
		chain.append_array([_music, _sfx])
		chain.append_array([_toggles[LARGE_TEXT_ACTION], _toggles[REDUCE_MOTION_ACTION]])
	chain.append(_back)
	return chain


func volume_slider(key: StringName) -> OfficeVolumeSlider:
	return _music if key == MUSIC_ACTION else _sfx if key == SFX_ACTION else null


func toggle(key: StringName) -> OfficePaperButton:
	return _toggles.get(key, null)


func back_button() -> OfficePaperButton:
	return _back


func card_rect() -> Rect2:
	return Rect2(_holder.position - Vector2(0.0, _drop), _card.size)


## True when the content is taller than the card shows, which the layout budget rules out.
func is_scrolling() -> bool:
	return _content.get_combined_minimum_size().y > _scroll.size.y + 0.5


## "Larger text: on", "Reduce motion: off".
static func toggle_accessible_name(key: StringName, enabled: bool) -> String:
	var words: Array = TOGGLES[key]
	return "%s: %s" % [words[1], "on" if enabled else "off"]


func _rebuild_keeping_focus() -> void:
	var chain := focus_chain()
	var focused := chain.find(get_viewport().gui_get_focus_owner())
	_rebuild()
	chain = focus_chain()
	chain[clampi(focused, 0, chain.size() - 1)].grab_focus()


func _rebuild() -> void:
	for child: Node in _content.get_children():
		_content.remove_child(child)
		child.queue_free()
	_music = null
	_sfx = null
	_toggles.clear()
	_hints = null
	var column_width := LARGE_TEXT_COLUMN_WIDTH if _large_text else COLUMN_WIDTH
	_card.custom_minimum_size.x = LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH
	var title := _label(
		"SETTINGS", OfficeUiStyle.INK, OfficeUiStyle.DISPLAY_FONT, TITLE_TEXT_SIZE, true
	)
	title.name = "Title"
	_content.add_child(title)
	_content.add_child(_gap(TITLE_GAP))
	_content.add_child(
		_label(
			"Changes apply and save straight away.",
			OfficeUiStyle.KRAFT_DARK,
			OfficeUiStyle.BODY_FONT,
			SMALL_TEXT_SIZE
		)
	)
	_content.add_child(_gap(SUBTITLE_GAP))
	var columns := HBoxContainer.new()
	columns.name = "Columns"
	columns.add_theme_constant_override(&"separation", COLUMN_GAP)
	_content.add_child(columns)
	columns.add_child(_build_left_column(column_width))
	columns.add_child(_build_right_column(column_width))
	_content.add_child(_gap(BACK_GAP))
	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_END
	_content.add_child(back_row)
	_back = OfficePaperButton.new()
	_back.name = "Back"
	_back.text = "BACK"
	_back.action_id = BACK_ACTION
	_back.icon_id = OfficeIcons.BACK
	_back.surface = OfficePaperButton.Surface.PAPER
	_back.custom_minimum_size = BACK_SIZE
	_back.activated.connect(_on_back_activated)
	_back.click_requested.connect(click_requested.emit)
	back_row.add_child(_back)
	OfficeUiStyle.apply_large_text(_content, _large_text)
	_link_focus(focus_chain())
	_refresh_values()
	_layout_card()


func _build_left_column(width: float) -> VBoxContainer:
	var column := _column("Left", width)
	_add_section(column, "SOUND", false)
	if _settings == null:
		column.add_child(_body(UNAVAILABLE_TEXT))
	else:
		_music = _volume_row("MUSIC", "Music volume", MUSIC_ACTION)
		column.add_child(_music)
		column.add_child(_gap(ROW_GAP))
		_sfx = _volume_row("EFFECTS", "Effects volume", SFX_ACTION)
		column.add_child(_sfx)
	column.add_child(_gap(SECTION_GAP))
	_add_section(column, "TEXT AND MOTION", false)
	if _settings == null:
		column.add_child(_body(UNAVAILABLE_TEXT))
	else:
		for key: StringName in [LARGE_TEXT_ACTION, REDUCE_MOTION_ACTION]:
			if key == REDUCE_MOTION_ACTION:
				column.add_child(_gap(ROW_GAP))
			var words: Array = TOGGLES[key]
			var toggle_button := _toggle_row(key, str(words[0]), str(words[2]))
			column.add_child(toggle_button)
			column.add_child(_gap(DESCRIPTION_GAP))
			var description := _label(
				str(words[2]), OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE
			)
			description.name = "%sDescription" % String(key).to_pascal_case()
			column.add_child(description)
	column.add_child(_gap(SECTION_GAP))
	_add_section(column, "DISPLAY", true)
	column.add_child(_body("Window size and full-screen options are coming soon."))
	return column


func _build_right_column(width: float) -> VBoxContainer:
	var column := _column("Right", width)
	_add_section(column, "CONTROLS", false)
	_hints = OfficeControlHints.new()
	_hints.name = "ControlHints"
	_hints.surface = OfficeControlHints.Surface.PAPER
	_hints.set_rows(_control_rows)
	_hints.set_input_device(_device)
	_hints.set_large_text(_large_text)
	column.add_child(_hints)
	column.add_child(_gap(NOTE_GAP))
	column.add_child(_body("Changing keys is coming soon."))
	column.add_child(_gap(SECTION_GAP))
	_add_section(column, "COLOUR", true)
	column.add_child(
		_body("Colour-blind options are coming soon. Every state also has a word or mark.")
	)
	column.add_child(_gap(SECTION_GAP))
	_add_section(column, "ABOUT", false)
	column.add_child(_body("A ByteWorks puzzle game about reading code through its results."))
	column.add_child(_gap(VERSION_GAP))
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	column.add_child(_body("Version %s" % version))
	return column


func _column(column_name: String, width: float) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.name = column_name
	column.custom_minimum_size.x = width
	column.add_theme_constant_override(&"separation", 0)
	return column


## The heading (with a COMING SOON tag for placeholders), then 6, a 2 px rule, then 12.
func _add_section(column: VBoxContainer, heading: String, coming_soon: bool) -> void:
	var row := HBoxContainer.new()
	row.name = "%sHeading" % heading.to_pascal_case()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(row)
	var label := _label(
		heading, OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.DISPLAY_FONT, HEADING_TEXT_SIZE, true
	)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_FILL
	row.add_child(label)
	if coming_soon:
		row.add_child(_coming_soon_tag())
	column.add_child(_gap(HEADING_RULE_GAP))
	var rule := ColorRect.new()
	rule.color = OfficeUiStyle.PAPER_EDGE
	rule.custom_minimum_size.y = RULE_HEIGHT
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(rule)
	column.add_child(_gap(RULE_GAP))


## Nunito bold 12 caps kraft_dark on cream, 2 px kraft_dark border. Not focusable.
func _coming_soon_tag() -> PanelContainer:
	var tag := PanelContainer.new()
	tag.name = "ComingSoon"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = OfficeUiStyle.KRAFT_DARK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	tag.add_theme_stylebox_override(&"panel", style)
	var label := _label(
		"COMING SOON", OfficeUiStyle.KRAFT_DARK, OfficeUiStyle.BODY_FONT, TAG_TEXT_SIZE, true
	)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	tag.add_child(label)
	return tag


func _volume_row(caption: String, accessible_name: String, key: StringName) -> OfficeVolumeSlider:
	var slider := OfficeVolumeSlider.new()
	slider.name = String(key).to_pascal_case()
	slider.caption = caption
	slider.accessibility_name = accessible_name
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.set_large_text(_large_text)
	slider.value_changed.connect(_on_volume_changed.bind(slider, key))
	slider.drag_finished.connect(_on_volume_drag_finished.bind(slider, key))
	return slider


## A paper button that flips a setting: a box glyph, the caption, and ON or OFF at the
## right. Not toggle_mode, which would draw it sunk for as long as it is on.
func _toggle_row(key: StringName, caption: String, description: String) -> OfficePaperButton:
	var button := OfficePaperButton.new()
	button.name = String(key).to_pascal_case()
	button.text = caption
	button.action_id = key
	button.surface = OfficePaperButton.Surface.PAPER
	button.icon_at_left = true
	button.icon_box = ICON_BOX
	button.text_size = TOGGLE_TEXT_SIZE
	button.custom_minimum_size.y = TOGGLE_HEIGHT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# No tooltip: the description line is always on screen and is the description.
	button.accessibility_description = description
	button.activated.connect(_on_toggle_activated)
	button.click_requested.connect(click_requested.emit)
	_toggles[key] = button
	return button


func _on_toggle_activated(key: StringName) -> void:
	if _settings == null:
		return
	var enabled: bool = _settings.get(key)
	_settings.set(key, not enabled)


## A keyboard or controller step saves at once and clicks once. During a drag the volume is
## only heard live on its bus; the setting is saved once, when the drag ends.
func _on_volume_changed(new_value: float, slider: OfficeVolumeSlider, key: StringName) -> void:
	if _settings == null:
		return
	if slider.is_dragging():
		_preview_volume(key, roundi(new_value))
		return
	_settings.set(key, roundi(new_value))
	if key == SFX_ACTION:
		click_requested.emit()


func _on_volume_drag_finished(slider: OfficeVolumeSlider, key: StringName) -> void:
	if _settings == null:
		return
	_settings.set(key, roundi(slider.value))
	# Setting the same value again saves nothing, so put the bus back to the saved value too.
	_preview_volume(key, int(_settings.get(key)))
	if key == SFX_ACTION:
		click_requested.emit()


## Sets the bus UserSettings drives for key to volume (0 to 100) without saving. UserSettings
## saves on every change, so a drag previews here and saves once at the end.
func _preview_volume(key: StringName, volume: int) -> void:
	var constants: Dictionary = _settings.get_script().get_script_constant_map()
	var bus_name: StringName = constants.get(
		&"MUSIC_BUS" if key == MUSIC_ACTION else &"SFX_BUS", &""
	)
	var bus := AudioServer.get_bus_index(bus_name)
	if bus != -1:
		AudioServer.set_bus_volume_linear(bus, float(volume) / VOLUME_MAX)


func _on_setting_changed(key: StringName) -> void:
	if visible and key in [MUSIC_ACTION, SFX_ACTION, LARGE_TEXT_ACTION, REDUCE_MOTION_ACTION]:
		_refresh_values()


## Reads every control's state from UserSettings without emitting anything.
func _refresh_values() -> void:
	if _settings == null or _music == null:
		return
	var music: int = _settings.get(MUSIC_ACTION)
	var sfx: int = _settings.get(SFX_ACTION)
	_music.set_value_no_signal(music)
	_sfx.set_value_no_signal(sfx)
	_music.queue_redraw()
	_sfx.queue_redraw()
	for key: StringName in _toggles:
		var enabled: bool = _settings.get(key)
		var button := _toggles[key]
		button.icon_id = OfficeIcons.BOX_CHECKED if enabled else OfficeIcons.BOX_EMPTY
		button.trailing_text = "ON" if enabled else "OFF"
		button.accessibility_name = toggle_accessible_name(key, enabled)


func _on_back_activated(_action: StringName) -> void:
	close()


func _on_dim_input(event: InputEvent) -> void:
	if OfficeUiStyle.is_left_press(event):
		_dim.accept_event()
		click_requested.emit()
		close()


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


## Centred, as tall as its content up to the screen less SCREEN_MARGIN above and below.
func _layout_card() -> void:
	if _card == null:
		return
	var inset := 2.0 * CARD_PADDING
	var most := maxf(size.y - 2.0 * SCREEN_MARGIN - inset, 0.0)
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, most)
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - TAPE_SIZE.x) * 0.5, -TAPE_SIZE.y * 0.5)


## Up/Down and Tab/Shift+Tab run through the chain and wrap. Left/Right stay put, except on
## a volume row, where the slider uses them to change the value.
func _link_focus(chain: Array[Control]) -> void:
	var count := chain.size()
	for index: int in count:
		var control := chain[index]
		var previous := control.get_path_to(chain[(index - 1 + count) % count])
		var next := control.get_path_to(chain[(index + 1) % count])
		var own := control.get_path_to(control)
		control.focus_neighbor_top = previous
		control.focus_previous = previous
		control.focus_neighbor_bottom = next
		control.focus_next = next
		control.focus_neighbor_left = own
		control.focus_neighbor_right = own


func _label(caption: String, color: Color, base: Font, base_size: int, caps: bool = false) -> Label:
	return OfficeUiStyle.make_label(caption, color, base, base_size, caps)


## Nunito bold 14 ink, wrapping inside its column.
func _body(caption: String) -> Label:
	return _label(caption, OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, SMALL_TEXT_SIZE)


func _gap(height: float) -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = height
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return gap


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
	style.set_content_margin_all(CARD_PADDING)
	return style
