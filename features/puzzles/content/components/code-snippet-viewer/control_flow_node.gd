class_name ControlFlowNode
extends Resource

## Describes one control-flow structure in a challenge snippet.

@export var kind: String = "if"
@export var condition: String = ""
@export var line: int = 0
@export var depth: int = 0
@export_multiline var description: String = ""
