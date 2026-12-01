class_name FloorConfig
extends CodeSnippet

## One floor's configuration.
## Because this extends CodeSnippet, a FloorConfig already carries the code,
## initial variables, and control-flow structures shown by CodeSnippetViewer.

@export var floor_number: int = 1
@export var concept: FloorConcept
@export_multiline var learning_objective: String = ""
