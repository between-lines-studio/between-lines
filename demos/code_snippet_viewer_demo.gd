extends Control

## Task 1 demo host: simulates a challenge starting and opening its snippet.

@onready var _viewer: CodeSnippetViewer = $CodeSnippetViewer

func _ready() -> void:
	_viewer.open(SampleSnippet.create())
