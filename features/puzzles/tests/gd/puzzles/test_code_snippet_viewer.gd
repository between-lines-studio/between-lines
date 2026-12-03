extends SceneTree

## Headless smoke test for the CodeSnippetViewer component.
## Run after an editor import so global classes are registered:
##   godot --headless --path . --editor --quit
##   godot --headless --path . --script \
##     res://features/puzzles/tests/gd/puzzles/test_code_snippet_viewer.gd

var _ran := false


func _process(_delta: float) -> bool:
	if _ran:
		return false
	_ran = true
	_run_test()
	return false


func _run_test() -> void:
	var failures: Array[String] = []
	var ViewerScene := preload("res://features/puzzles/scenes/components/code_snippet_viewer.tscn")
	var viewer = ViewerScene.instantiate()
	root.add_child(viewer)

	var snippet: CodeSnippet = SampleSnippet.create()
	viewer.open(snippet)

	var code_display := _get_code_display(viewer)
	if code_display == null:
		failures.append("code display node is missing")
	else:
		if code_display.text != snippet.code:
			failures.append("code text does not match the snippet")
		if code_display.editable:
			failures.append("code display must be read-only")
		if not code_display.gutters_draw_line_numbers:
			failures.append("line numbers are disabled")
		if code_display.syntax_highlighter == null:
			failures.append("syntax highlighter is missing")

	var variables_list := _get_list(viewer, "VariablesList")
	var flow_list := _get_list(viewer, "ControlFlowList")
	if variables_list == null or flow_list == null:
		failures.append("outline list nodes are missing")
	else:
		if variables_list.get_child_count() != snippet.initial_variables.size():
			failures.append("variable outline count does not match metadata")
		if flow_list.get_child_count() != snippet.control_flow.size():
			failures.append("control-flow outline count does not match metadata")
		for variable in snippet.initial_variables:
			if not _outline_has(variables_list, variable.name):
				failures.append("variable missing from outline: " + variable.name)
		for node in snippet.control_flow:
			var token := node.condition if not node.condition.is_empty() else node.kind
			if not _outline_has(flow_list, token):
				failures.append("control-flow structure missing from outline: " + token)

	viewer.clear()
	if code_display != null and code_display.text != "":
		failures.append("clear() did not empty the code display")
	if variables_list != null and variables_list.get_child_count() != 0:
		failures.append("clear() did not empty the variable outline")
	if flow_list != null and flow_list.get_child_count() != 0:
		failures.append("clear() did not empty the control-flow outline")

	_finish(failures, "CodeSnippetViewer smoke test")


func _get_code_display(viewer: Node) -> CodeEdit:
	return viewer.get_node("Layout/CodePanel/CodeLayout/CodeDisplay") as CodeEdit


func _get_list(viewer: Node, leaf_name: String) -> VBoxContainer:
	var path := "Layout/OutlinePanel/OutlineLayout/OutlineScroll/OutlineContent/"
	if leaf_name == "VariablesList":
		path += "VariablesSection/VariablesList"
	else:
		path += "ControlFlowSection/ControlFlowList"
	return viewer.get_node(path) as VBoxContainer


func _outline_has(list: Node, token: String) -> bool:
	for child in list.get_children():
		var label := child as Label
		if label != null and label.text.contains(token):
			return true
	return false


func _finish(failures: Array[String], label: String) -> void:
	if failures.is_empty():
		print(label + ": PASS")
		quit(0)
		return
	for failure in failures:
		push_error(label + ": " + failure)
	print(label + ": FAIL (%d issue(s))" % failures.size())
	quit(1)
