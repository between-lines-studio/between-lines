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

const PHYSICAL_PREFIX := "physical:"
const H_SEPARATION := 10
const V_SEPARATION := 6
## Hint labels, keycap letters and keycap icons: 19 with large text.
const TEXT_SIZE := 16
## The version at the end of the last row.
const TRAILING_TEXT_SIZE := 14
## No vertical padding, so 16 / 19 px letters keep the keycaps at 28 / 32.
const KEYCAP_PADDING := Vector2(4.0, 0.0)
const KEYCAP_BORDER := 2
const KEYCAP_RADIUS := 6
const KEYCAP_GAP := 4
## Keycaps size to their content but never shrink below this (see keycap_min_side).
const KEYCAP_MIN_SIDE := 28
const LARGE_TEXT_KEYCAP_MIN_SIDE := 32
const LABEL_GAP := 8
## single_row: keys to their label, and the extra room after each label before the next keys.
const ROW_KEY_GAP := 8
const ROW_GAP := 20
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
## One horizontal row (the floor directory's hint band): every hint side by side, ROW_GAP
## apart, instead of two columns of keys and labels.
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
	var keys_holder := MarginContainer.new()
	keys_holder.name = "Keys%d" % index
	keys_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(keys_holder)
	var cluster := HBoxContainer.new()
	cluster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cluster.add_theme_constant_override(&"separation", KEYCAP_GAP)
	keys_holder.add_child(cluster)
	# A hidden row still builds its keyboard cluster, so the holder can keep its size.
	for key: Variant in joypad_keys if joypad and not hidden else keyboard_keys:
		cluster.add_child(_make_key(key))
	var label_cell := HBoxContainer.new()
	label_cell.name = "Text%d" % index
	label_cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_cell.add_theme_constant_override(&"separation", LABEL_GAP)
	if single_row:
		label_cell.size_flags_horizontal = Control.SIZE_FILL
	add_child(label_cell)
	var label := _make_label(str(row.get("label", "")), _label_color())
	label.name = "Label%d" % index
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label_cell.add_child(label)
	if single_row:
		label.size_flags_horizontal = Control.SIZE_FILL
		if not last:
			var spacer := Control.new()
			spacer.name = "RowGap%d" % index
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			spacer.custom_minimum_size.x = ROW_GAP - LABEL_GAP - ROW_KEY_GAP
			label_cell.add_child(spacer)
	if last and not _trailing_text.is_empty():
		var trailing := _make_label(_trailing_text, _trailing_color(), TRAILING_TEXT_SIZE)
		trailing.name = "Trailing"
		trailing.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		# Fills the cell too, so it stays right-aligned when the label beside it hides.
		trailing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label_cell.add_child(trailing)
	if hidden:
		keys_holder.custom_minimum_size = keys_holder.get_combined_minimum_size()
		label_cell.custom_minimum_size.y = keys_holder.custom_minimum_size.y
		cluster.visible = false
		label.visible = false


func _make_key(key: Variant) -> Control:
	var min_side := float(keycap_min_side(_large_text))
	if key is StringName and String(key).begins_with(PHYSICAL_PREFIX):
		var letter := physical_key_label(String(key).trim_prefix(PHYSICAL_PREFIX))
		var physical := _keycap(min_side, false)
		physical.name = "Key%s" % String(key).trim_prefix(PHYSICAL_PREFIX)
		physical.add_child(_key_label(letter))
		return physical
	if key is StringName:
		var icon_cap := _keycap(min_side, false)
		icon_cap.accessibility_name = ICON_KEY_NAMES.get(key, String(key).capitalize())
		var side := float(OfficeUiStyle.text_size(TEXT_SIZE, _large_text))
		var icon := OfficeIconView.create(key, side, maxf(2.0, side * 0.14))
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_cap.add_child(icon)
		return icon_cap
	var word := str(key)
	if word.begins_with("(") and word.ends_with(")"):
		var face := _keycap(min_side, true)
		face.add_child(_key_label(word.trim_prefix("(").trim_suffix(")")))
		return face
	var keycap := _keycap(min_side, false)
	keycap.add_child(_key_label(word))
	return keycap


## kraft_light with a 2 px ink border; round for a joypad face button.
func _keycap(min_side: float, round_button: bool) -> PanelContainer:
	var keycap := PanelContainer.new()
	keycap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	keycap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	keycap.custom_minimum_size = Vector2(min_side, min_side)
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.KRAFT_LIGHT
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(KEYCAP_BORDER)
	style.set_corner_radius_all(roundi(min_side * 0.5) if round_button else KEYCAP_RADIUS)
	style.anti_aliasing = true
	style.content_margin_left = KEYCAP_PADDING.x + KEYCAP_BORDER
	style.content_margin_right = KEYCAP_PADDING.x + KEYCAP_BORDER
	style.content_margin_top = KEYCAP_PADDING.y + KEYCAP_BORDER
	style.content_margin_bottom = KEYCAP_PADDING.y + KEYCAP_BORDER
	keycap.add_theme_stylebox_override(&"panel", style)
	return keycap


func _key_label(text: String) -> Label:
	var label := OfficeUiStyle.make_label(
		text, OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, TEXT_SIZE, true
	)
	OfficeUiStyle.apply_large_text(label, _large_text)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


func _make_label(text: String, color: Color, text_size: int = TEXT_SIZE) -> Label:
	var label := OfficeUiStyle.make_label(text, color, OfficeUiStyle.BODY_FONT, text_size)
	OfficeUiStyle.apply_large_text(label, _large_text)
	# Short and fixed; a wrapping label in a grid has no width to wrap to.
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_FILL
	return label


func _label_color() -> Color:
	return OfficeUiStyle.HINT_TEXT if surface == Surface.SIDEBAR else OfficeUiStyle.INK


func _trailing_color() -> Color:
	return OfficeUiStyle.QUIET_TEXT if surface == Surface.SIDEBAR else OfficeUiStyle.KRAFT_DARK
