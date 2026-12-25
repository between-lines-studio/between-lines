@tool
class_name OfficeSettingsMemo
extends Control

## Every change applies and saves at once through the UserSettings autoload, which the memo
## finds itself, so any screen can reuse it.

signal closed
## Any button-like answer, and each effects-volume step, so the owner can play its click.
signal click_requested

const CARD_WIDTH := 760.0
const LARGE_TEXT_CARD_WIDTH := 840.0
const COLUMN_WIDTH := 344.0
const LARGE_TEXT_COLUMN_WIDTH := 384.0
## The card style's content margin, which includes its border.
const CARD_PADDING := 24.0
## The card keeps at least this much room above and below it before its content scrolls.
const SCREEN_MARGIN := 16.0
const OPEN_SECONDS := 0.18
const OPEN_DROP := 12.0
const MUSIC_ACTION := &"music_volume"
const SFX_ACTION := &"sfx_volume"
## UserSettings volumes run 0 to 100.
const VOLUME_MAX := 100.0
const LARGE_TEXT_ACTION := &"large_text"
const REDUCE_MOTION_ACTION := &"reduce_motion"
const TOGGLE_NAMES: Dictionary[StringName, String] = {
	LARGE_TEXT_ACTION: "Larger text",
	REDUCE_MOTION_ACTION: "Reduce motion",
}

var _settings: Node
var _reduced_motion := false
var _large_text := false
var _open_tween: Tween
## How far above its resting place the memo is drawn while it slides in.
var _drop := 0.0

@onready var _dim: ColorRect = $Dim
@onready var _holder: Control = $Memo
@onready var _card: PanelContainer = $Memo/Card
@onready var _tape: OfficeTornTape = $Memo/Tape
@onready var _scroll: ScrollContainer = $Memo/Card/Scroll
@onready var _content: VBoxContainer = $Memo/Card/Scroll/Content
@onready var _left: VBoxContainer = $Memo/Card/Scroll/Content/Columns/Left
@onready var _right: VBoxContainer = $Memo/Card/Scroll/Content/Columns/Right
@onready var _volumes: VBoxContainer = $Memo/Card/Scroll/Content/Columns/Left/Volumes
@onready var _music: OfficeVolumeSlider = _volumes.get_node(^"MusicVolume")
@onready var _sfx: OfficeVolumeSlider = _volumes.get_node(^"SfxVolume")
@onready var _no_volumes: OfficeLabel = _left.get_node(^"NoVolumes")
@onready var _toggle_rows: VBoxContainer = $Memo/Card/Scroll/Content/Columns/Left/Toggles
@onready var _no_toggles: OfficeLabel = _left.get_node(^"NoToggles")
@onready var _toggles: Dictionary[StringName, OfficePaperButton] = {
	LARGE_TEXT_ACTION: _toggle_rows.get_node(^"LargeText"),
	REDUCE_MOTION_ACTION: _toggle_rows.get_node(^"ReduceMotion"),
}
@onready var _hints: OfficeControlHints = _right.get_node(^"ControlHints")
@onready var _version: OfficeLabel = _right.get_node(^"Version")
@onready var _back: OfficePaperButton = $Memo/Card/Scroll/Content/BackRow/Back


func _ready() -> void:
	resized.connect(_layout_card)
	_content.minimum_size_changed.connect(_layout_card)
	if Engine.is_editor_hint():
		_hints.set_rows(OfficeControlHints.settings_rows())
		_layout_card()
		return
	visible = false
	_version.text = "Version %s" % ProjectSettings.get_setting("application/config/version", "")
	_settings = get_node_or_null(^"/root/UserSettings")
	if _settings != null:
		_settings.connect(&"setting_changed", _on_setting_changed)
	_volumes.visible = _settings != null
	_no_volumes.visible = _settings == null
	_toggle_rows.visible = _settings != null
	_no_toggles.visible = _settings == null
	_dim.gui_input.connect(_on_dim_input)
	for key: StringName in [MUSIC_ACTION, SFX_ACTION]:
		var slider := _music if key == MUSIC_ACTION else _sfx
		slider.value_changed.connect(_on_volume_changed.bind(slider, key))
		slider.drag_finished.connect(_on_volume_drag_finished.bind(slider, key))
	for button: OfficePaperButton in _toggles.values():
		button.activated.connect(_on_toggle_activated)
		button.click_requested.connect(click_requested.emit)
	_back.activated.connect(_on_back_activated)
	_back.click_requested.connect(click_requested.emit)
	_link_focus(focus_chain())


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if visible and event.is_action_pressed(&"ui_cancel", false, true):
		get_viewport().set_input_as_handled()
		click_requested.emit()
		close()


