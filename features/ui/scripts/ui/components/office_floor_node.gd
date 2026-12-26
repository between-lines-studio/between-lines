class_name OfficeFloorNode
extends Control

## One stop on the floor directory (level_map.md, "Floor node anatomy and states"): the START
## hub (floor_number 0), a floor (request_index 0) or one of its requests C1-C4. Its look is
## its scene (office_map_hub.tscn, office_floor_node.tscn, office_request_node.tscn) styled by
## level_map_theme.tres; this script only swaps the state's disc, badge and number style, and
## shows the focus ring, the focus tag, the NEXT UP flag and the hover lift. Every state
## differs by disc pattern, badge glyph and word, never by colour alone.

enum Progress { LOCKED, OPEN, NEXT_UP, APPROVED, NOT_READY }

const NBSP := "\u00a0"
const STATE_WORDS: Array[String] = [
	"LOCKED", "OPEN", "NEXT" + NBSP + "UP", "APPROVED", "NOT" + NBSP + "READY"
]
const HOVER_LIFT := 2.0
const PRESS_SINK := 2.0

## 0 for the START hub.
@export var floor_number := 0
## 1-4 for C1-C4; 0 for a floor or the hub.
@export var request_index := 0
## The last floor of its chapter: larger, with a second paper_edge ring.
@export var chapter_end := false
## Lifts on hover when its state can be entered (the hub never does).
@export var lifts := true
## The side its focus tag and NEXT UP flag hang on, away from its requests; for a request,
## along its ray from its floor, where its done badge sits too.
@export var away := Vector2.RIGHT
## Per Progress: the disc texture, the badge texture (null: none) and the number's theme
## variation.
@export var discs: Array[Texture2D] = []
@export var badges: Array[Texture2D] = []
@export var number_styles: Array[StringName] = []

var state := Progress.LOCKED
var _hovered := false
var _pressed := false
var _overview := false
var _tag_shown := false

@onready var _body: Control = $Body
@onready var _ring: CanvasItem = $Body/FocusRing
@onready var _shadow: CanvasItem = get_node_or_null(^"Shadow")
@onready var _disc: TextureRect = get_node_or_null(^"Body/Disc")
@onready var _badge: TextureRect = get_node_or_null(^"Body/Badge")
@onready var _number: Label = get_node_or_null(^"Body/Number")
@onready var _segments: CanvasItem = get_node_or_null(^"Body/Segments")
@onready var _flag: Control = get_node_or_null(^"Flag")
@onready var _tag: Control = get_node_or_null(^"Tag")
@onready var _plate: CanvasItem = get_node_or_null(^"Body/Plate")


func _ready() -> void:
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(refresh_focus_ring)
	focus_exited.connect(refresh_focus_ring)
	if _number != null:
		_number.text = "C%d" % request_index if request_index > 0 else "%02d" % floor_number
	if chapter_end:
		# The second ring sits 6 px out, so the focus ring moves out with it.
		get_node(^"Body/EndRing").visible = true
		var ring := _ring as Control
		ring.offset_left -= 6.0
		ring.offset_top -= 6.0
		ring.offset_right += 6.0
		ring.offset_bottom += 6.0
	var reach := size.x * 0.5 + (6.0 if chapter_end else 0.0)
	if _tag != null:
		_set_tag_text()
		_hang(_tag, reach + 12.0)
	if _flag != null:
		_hang(_flag, reach + 6.0)
	if request_index > 0 and _badge != null:
		var at := Vector2(0.5, 0.5) + away * 0.5
		_badge.anchor_left = at.x
		_badge.anchor_right = at.x
		_badge.anchor_top = at.y
		_badge.anchor_bottom = at.y
	set_state(state)


## The target this node stands for: (0, 0) START, (n, 0) a floor, (n, 1-4) a request.
func target() -> Vector2i:
	return Vector2i(floor_number, request_index)


func is_floor() -> bool:
	return floor_number > 0 and request_index == 0


func set_state(new_state: Progress) -> void:
	state = new_state
	if _disc != null and state < discs.size():
		_disc.texture = discs[state]
	if _badge != null:
		_badge.texture = badges[state] if state < badges.size() else null
	if _number != null and state < number_styles.size():
		_number.theme_type_variation = number_styles[state]
	if _tag != null:
		(get_node(^"Tag/Lines/Title/Word") as Label).text = STATE_WORDS[state]
	if floor_number > 0:
		accessibility_name = accessible_name(floor_number, request_index, state)
	_refresh()


