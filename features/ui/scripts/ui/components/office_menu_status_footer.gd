class_name OfficeMenuStatusFooter
extends VBoxContainer

## The bottom of the menu rail: the status memo slip and the footer row (the WASD hint and
## the version). The slip stays hidden until the first message and never hides after that.
## Every message gives it a new-note border, 4 px of tape reaching 2 px past its edge, which
## stays until the player's next input.

const SLIP_TEXT_SIZE := 14
## The slip never grows past two lines; messages are written to fit.
const SLIP_MAX_LINES := 2
const SLIP_BORDER := 2
const NEW_NOTE_BORDER := 4
const NEW_NOTE_REACH := 2
const SLIP_RADIUS := 12
const SLIP_PADDING := Vector2(12.0, 10.0)
const SLIP_GAP := 12.0
const FLAP_SECONDS := 0.2
const FLAP_DEGREES := -4.0
const FOOTER_TEXT_SIZE := 14
const KEYCAP_TEXT_SIZE := 12
const KEYCAP_PADDING := Vector2(4.0, 1.0)
const KEYCAP_BORDER := 2
const KEYCAP_RADIUS := 6
const KEYCAP_GAP := 4
## Keycaps size to their letter but never shrink below this.
const KEYCAP_MIN_SIZE := Vector2(24.0, 24.0)
const HINT_GAP := 8
## The physical keys the Operations Manager walks with, in the order the hint shows them.
const WALK_KEYS: Array[Key] = [KEY_W, KEY_A, KEY_S, KEY_D]
## Stick pushes past this count as input; smaller ones are drift.
const AXIS_THRESHOLD := 0.5

@export var walk_hint_text := "Walk the office"

var _reduced_motion := false
var _new_note := false
var _note_frame := -1
var _slip_tween: Tween
var _slip: PanelContainer
var _slip_label: Label
var _slip_gap: Control
var _resting_style: StyleBoxFlat
var _new_note_style: StyleBoxFlat
var _hint: HBoxContainer
var _keycap_labels: Array[Label] = []
var _version_label: Label


