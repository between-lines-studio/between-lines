class_name FloorConcept
extends Resource

## A programming concept that a floor can teach.
## Groupmates create one of these in the Inspector and assign it to a FloorConfig.

@export var id: StringName = &""
@export var title: String = ""
@export_multiline var description: String = ""
@export var target_structures: Array[String] = []
@export var difficulty: int = 1