## Overview: floors grow by factor (so they stay readable at the overview zoom) and show one
## rim segment per request in place of the hidden request nodes.
func set_overview(on: bool, factor: float) -> void:
	_overview = on
	scale = Vector2.ONE * (factor if on else 1.0)
	_refresh()


## The focus tag beside this node: shown for the focused or hovered node only.
func show_tag(shown: bool) -> void:
	_tag_shown = shown
	_refresh()


## Refused floors (locked, not ready) don't lift on hover: nothing suggests they will open.
func can_lift() -> bool:
	return lifts and state != Progress.LOCKED and state != Progress.NOT_READY


func set_pressed_look(pressed: bool) -> void:
	_pressed = pressed and can_lift()
	_refresh()


## Shows the ring after the focus-visible state changes (OfficeUiStyle.FOCUS_RING_GROUP).
func refresh_focus_ring() -> void:
	if is_node_ready():
		_ring.visible = OfficeUiStyle.draws_focus_ring(self, _pressed)


## "Floor 4, Supply Counter. Next up." / "Floor 4, request C1, Guided. Locked."
static func accessible_name(number: int, index: int, progress: Progress) -> String:
	if index == 0:
		return (
			"Floor %d, %s. %s."
			% [number, FloorDirectory.title_for(number), state_sentence(progress)]
		)
	return (
		"Floor %d, request C%d, %s. %s."
		% [number, index, OfficeFloorCard.request_kind(number, index), state_sentence(progress)]
	)


## The state word in sentence case, as screen readers hear it.
static func state_sentence(progress: Progress) -> String:
	var word := STATE_WORDS[progress].replace(NBSP, " ").to_lower()
	return word.left(1).to_upper() + word.substr(1)


func _has_point(point: Vector2) -> bool:
	if floor_number == 0:
		return Rect2(Vector2.ZERO, size).has_point(point)
	return point.distance_to(size * 0.5) <= size.x * 0.5 + 2.0


func _set_hovered(hovered: bool) -> void:
	_hovered = hovered
	if not hovered:
		_pressed = false
	_refresh()


func _set_tag_text() -> void:
	var title := "%02d %s · " % [floor_number, FloorDirectory.title_for(floor_number)]
	if request_index > 0:
		title = (
			"C%d %s · " % [request_index, OfficeFloorCard.request_kind(floor_number, request_index)]
		)
	(get_node(^"Tag/Lines/Title/Text") as Label).text = title
	var extra := get_node(^"Tag/Lines/Extra") as Label
	extra.text = "End of Chapter %d" % FloorDirectory.chapter_for(floor_number)
	extra.visible = chapter_end


## Hangs item reach px from the centre towards away: its near edge (or its middle, on an
## axis away barely points along) sits there, and it grows outwards to fit its text.
func _hang(item: Control, reach: float) -> void:
	var point := size * 0.5 + away * reach
	item.offset_left = point.x
	item.offset_right = point.x
	item.offset_top = point.y
	item.offset_bottom = point.y
	item.grow_horizontal = _grow(away.x)
	item.grow_vertical = _grow(away.y)


static func _grow(along: float) -> Control.GrowDirection:
	if along > 0.35:
		return Control.GROW_DIRECTION_END
	if along < -0.35:
		return Control.GROW_DIRECTION_BEGIN
	return Control.GROW_DIRECTION_BOTH


func _refresh() -> void:
	if not is_node_ready():
		return
	if _plate != null:
		_plate.visible = not _overview
	var lifted := _hovered and can_lift() and not _pressed and OfficeUiStyle.pointer_mode()
	_body.position.y = -HOVER_LIFT if lifted else (PRESS_SINK if _pressed else 0.0)
	if _shadow != null and lifts:
		_shadow.visible = lifted
	var refused := state == Progress.LOCKED or state == Progress.NOT_READY
	if _segments != null:
		_segments.visible = _overview and not refused
	if _tag != null:
		_tag.visible = _tag_shown and not _overview
	if _flag != null:
		_flag.visible = state == Progress.NEXT_UP and not _overview and not _tag.visible
	refresh_focus_ring()
