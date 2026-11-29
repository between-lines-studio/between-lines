class_name CodeSnippet
extends Resource

## Data contract consumed by CodeSnippetViewer.

@export var title: String = "Untitled snippet"
@export var language: String = "gdscript"
@export_multiline var code: String = ""
@export var initial_variables: Array[CodeVariable] = []
@export var control_flow: Array[ControlFlowNode] = []
