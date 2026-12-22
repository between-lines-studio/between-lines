extends Control

const MAIN_MENU_SCENE := "res://features/ui/scenes/ui/menus/main_menu.tscn"
const LOGO_SOURCE_SIZE := Vector2(577.0, 513.0)
const FADE_IN_SECONDS := 0.8
const HOLD_SECONDS := 1.4
const FADE_OUT_SECONDS := 0.7

@onready var _logo: TextureRect = $DeveloperLogo
@onready var _brand_name: Label = $DeveloperLogo/BrandName
@onready var _studio_name: Label = $DeveloperLogo/StudioName


func _ready() -> void:
	resized.connect(_layout_logo)
	_layout_logo()
	_logo.modulate.a = 0.0
	_play_splash()


func _layout_logo() -> void:
	if _logo == null:
		return
	var scale_factor := minf(size.x * 0.8 / LOGO_SOURCE_SIZE.x, size.y * 0.92 / LOGO_SOURCE_SIZE.y)
	_logo.size = LOGO_SOURCE_SIZE * scale_factor
	_logo.position = (size - _logo.size) * 0.5
	_brand_name.position = Vector2(249.0, 121.0) * scale_factor
	_brand_name.size = Vector2(145.0, 64.0) * scale_factor
	_brand_name.add_theme_font_size_override(&"font_size", roundi(23.0 * scale_factor))
	_studio_name.position = Vector2(249.0, 232.0) * scale_factor
	_studio_name.size = Vector2(170.0, 32.0) * scale_factor
	_studio_name.add_theme_font_size_override(&"font_size", roundi(16.0 * scale_factor))
	_studio_name.add_theme_constant_override(&"character_spacing", roundi(5.0 * scale_factor))


func _play_splash() -> void:
	var transition := create_tween()
	var fade_in := transition.tween_property(_logo, "modulate:a", 1.0, FADE_IN_SECONDS)
	fade_in.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	transition.tween_interval(HOLD_SECONDS)
	var fade_out := transition.tween_property(_logo, "modulate:a", 0.0, FADE_OUT_SECONDS)
	fade_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	transition.tween_callback(_open_main_menu)


func _open_main_menu() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
