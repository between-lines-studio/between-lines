extends "res://features/ui/scripts/ui/components/office_paper_button.gd"

const TaskSkin = preload("res://features/ui/scripts/ui/learning_task_skin.gd")

@export var task_variant: StringName = &"secondary"


func _ready() -> void:
	super._ready()
	TaskSkin.apply_button(self, task_variant)


func _animate_hover(_hovered: bool) -> void:
	pass


func _animate_press() -> void:
	pass
