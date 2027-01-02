@tool
class_name OfficeSectionHeading
extends VBoxContainer

@export var heading := "HEADING":
	set(value):
		heading = value
		_refresh()
@export var coming_soon := false:
	set(value):
		coming_soon = value
		_refresh()

@onready var _label: OfficeLabel = $Row/Heading
@onready var _tag: PanelContainer = $Row/ComingSoon


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_label.text = heading
	_tag.visible = coming_soon
