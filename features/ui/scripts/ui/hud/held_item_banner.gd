@tool
class_name HeldItemBanner
extends PanelContainer

## Top-right HUD banner showing the item currently held by the player.

@export var item_label: String = "None":
	set(value):
		item_label = value if not value.is_empty() else "None"
		_refresh_text()

@onready var _label: Label = %Label


func _ready() -> void:
	_refresh_text()


func set_held_item(next_label: String) -> void:
	item_label = next_label


func _refresh_text() -> void:
	if _label != null:
		_label.text = "Current item in hand: %s" % item_label
