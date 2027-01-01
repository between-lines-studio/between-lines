extends "res://features/ui/scripts/ui/previews/office_memo_preview.gd"
## F6 starts on Explain. F2 opens the original office selectors and closes them to resume.

const Catalog = preload("res://features/learning/resources/line_explanations.tres")

## Floors without an Explain challenge advance to the next one.
@export_range(1, Loader.FLOOR_COUNT) var start_floor := 1

var _question: Dictionary = {}
var _return_focus: Control

@onready var _snippet := _hud.get_node("%Snippet")
@onready var _scroll := _snippet.get_node("Content/Scroll") as ScrollContainer
@onready var _rows := _scroll.get_node("Lines") as VBoxContainer


func _ready() -> void:
	super._ready()
	$ExplainArea.anchor_left = _hud.anchor_right
	$ExplainArea.offset_top = _hud.get_node("Margin").get_theme_constant("margin_top")
	%ExplanationCard.continued.connect(_continue)
	$Dock.visibility_changed.connect(_on_dock_visibility_changed)
	_phase.item_selected.connect(_on_phase_selected)
	_hud.language_changed.connect(_sync_question.unbind(1))
	# Wrapping must not toggle the scrollbar and repeatedly change the listing width.
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	_snippet.item_rect_changed.connect(_fit_listing, CONNECT_DEFERRED)
	_rows.resized.connect(_fit_listing)
	$HUD/Margin/Scroll.resized.connect(_fit_listing, CONNECT_DEFERRED)
	_scroll.get_v_scroll_bar().changed.connect(_reveal_line, CONNECT_DEFERRED)
	_advance((start_floor - 1) * Loader.CHALLENGES_PER_FLOOR)


func show_level(level: int) -> bool:
	var data := Loader.load_level(level, _hud.language_id)
	var question := Catalog.for_challenge(data)
	if question.is_empty():
		_hud.clear_challenge()
		_present({})
		return false
	# Use the original refresh path so Continue and the F2 selectors agree.
	_floor.select(data.floor_id - 1)
	_challenge.select(data.challenge_id - 1)
	_refresh(0)
	_phase.select(_hud.phases.find("EXPLAIN"))
	_hud.set_phase("EXPLAIN")
	_present(question)
	return true


func _on_phase_selected(_index: int) -> void:
	if _hud.phase == "EXPLAIN":
		$Dock.hide()


func _on_dock_visibility_changed() -> void:
	if $Dock.visible:
		_return_focus = get_viewport().gui_get_focus_owner()
		$ExplainArea.hide()
		return
	$ExplainArea.show()
	_sync_question()
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	_return_focus = null


func _sync_question() -> void:
	if $Dock.visible:
		return
	if _hud.phase != "EXPLAIN":
		_present({})
		return
	var data := Loader.load_challenge(_hud.floor_id, _hud.challenge_id, _hud.language_id)
	_present(Catalog.for_challenge(data))


func _present(question: Dictionary) -> void:
	if not question.is_empty():
		_hud.highlight_line(question.line)
		_line.select(question.line - 1)
		_fit_listing.call_deferred()
	# Inspecting the current question in F2 should preserve answers and feedback.
	if question != _question:
		_question = question
		%ExplanationCard.present(question)


func _continue(response: Dictionary) -> void:
	_advance(response.level_id)


func _advance(after_level: int) -> void:
	for offset in Loader.LEVEL_COUNT:
		var level := (after_level + offset) % Loader.LEVEL_COUNT + 1
		if Catalog.questions.has(level) and show_level(level):
			return
	push_error("No Explain challenges available")


## Constrain only this preview's instance so the header and target line both stay visible.
func _fit_listing() -> void:
	if _hud.phase != "EXPLAIN":
		return
	var chrome: float = _snippet.get_theme_stylebox("panel").get_minimum_size().y
	chrome += _snippet.get_node("Content/Tabs").get_combined_minimum_size().y
	chrome += _snippet.get_node("Content").get_theme_constant("separation")
	var space: float = $HUD/Margin/Scroll.size.y - _snippet.position.y - chrome
	var limit := minf(get_viewport_rect().size.y * 0.38, maxf(80.0, space))
	_scroll.custom_minimum_size.y = minf(_rows.size.y, limit)


func _reveal_line() -> void:
	var line: int = _snippet.active_line
	if line > 0 and line <= _rows.get_child_count():
		_scroll.ensure_control_visible(_rows.get_child(line - 1))
