class_name CodeVariable
extends Resource

## Describes one variable that exists when a challenge snippet opens.

@export var name: String = ""
@export var type_hint: String = ""
@export var initial_value: String = ""
@export var line: int = 0
@export_multiline var description: String = ""
