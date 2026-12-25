@tool
class_name OfficeTag
extends PanelContainer

@export var caption := "NEW":
	set(value):
		caption = value
		_refresh()
@export var icon_id: StringName:
	set(value):
		icon_id = value
		_refresh()

var _large_text := false

@onready var _icon: OfficeIconView = $Row/Icon
@onready var _label: OfficeLabel = $Row/Caption


func _ready() -> void:
	_refresh()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_label.text = caption
	_icon.visible = not icon_id.is_empty()
	_icon.icon_id = icon_id
	_icon.custom_minimum_size = (
		Vector2.ONE * OfficeUiStyle.text_size(_label.base_size, _large_text)
	)
	OfficeUiStyle.apply_large_text(_label, _large_text)
