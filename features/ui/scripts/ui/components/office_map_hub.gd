@tool
class_name OfficeMapHub
extends Control

## The START marker at the foot of the floor directory's tree (level_map.md, "START marker"):
## the Lift Lobby's floor-indicator dial on a disc, with a "START" plate under it. It is a focus
## stop; the map gives it its accessible name and moves focus from it (Up goes to Floor 1).

const ART := preload("res://features/ui/assets/ui/map/level_map_hub.svg")
const DIAMETER := 120.0
const OVERVIEW_DIAMETER := 60.0
const PLATE_GAP := 6.0
const PLATE_SIZE := Vector2(96.0, 28.0)
const LARGE_TEXT_PLATE_SIZE := Vector2(112.0, 32.0)
const PLATE_TEXT_SIZE := 16
const PLATE_TEXT := "START"
const FOCUS_GAP := 4.0
const FOCUS_TAPE_WIDTH := 3.0

const KEY_DESCRIPTION := (
	"Each approved floor opens the next. Key: locked is a dashed circle with a lock, open is a"
	+ " paper circle with a dot, next up is red with an arrow, approved has a green inner ring"
	+ " and a check, not ready is hatched with an out-of-order sign."
)

var _large_text := false
var _overview := false


func _init() -> void:
	name = "Start"
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_to_group(OfficeUiStyle.FOCUS_RING_GROUP)
	accessibility_description = KEY_DESCRIPTION
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	_update_size()


## "Start, Lift Lobby. 3 of 30 floors approved."
static func accessible_name_for(approved: int) -> String:
	return "Start, Lift Lobby. %d of %d floors approved." % [approved, FloorDirectory.count()]


func target() -> Vector2i:
	return OfficeMapLayout.START


func diameter() -> float:
	return OVERVIEW_DIAMETER if _overview else DIAMETER


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_update_size()
	queue_redraw()


func set_overview(enabled: bool) -> void:
	_overview = enabled
	_update_size()
	queue_redraw()


func refresh_focus_ring() -> void:
	queue_redraw()


## The disc's centre inside this control; the plate hangs below it.
func disc_centre() -> Vector2:
	return Vector2(size.x * 0.5, diameter() * 0.5 + FOCUS_GAP + FOCUS_TAPE_WIDTH)


func _plate_size() -> Vector2:
	return LARGE_TEXT_PLATE_SIZE if _large_text else PLATE_SIZE


func _update_size() -> void:
	var ring := diameter() + (FOCUS_GAP + FOCUS_TAPE_WIDTH) * 2.0
	var plate := Vector2.ZERO if _overview else _plate_size()
	custom_minimum_size = Vector2(
		maxf(ring, plate.x), ring + (0.0 if _overview else PLATE_GAP + plate.y)
	)
	size = custom_minimum_size


func _has_point(point: Vector2) -> bool:
	return (
		point.distance_to(disc_centre()) <= diameter() * 0.5
		or (not _overview and plate_rect().has_point(point))
	)


## The START plate's rectangle inside this control.
func plate_rect() -> Rect2:
	var plate := _plate_size()
	var top := disc_centre().y + diameter() * 0.5 + PLATE_GAP
	return Rect2(Vector2((size.x - plate.x) * 0.5, top), plate)


func _draw() -> void:
	var centre := disc_centre()
	var radius := diameter() * 0.5
	draw_circle(centre + Vector2(0.0, 4.0), radius, OfficeUiStyle.SHADOW, true, -1.0, true)
	draw_texture_rect(
		ART, Rect2(centre - Vector2(radius, radius), Vector2(radius, radius) * 2.0), false
	)
	if not _overview:
		var style := StyleBoxFlat.new()
		style.bg_color = OfficeUiStyle.SIDEBAR
		style.border_color = OfficeUiStyle.PAPER_EDGE
		style.set_border_width_all(1)
		style.set_corner_radius_all(6)
		var plate := plate_rect()
		draw_style_box(style, plate)
		OfficeFloorNode.paint_centred_text(
			self,
			PLATE_TEXT,
			plate.get_center(),
			OfficeUiStyle.DISPLAY_FONT,
			OfficeUiStyle.text_size(PLATE_TEXT_SIZE, _large_text),
			OfficeUiStyle.CREAM,
			true
		)
	if OfficeUiStyle.draws_focus_ring(self, false):
		var ring := radius + FOCUS_GAP + FOCUS_TAPE_WIDTH * 0.5
		draw_arc(centre, ring - 2.0, 0.0, TAU, 64, OfficeUiStyle.INK, 1.0, true)
		draw_arc(centre, ring, 0.0, TAU, 64, OfficeUiStyle.TAPE, FOCUS_TAPE_WIDTH, true)
