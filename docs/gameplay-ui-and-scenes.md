# Gameplay UI and Scene Overview

This document describes the standalone gameplay UI preview and current scene node trees. The preview reuses the existing puzzle floor panel; its play area is a placeholder and does not represent a playable 3D room.

## UI design

- Keep the screen simple: a compact title/progress bar, the existing lesson and code panel, a spacious room-preview placeholder, and a small footer for status, hint, and run controls.
- Use a warm, dark panel palette with readable light text and a single gold accent for progress.
- Previous/Next navigate the existing floor catalog. Hint displays a short tracing reminder. Run reports that gameplay execution is not connected in this preview.
- The screen is the project launch scene so F5 opens the UI preview. The former floor runner remains available as a separate demo scene.

## Scene index

| Scene | Purpose |
| --- | --- |
| `features/puzzles/scenes/demos/puzzle_scene_ui_demo.tscn` | Standalone puzzle UI preview with floor navigation and placeholder play area. |
| `features/puzzles/scenes/demos/floor_runner_demo.tscn` | Existing floor catalog/navigation demo. |
| `features/puzzles/scenes/demos/code_snippet_viewer_demo.tscn` | Existing isolated code viewer demo. |
| `features/puzzles/scenes/floors/floor.tscn` | Reusable floor header and code snippet panel. |
| `features/puzzles/scenes/components/code_snippet_viewer.tscn` | Reusable read-only code and structure viewer. |

## Node trees

### Puzzle UI preview

```text
PuzzleGameplayUIDemo (Control) [puzzle_scene_ui_demo.gd]
|- Background (ColorRect)
`- SafeMargin (MarginContainer)
   `- Layout (VBoxContainer)
      |- Header (PanelContainer)
      |  `- HeaderContent (HBoxContainer)
      |     |- GameTitle (Label)
      |     |- FloorProgress (Label)
      |     |- PreviousButton (Button)
      |     `- NextButton (Button)
      |- Workspace (HBoxContainer)
      |  |- LessonPanel (FloorPanel instance)
      |  `- PlayArea (PanelContainer)
      |     `- PlayLayout (VBoxContainer)
      |        |- PlayTitle (Label)
      |        `- Placeholder (PanelContainer)
      |           `- PlaceholderLayout (VBoxContainer)
      |              |- PlaceholderTitle (Label)
      |              `- PlaceholderNote (Label)
      `- Footer (PanelContainer)
         `- FooterContent (HBoxContainer)
            |- StatusLabel (Label)
            |- HintButton (Button)
            `- RunButton (Button)
```

### Existing floor runner demo

```text
FloorRunnerDemo (Control) [floor_runner_demo.gd]
`- Layout (VBoxContainer)
   `- TopBar (HBoxContainer)
      |- StatusLabel (Label)
      |- NextButton (Button)
      `- FloorButtons (HBoxContainer; generated buttons)
   `- FloorPanel (FloorPanel instance)
```

### Existing code viewer demo

```text
Demo (Control) [code_snippet_viewer_demo.gd]
`- CodeSnippetViewer (CodeSnippetViewer instance)
```

### Reusable floor scene

```text
FloorPanel (PanelContainer) [floor.gd]
`- Layout (VBoxContainer)
   |- Header (VBoxContainer)
   |  |- FloorLabel (Label)
   |  |- ConceptLabel (Label)
   |  `- ObjectiveLabel (Label)
   `- CodeSnippetViewer (CodeSnippetViewer instance)
```

### Reusable code viewer scene

```text
CodeSnippetViewer (PanelContainer) [code_snippet_viewer.gd]
`- Layout (HBoxContainer)
   |- CodePanel (PanelContainer)
   |  `- CodeLayout (VBoxContainer)
   |     |- Header (HBoxContainer)
   |     |  |- TitleLabel (Label)
   |     |  `- LanguageLabel (Label)
   |     `- CodeDisplay (CodeEdit)
   `- OutlinePanel (PanelContainer)
      `- OutlineLayout (VBoxContainer)
         |- OutlineTitle (Label)
         `- OutlineScroll (ScrollContainer)
            `- OutlineContent (VBoxContainer)
               |- VariablesSection (VBoxContainer)
               |  |- VariablesTitle (Label)
               |  `- VariablesList (VBoxContainer; generated entries)
               `- ControlFlowSection (VBoxContainer)
                  |- ControlFlowTitle (Label)
                  `- ControlFlowList (VBoxContainer; generated entries)
```