func _ready() -> void:
	add_theme_constant_override(&"separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_slip()
	_build_footer_row()


func _input(event: InputEvent) -> void:
	if _new_note and Engine.get_process_frames() != _note_frame and is_new_input(event):
		_set_new_note(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and is_node_ready():
		refresh_keycaps()


## True for a fresh press or a real stick push: not releases, echoes, mouse motion or drift.
static func is_new_input(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.is_pressed() and not event.is_echo()
	if event is InputEventMouseButton or event is InputEventJoypadButton:
		return event.is_pressed()
	if event is InputEventJoypadMotion:
		return absf((event as InputEventJoypadMotion).axis_value) > AXIS_THRESHOLD
	return false


## The letters on the W, A, S and D keys of the current keyboard layout (Z Q S D on AZERTY).
static func keycap_letters() -> PackedStringArray:
	var letters := PackedStringArray()
	for key: Key in WALK_KEYS:
		var letter := OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key))
		letters.append(letter.to_upper() if not letter.is_empty() else OS.get_keycode_string(key))
	return letters


## Shows message with the new-note border, even if it is the same text again, and flaps the
## slip in unless motion is reduced.
func set_status(message: String) -> void:
	_slip_label.text = message
	_slip.visible = true
	_slip_gap.visible = true
	_note_frame = Engine.get_process_frames()
	_set_new_note(true)
	finish_motion()
	if _reduced_motion:
		return
	_slip.rotation = deg_to_rad(FLAP_DEGREES)
	_slip.modulate.a = 0.0
	_slip_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_slip_tween.set_parallel()
	_slip_tween.tween_property(_slip, "rotation", 0.0, FLAP_SECONDS)
	_slip_tween.tween_property(_slip, "modulate:a", 1.0, FLAP_SECONDS)


func status_text() -> String:
	return _slip_label.text


func is_status_visible() -> bool:
	return _slip.visible


func has_new_note() -> bool:
	return _new_note


## Snaps the slip to its resting place, for example when the exit memo opens over it.
func finish_motion() -> void:
	if _slip_tween != null and _slip_tween.is_valid():
		_slip_tween.kill()
	_slip_tween = null
	_slip.rotation = 0.0
	_slip.modulate.a = 1.0


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if enabled and is_node_ready():
		finish_motion()


func set_large_text(enabled: bool) -> void:
	if is_node_ready():
		OfficeUiStyle.apply_large_text(self, enabled)


## Hides the WASD hint while it keeps its size, so the footer row never changes height.
func set_walk_hint_visible(shown: bool) -> void:
	_hint.modulate.a = 1.0 if shown else 0.0


func is_walk_hint_visible() -> bool:
	return _hint.modulate.a > 0.0


## Relabels the keycaps from the keyboard layout, which may change while the game runs.
func refresh_keycaps() -> void:
	var letters := keycap_letters()
	for index: int in _keycap_labels.size():
		_keycap_labels[index].text = letters[index]


func _set_new_note(enabled: bool) -> void:
	_new_note = enabled
	_slip.add_theme_stylebox_override(&"panel", _new_note_style if enabled else _resting_style)


func _build_slip() -> void:
	_resting_style = _slip_style(OfficeUiStyle.PAPER_EDGE, SLIP_BORDER, 0)
	_new_note_style = _slip_style(OfficeUiStyle.TAPE, NEW_NOTE_BORDER, NEW_NOTE_REACH)
	_slip = PanelContainer.new()
	_slip.name = "StatusSlip"
	_slip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slip.visible = false
	_slip.add_theme_stylebox_override(&"panel", _resting_style)
	# The flap hangs from the top centre.
	_slip.resized.connect(func() -> void: _slip.pivot_offset = Vector2(_slip.size.x * 0.5, 0.0))
	add_child(_slip)
	_slip_label = OfficeUiStyle.make_label(
		"", OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, SLIP_TEXT_SIZE
	)
	_slip_label.name = "Status"
	_slip_label.max_lines_visible = SLIP_MAX_LINES
	_slip.add_child(_slip_label)
	_slip_gap = Control.new()
	_slip_gap.name = "SlipGap"
	_slip_gap.custom_minimum_size.y = SLIP_GAP
	_slip_gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slip_gap.visible = false
	add_child(_slip_gap)


func _build_footer_row() -> void:
	var row := HBoxContainer.new()
	row.name = "FooterRow"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override(&"separation", HINT_GAP)
	add_child(row)
	_hint = HBoxContainer.new()
	_hint.name = "WalkHint"
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.add_theme_constant_override(&"separation", HINT_GAP)
	row.add_child(_hint)
	var keycaps := HBoxContainer.new()
	keycaps.name = "Keycaps"
	keycaps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	keycaps.add_theme_constant_override(&"separation", KEYCAP_GAP)
	_hint.add_child(keycaps)
	var letters := keycap_letters()
	for index: int in WALK_KEYS.size():
		var keycap := _make_keycap(letters[index])
		# Named after the physical key, which stays the same when the layout relabels it.
		keycap.name = "Keycap%s" % OS.get_keycode_string(WALK_KEYS[index])
		keycaps.add_child(keycap)
	var walk_label := _footer_label(walk_hint_text)
	walk_label.name = "WalkLabel"
	walk_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.add_child(walk_label)
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	_version_label = _footer_label("v%s" % version if not version.is_empty() else "")
	_version_label.name = "Version"
	# Short and fixed; it keeps its own width rather than wrapping.
	_version_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(_version_label)


func _make_keycap(letter: String) -> PanelContainer:
	var keycap := PanelContainer.new()
	keycap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	keycap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	keycap.custom_minimum_size = KEYCAP_MIN_SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.KRAFT_LIGHT
	style.border_color = OfficeUiStyle.INK
	style.set_border_width_all(KEYCAP_BORDER)
	style.set_corner_radius_all(KEYCAP_RADIUS)
	style.content_margin_left = KEYCAP_PADDING.x + KEYCAP_BORDER
	style.content_margin_right = KEYCAP_PADDING.x + KEYCAP_BORDER
	style.content_margin_top = KEYCAP_PADDING.y + KEYCAP_BORDER
	style.content_margin_bottom = KEYCAP_PADDING.y + KEYCAP_BORDER
	keycap.add_theme_stylebox_override(&"panel", style)
	var label := OfficeUiStyle.make_label(
		letter, OfficeUiStyle.INK, OfficeUiStyle.BODY_FONT, KEYCAP_TEXT_SIZE, true
	)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	keycap.add_child(label)
	_keycap_labels.append(label)
	return keycap


func _footer_label(caption: String) -> Label:
	var label := OfficeUiStyle.make_label(
		caption, OfficeUiStyle.QUIET_TEXT, OfficeUiStyle.BODY_FONT, FOOTER_TEXT_SIZE
	)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_FILL
	return label


func _slip_style(border_color: Color, border_width: int, reach: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = OfficeUiStyle.CREAM
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_expand_margin_all(reach)
	style.set_corner_radius_all(SLIP_RADIUS + reach)
	style.shadow_color = OfficeUiStyle.SHADOW
	style.shadow_size = 2
	style.shadow_offset = Vector2(0, 3)
	# Fixed padding plus the resting border, so the text never moves with the border.
	style.content_margin_left = SLIP_PADDING.x + SLIP_BORDER
	style.content_margin_right = SLIP_PADDING.x + SLIP_BORDER
	style.content_margin_top = SLIP_PADDING.y + SLIP_BORDER
	style.content_margin_bottom = SLIP_PADDING.y + SLIP_BORDER
	return style
