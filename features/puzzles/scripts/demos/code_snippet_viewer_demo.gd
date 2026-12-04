extends Control

## Minimal host scene: simulates a challenge starting and opening its snippet.

@onready var _viewer: CodeSnippetViewer = $CodeSnippetViewer


func _ready() -> void:
	_viewer.open(SampleSnippet.create())
