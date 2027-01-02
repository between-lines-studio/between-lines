@tool
class_name OfficeLabel
extends Label

enum Tone { INK, CREAM, KRAFT_DARK, HINT, QUIET }

const TONES: Dictionary[Tone, Color] = {
	Tone.INK: OfficeUiStyle.INK,
	Tone.CREAM: OfficeUiStyle.CREAM,
	Tone.KRAFT_DARK: OfficeUiStyle.KRAFT_DARK,
	Tone.HINT: OfficeUiStyle.HINT_TEXT,
	Tone.QUIET: OfficeUiStyle.QUIET_TEXT,
}

@export var tone := Tone.INK:
	set(value):
		tone = value
		_refresh_look()
@export var display_font := false:
	set(value):
		display_font = value
		_refresh_look()
## Size at standard text; large text scales it through OfficeUiStyle.
@export var base_size := 16:
	set(value):
		base_size = value
		_refresh_look()
@export var caps := false:
	set(value):
		caps = value
		_refresh_look()


func _ready() -> void:
	_apply_look()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	# Keeps the editor preview's overrides out of the saved scene.
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		_clear_look()
	elif what == NOTIFICATION_EDITOR_POST_SAVE:
		_apply_look()


func _refresh_look() -> void:
	if is_node_ready():
		_apply_look()


func _apply_look() -> void:
	add_theme_stylebox_override(&"normal", OfficeUiStyle.zero_margin())
	add_theme_color_override(&"font_color", TONES[tone])
	var font := OfficeUiStyle.DISPLAY_FONT if display_font else OfficeUiStyle.BODY_FONT
	OfficeUiStyle.style_text(self, font, base_size, caps)


func _clear_look() -> void:
	OfficeUiStyle.clear_text(self)
	remove_theme_stylebox_override(&"normal")
	remove_theme_color_override(&"font_color")
