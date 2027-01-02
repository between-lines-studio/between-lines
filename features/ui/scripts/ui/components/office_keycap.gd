@tool
class_name OfficeKeycap
extends PanelContainer

@export var key_style: StyleBoxFlat
## For joypad face buttons.
@export var round_style: StyleBoxFlat

@onready var _icon: OfficeIconView = $Icon
@onready var _letter: OfficeLabel = $Letter


## Takes a key in OfficeControlHints' row format. Call once the keycap is in the tree.
func show_key(key: Variant, large_text: bool) -> void:
	custom_minimum_size = Vector2.ONE * OfficeControlHints.keycap_min_side(large_text)
	var word := str(key)
	var is_physical := word.begins_with(OfficeControlHints.PHYSICAL_PREFIX)
	var is_icon := key is StringName and not is_physical
	var is_face := not key is StringName and word.begins_with("(") and word.ends_with(")")
	_icon.visible = is_icon
	_letter.visible = not is_icon
	add_theme_stylebox_override(&"panel", round_style if is_face else key_style)
	if is_icon:
		accessibility_name = OfficeControlHints.ICON_KEY_NAMES.get(key, word.capitalize())
		var side := float(OfficeUiStyle.text_size(_letter.base_size, large_text))
		_icon.icon_id = key
		_icon.line_width = maxf(2.0, side * 0.14)
		_icon.custom_minimum_size = Vector2(side, side)
		return
	if is_physical:
		word = OfficeControlHints.physical_key_label(
			word.trim_prefix(OfficeControlHints.PHYSICAL_PREFIX)
		)
	elif is_face:
		word = word.trim_prefix("(").trim_suffix(")")
	_letter.text = word
	OfficeUiStyle.apply_large_text(_letter, large_text)
