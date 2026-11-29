# between-lines

A Godot 4.4+ project for code-comprehension challenges.

## Reusable component: `CodeSnippetViewer`

`res://components/code_snippet_viewer/code_snippet_viewer.tscn` displays a code
snippet as:

- read-only, monospace, syntax-highlighted code with line numbers and no
  wrapping;
- an outline panel listing every initial variable and control-flow structure,
  with nesting depth, conditions, line numbers, and short descriptions.

### Use it in a challenge

```gdscript
const CodeSnippetViewerScene = preload(
	"res://components/code_snippet_viewer/code_snippet_viewer.tscn"
)

func start_challenge(snippet: CodeSnippet) -> void:
	var viewer := CodeSnippetViewerScene.instantiate()
	add_child(viewer)
	viewer.open(snippet)  # renders the snippet and makes the viewer visible
```

Public API:

| Method | Purpose |
| --- | --- |
| `open(snippet: CodeSnippet)` | Set, render, and show the snippet. |
| `set_snippet(snippet: CodeSnippet)` | Replace the snippet without changing visibility. |
| `get_snippet() -> CodeSnippet` | Read the currently displayed snippet. |
| `clear()` | Empty the viewer for reuse. |

Signal: `snippet_opened(snippet: CodeSnippet)`.

### Data model

Create a `CodeSnippet` resource and fill in:

- `title`, `language`, and `code`;
- `initial_variables`: `CodeVariable` entries (`name`, `type_hint`,
  `initial_value`, `line`, `description`);
- `control_flow`: `ControlFlowNode` entries (`kind`, `condition`, `line`,
  `depth`, `description`).

`res://demos/sample_snippet.gd` builds a complete example and is also used by
the smoke test.

### Run the demo

Open the project in Godot 4.4+ and run the project (`F5`). The main scene is
`res://demos/code_snippet_viewer_demo.tscn`.

### Run the smoke test

```bash
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/test_code_snippet_viewer.gd
```

The first command generates the global class cache; omit it if you have already
opened the project in the editor. The test checks that the code is shown
read-only with line numbers and highlighting, that every declared variable and 
control-flow structure appears in the outline, and that `clear()` resets the component.
