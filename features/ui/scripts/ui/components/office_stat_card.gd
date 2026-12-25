@tool
class_name OfficeStatCard
extends PanelContainer

@onready var _value: OfficeLabel = $Lines/Value
@onready var _caption: OfficeLabel = $Lines/Caption


func show_stat(value: String, caption: String) -> void:
	_value.text = value
	_caption.text = caption
