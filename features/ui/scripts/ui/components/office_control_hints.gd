@tool
class_name OfficeControlHints
extends GridContainer

## Control hints in two columns: key clusters on the left, what they do on the right. The
## owner passes the rows; the hints follow the last input device. A row without joypad keys
## hides its cluster and label on a joypad with visible = false inside holders that keep
## their size, so nothing jumps and a screen reader never reads a hint the player can't see.
## The last row can carry trailing text, such as the version, which always shows.
##
## A row is {keys: Array, joypad_keys: Array, label: String}. Each key is one of:
## - an OfficeIcons name as a StringName (&"arrow_up", &"mouse", &"dpad"): an icon keycap;
## - a StringName PHYSICAL_PREFIX + key name (&"physical:W"): the letter on that physical
##   key in the current layout, so AZERTY shows Z for W;
## - a String in brackets ("(A)"): a round joypad face button;
## - any other String ("ENTER"): a keycap with that word.

enum InputDevice { NONE, KEYBOARD_MOUSE, JOYPAD }
## On the dark rail the labels are HINT_TEXT; on a paper memo they are ink.
enum Surface { SIDEBAR, PAPER }

const KEYCAP_SCENE := preload("res://features/ui/scenes/ui/components/office_keycap.tscn")
const KEYS_SCENE := preload("res://features/ui/scenes/ui/components/office_hint_keys.tscn")
const TEXT_SCENE := preload("res://features/ui/scenes/ui/components/office_hint_text.tscn")
const PHYSICAL_PREFIX := "physical:"
## Stick pushes past this count as joypad use; smaller ones are drift.
const AXIS_THRESHOLD := 0.5
const H_SEPARATION := 10
const V_SEPARATION := 6
## Keycaps size to their content but never shrink below this (see keycap_min_side).
const KEYCAP_MIN_SIDE := 28
const LARGE_TEXT_KEYCAP_MIN_SIDE := 32
const ROW_KEY_GAP := 8
## The physical keys the Operations Manager walks with, in the order the hint shows them.
const WALK_KEYS: Array[StringName] = [&"physical:W", &"physical:A", &"physical:S", &"physical:D"]
## What a screen reader calls each icon keycap.
const ICON_KEY_NAMES: Dictionary[StringName, String] = {
	OfficeIcons.ARROW_UP: "Up arrow",
	OfficeIcons.ARROW_DOWN: "Down arrow",
	OfficeIcons.BACK: "Left arrow",
	OfficeIcons.FORWARD: "Right arrow",
	OfficeIcons.MOUSE: "Mouse",
	OfficeIcons.DPAD: "D-pad",
}

## The input device the player last used in any menu this session (main menu, floor directory),
## so a screen that opens shows the right hints and skip text before the first press.
static var last_device := InputDevice.KEYBOARD_MOUSE

@export var surface := Surface.SIDEBAR
## Every hint side by side in one row, instead of two columns of keys and labels.
@export var single_row := false

var _rows: Array[Dictionary] = []
var _device := InputDevice.KEYBOARD_MOUSE
var _large_text := false
var _trailing_text := ""


func _ready() -> void:
	columns = 2
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override(&"h_separation", H_SEPARATION)
	add_theme_constant_override(&"v_separation", V_SEPARATION)
	if Engine.is_editor_hint() and _rows.is_empty():
		_rows = menu_rows()
	_rebuild()


func _notification(what: int) -> void:
	# The keyboard layout may change while the game runs; relabel the physical keys. Deferred:
	# the tree is busy sending this notification, so adding or removing children now fails.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():
		_rebuild.call_deferred()


## The rows the main menu footer shows (main_menu_rework.md, Footer).
static func menu_rows() -> Array[Dictionary]:
	return [
		{
			"keys":
			[OfficeIcons.ARROW_UP, OfficeIcons.ARROW_DOWN, OfficeIcons.BACK, OfficeIcons.FORWARD],
			"joypad_keys": [OfficeIcons.DPAD],
			"label": "Navigate",
		},
		{"keys": [OfficeIcons.MOUSE, "ENTER"], "joypad_keys": ["(A)"], "label": "Select"},
		{"keys": ["ESC"], "joypad_keys": ["(B)"], "label": "Back"},
		{"keys": WALK_KEYS.duplicate(), "joypad_keys": [], "label": "Walk"},
	]


## The settings memo's CONTROLS rows for the main menu.
static func settings_rows() -> Array[Dictionary]:
	var rows := menu_rows()
	var labels := ["Move and adjust", "Select", "Back", "Walk the office"]
	for index: int in rows.size():
		rows[index]["label"] = labels[index]
	return rows