## Focus starts on MUSIC, or on BACK without UserSettings.
func open() -> void:
	if visible:
		return
	visible = true
	_scroll.scroll_vertical = 0
	_apply_text_size()
	_refresh_values()
	focus_chain()[0].grab_focus()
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
	_music.end_drag()
	_sfx.end_drag()
	_kill_open_tween()
	visible = false
	closed.emit()


func is_open() -> bool:
	return visible


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		_kill_open_tween()


func set_large_text(enabled: bool) -> void:
	if enabled == _large_text:
		return
	_large_text = enabled
	if is_node_ready() and visible:
		_apply_text_size()


func set_input_device(device: OfficeControlHints.InputDevice) -> void:
	_hints.set_input_device(device)


## The rows the CONTROLS section lists, in OfficeControlHints' format.
func set_control_rows(rows: Array[Dictionary]) -> void:
	_hints.set_rows(rows)


## The focusable controls in focus order.
func focus_chain() -> Array[Control]:
	var chain: Array[Control] = []
	if _settings != null:
		chain.append_array([_music, _sfx])
		chain.append_array([_toggles[LARGE_TEXT_ACTION], _toggles[REDUCE_MOTION_ACTION]])
	chain.append(_back)
	return chain


## Null without UserSettings, like toggle.
func volume_slider(key: StringName) -> OfficeVolumeSlider:
	if _settings == null:
		return null
	return _music if key == MUSIC_ACTION else _sfx if key == SFX_ACTION else null


func toggle(key: StringName) -> OfficePaperButton:
	return null if _settings == null else _toggles.get(key, null)


func back_button() -> OfficePaperButton:
	return _back


func card_rect() -> Rect2:
	return Rect2(_holder.position - Vector2(0.0, _drop), _card.size)


## True when the content is taller than the card shows, which the layout budget rules out.
func is_scrolling() -> bool:
	return _content.get_combined_minimum_size().y > _scroll.size.y + 0.5


## "Larger text: on", "Reduce motion: off".
static func toggle_accessible_name(key: StringName, enabled: bool) -> String:
	return "%s: %s" % [TOGGLE_NAMES[key], "on" if enabled else "off"]


func _apply_text_size() -> void:
	var column_width := LARGE_TEXT_COLUMN_WIDTH if _large_text else COLUMN_WIDTH
	_card.custom_minimum_size.x = LARGE_TEXT_CARD_WIDTH if _large_text else CARD_WIDTH
	_left.custom_minimum_size.x = column_width
	_right.custom_minimum_size.x = column_width
	_music.set_large_text(_large_text)
	_sfx.set_large_text(_large_text)
	_hints.set_large_text(_large_text)
	OfficeUiStyle.apply_large_text(_content, _large_text)
	_layout_card()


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


## Sets the bus without saving, because UserSettings saves on every change.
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
	if _settings == null:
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
	var inset := 2.0 * CARD_PADDING
	var most := maxf(size.y - 2.0 * SCREEN_MARGIN - inset, 0.0)
	_scroll.custom_minimum_size.y = minf(_content.get_combined_minimum_size().y, most)
	var card_size := _card.get_combined_minimum_size()
	_card.size = card_size
	_holder.size = card_size
	_holder.position = ((size - card_size) * 0.5).round() + Vector2(0.0, _drop)
	_tape.position = Vector2((card_size.x - _tape.size.x) * 0.5, -_tape.size.y * 0.5)


## Left/Right stay put, except on a volume row, where the slider uses them.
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