## The device the player is using, or NONE for releases and stick drift.
static func device_of(event: InputEvent) -> InputDevice:
	if event is InputEventJoypadButton:
		return InputDevice.JOYPAD if event.is_pressed() else InputDevice.NONE
	if event is InputEventJoypadMotion:
		var push := absf((event as InputEventJoypadMotion).axis_value)
		return InputDevice.JOYPAD if push > AXIS_THRESHOLD else InputDevice.NONE
	if event is InputEventMouseMotion:
		return InputDevice.KEYBOARD_MOUSE
	if event is InputEventKey or event is InputEventMouseButton:
		return InputDevice.KEYBOARD_MOUSE if event.is_pressed() else InputDevice.NONE
	return InputDevice.NONE


## The letter on a physical key in the current keyboard layout (Z for W on AZERTY).
static func physical_key_label(key_name: String) -> String:
	# The headless display server (tests, CI) has no keyboard layout to ask.
	if DisplayServer.get_name() == "headless":
		return key_name.to_upper()
	var keycode := OS.find_keycode_from_string(key_name)
	var label := OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(keycode))
	return label.to_upper() if not label.is_empty() else key_name.to_upper()


## The smallest keycap or joypad button side: 28, or 32 with large text. Set directly, because
## text_size leaves sizes above LARGE_TEXT_LIMIT unscaled.
static func keycap_min_side(large_text: bool) -> int:
	return LARGE_TEXT_KEYCAP_MIN_SIDE if large_text else KEYCAP_MIN_SIDE


func set_rows(rows: Array[Dictionary]) -> void:
	_rows = rows.duplicate(true)
	if is_node_ready():
		_rebuild()


## NONE keeps the current device.
func set_input_device(device: InputDevice) -> void:
	if device == InputDevice.NONE or device == _device:
		return
	_device = device
	if is_node_ready():
		_rebuild()


func input_device() -> InputDevice:
	return _device


func set_large_text(enabled: bool) -> void:
	if enabled == _large_text:
		return
	_large_text = enabled
	if is_node_ready():
		_rebuild()


## Text right-aligned in the last row, shown with either device.
func set_trailing_text(text: String) -> void:
	_trailing_text = text
	if is_node_ready():
		_rebuild()


## The labels shown, in row order; hidden ones are left out.
func visible_labels() -> PackedStringArray:
	var labels := PackedStringArray()
	for label: Node in find_children("Label*", "Label", true, false):
		if (label as Label).is_visible_in_tree():
			labels.append((label as Label).text)
	return labels


func _rebuild() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	if single_row:
		columns = maxi(1, _rows.size() * 2)
		add_theme_constant_override(&"h_separation", ROW_KEY_GAP)
	for index: int in _rows.size():
		_add_row(index, _rows[index], index == _rows.size() - 1)


func _add_row(index: int, row: Dictionary, last: bool) -> void:
	var joypad_keys: Array = row.get("joypad_keys", [])
	var keyboard_keys: Array = row.get("keys", [])
	var joypad := _device == InputDevice.JOYPAD
	var hidden := joypad and joypad_keys.is_empty()
	var keys: MarginContainer = KEYS_SCENE.instantiate()
	keys.name = "Keys%d" % index
	add_child(keys)
	var cluster: HBoxContainer = keys.get_node(^"Cluster")
	# A hidden row still builds its keyboard cluster, so the holder can keep its size.
	for key: Variant in joypad_keys if joypad and not hidden else keyboard_keys:
		var keycap: OfficeKeycap = KEYCAP_SCENE.instantiate()
		cluster.add_child(keycap)
		keycap.show_key(key, _large_text)
	var text: HBoxContainer = TEXT_SCENE.instantiate()
	text.name = "Text%d" % index
	add_child(text)
	var on_sidebar := surface == Surface.SIDEBAR
	var label: OfficeLabel = text.get_node(^"Label")
	label.text = str(row.get("label", ""))
	label.tone = OfficeLabel.Tone.HINT if on_sidebar else OfficeLabel.Tone.INK
	if single_row:
		text.size_flags_horizontal = Control.SIZE_FILL
		label.size_flags_horizontal = Control.SIZE_FILL
		(text.get_node(^"RowGap") as Control).visible = not last
	var trailing: OfficeLabel = text.get_node(^"Trailing")
	trailing.text = _trailing_text
	trailing.visible = last and not _trailing_text.is_empty()
	trailing.tone = OfficeLabel.Tone.QUIET if on_sidebar else OfficeLabel.Tone.KRAFT_DARK
	OfficeUiStyle.apply_large_text(text, _large_text)
	if hidden:
		keys.custom_minimum_size = keys.get_combined_minimum_size()
		text.custom_minimum_size.y = keys.custom_minimum_size.y
		cluster.visible = false
		label.visible = false
