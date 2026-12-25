class_name InteractionIndicatorVisual
extends Node3D

## Visual indicator listener that attaches to an InteractableObjectSlot and
## renders a pulsing silhouette outline around `visual_root` plus a floating
## prompt label for any swappable 3D asset.

const INDICATOR_STATE := InteractionIndicatorSnapshot.IndicatorState

const STATE_COLORS := {
	INDICATOR_STATE.IDLE: Color(0.85, 0.80, 0.72, 0.0),
	INDICATOR_STATE.FOCUSED: Color(1.0, 0.85, 0.28, 0.95),
	INDICATOR_STATE.SELECTED: Color(0.20, 0.82, 0.72, 0.95),
	INDICATOR_STATE.IN_USE: Color(0.32, 0.62, 0.96, 0.95),
	INDICATOR_STATE.COMPLETE: Color(0.34, 0.80, 0.42, 0.95),
	INDICATOR_STATE.LOCKED: Color(0.55, 0.57, 0.62, 0.80),
	INDICATOR_STATE.ERROR: Color(0.95, 0.30, 0.28, 0.95),
}

const OPERATION_READOUT_DURATION := 1.45
const OPERATION_READOUT_RISE := 0.36
const OPERATION_READOUT_OFFSET_Y := 0.34

@export var object_slot: InteractableObjectSlot
@export var outline_thickness: float = 0.045
@export var outline_alpha_min: float = 0.22
@export var outline_alpha_max: float = 0.95
@export var outline_fade_speed: float = 3.2
@export var prompt_height: float = 2.2
@export var show_prompt_when_idle: bool = false

var _outline_material: StandardMaterial3D = null
var _outline_base_color: Color = STATE_COLORS[INDICATOR_STATE.FOCUSED]
var _prompt_label: Label3D = null
var _order_badge_container: Node3D = null
var _order_badge_texture: ImageTexture = null
var _operation_label: Label3D = null
var _operation_elapsed: float = 0.0
var _operation_active: bool = false
var _operation_base_color: Color = Color(1.0, 0.96, 0.78, 1.0)
var _operation_last_text: String = ""
var _order_numbers: Array[int] = []
var _value_display: String = ""
var _fade_time: float = 0.0
var _is_fading: bool = false


func _ready() -> void:
	_build_indicator_nodes()
	var slot_resolved := _resolve_slot()
	if slot_resolved == null:
		return
	if not slot_resolved.indicator_visual_updated.is_connected(_on_indicator_visual_updated):
		slot_resolved.indicator_visual_updated.connect(_on_indicator_visual_updated)
	var latest := slot_resolved.get_last_indicator_snapshot()
	if latest != null:
		_on_indicator_visual_updated(latest)


func _process(delta: float) -> void:
	if _is_fading and _outline_material != null:
		_fade_time += delta * outline_fade_speed
		var wave := 0.5 + 0.5 * sin(_fade_time)
		var alpha := lerpf(outline_alpha_min, outline_alpha_max, wave)
		_outline_material.albedo_color = Color(
			_outline_base_color.r, _outline_base_color.g, _outline_base_color.b, alpha
		)

	if _operation_active and _operation_label != null:
		_operation_elapsed += delta
		var progress := clampf(_operation_elapsed / OPERATION_READOUT_DURATION, 0.0, 1.0)
		_operation_label.position = Vector3(
			0.0, prompt_height + OPERATION_READOUT_OFFSET_Y + progress * OPERATION_READOUT_RISE, 0.0
		)
		var alpha := 1.0 - maxf(0.0, (progress - 0.55) / 0.45)
		_operation_label.modulate = Color(
			_operation_base_color.r, _operation_base_color.g, _operation_base_color.b, alpha
		)
		if progress >= 1.0:
			_operation_active = false
			_operation_label.visible = false


func _resolve_slot() -> InteractableObjectSlot:
	if object_slot != null:
		return object_slot
	if get_parent() is InteractableObjectSlot:
		object_slot = get_parent() as InteractableObjectSlot
	return object_slot


func _build_indicator_nodes() -> void:
	_outline_material = StandardMaterial3D.new()
	_outline_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_outline_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_outline_material.cull_mode = BaseMaterial3D.CULL_FRONT
	_outline_material.grow = true
	_outline_material.grow_amount = outline_thickness
	_outline_material.albedo_color = STATE_COLORS[INDICATOR_STATE.FOCUSED]

	_prompt_label = Label3D.new()
	_prompt_label.name = "IndicatorPromptLabel"
	_prompt_label.position = Vector3(0.0, prompt_height, 0.0)
	_prompt_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_label.font_size = 22
	_prompt_label.outline_size = 5
	_prompt_label.outline_modulate = Color(0.12, 0.10, 0.09, 0.95)
	_prompt_label.no_depth_test = true
	_prompt_label.visible = show_prompt_when_idle
	add_child(_prompt_label)

	_build_order_badge()
	_build_operation_label()


func show_operation_readout(
	operation_text: String, tint: Color = Color(1.0, 0.96, 0.78, 1.0)
) -> void:
	_operation_last_text = operation_text
	if _operation_label == null or operation_text.is_empty():
		return
	_operation_base_color = tint
	_operation_elapsed = 0.0
	_operation_active = true
	_operation_label.text = operation_text
	_operation_label.position = Vector3(0.0, prompt_height + OPERATION_READOUT_OFFSET_Y, 0.0)
	_operation_label.modulate = Color(tint.r, tint.g, tint.b, 1.0)
	_operation_label.visible = true


func get_last_operation_text() -> String:
	return _operation_last_text


func _build_operation_label() -> void:
	_operation_label = Label3D.new()
	_operation_label.name = "OperationReadoutLabel"
	_operation_label.position = Vector3(0.0, prompt_height + OPERATION_READOUT_OFFSET_Y, 0.0)
	_operation_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_operation_label.font_size = 20
	_operation_label.outline_size = 5
	_operation_label.outline_modulate = Color(0.12, 0.10, 0.09, 0.95)
	_operation_label.no_depth_test = true
	_operation_label.render_priority = 3
	_operation_label.visible = false
	add_child(_operation_label)


func set_order_number(order_number: int) -> void:
	if order_number <= 0:
		set_order_numbers([])
		return
	set_order_numbers([order_number])


func set_order_numbers(numbers: Array[int]) -> void:
	_order_numbers.clear()
	for num in numbers:
		if num > 0:
			_order_numbers.append(num)
	if _prompt_label != null and not _order_numbers.is_empty():
		_prompt_label.visible = true
	_refresh_order_badge()


func get_order_number() -> int:
	if _order_numbers.is_empty():
		return 0
	return _order_numbers[_order_numbers.size() - 1]


func get_order_numbers() -> Array[int]:
	return _order_numbers.duplicate()


func set_value_display(value_text: String) -> void:
	_value_display = value_text
	var slot_resolved := _resolve_slot()
	if slot_resolved != null and slot_resolved.get_last_indicator_snapshot() != null:
		_on_indicator_visual_updated(slot_resolved.get_last_indicator_snapshot())


func get_value_display() -> String:
	return _value_display


func _build_order_badge() -> void:
	_order_badge_texture = _create_circle_badge_texture()
	_order_badge_container = Node3D.new()
	_order_badge_container.name = "OrderNumberBadges"
	_order_badge_container.position = Vector3(0.0, prompt_height, 0.0)
	_order_badge_container.visible = false
	add_child(_order_badge_container)


func _create_circle_badge_texture() -> ImageTexture:
	var size := 64
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size * 0.5, size * 0.5)
	var outer_r := size * 0.46
	var inner_r := size * 0.37
	for y in range(size):
		for x in range(size):
			var dist := Vector2(x + 0.5, y + 0.5).distance_to(center)
			if dist <= inner_r:
				image.set_pixel(x, y, Color(0.16, 0.56, 0.52, 0.96))
			elif dist <= outer_r:
				image.set_pixel(x, y, Color(1.0, 0.97, 0.90, 0.98))
			else:
				image.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
	return ImageTexture.create_from_image(image)


func _refresh_order_badge() -> void:
	if _order_badge_container == null:
		return
	for child in _order_badge_container.get_children():
		child.queue_free()

	var show_badges := not _order_numbers.is_empty()
	_order_badge_container.visible = show_badges
	if not show_badges:
		return

	var half_width := 0.28
	if _prompt_label != null and not _prompt_label.text.is_empty():
		half_width = maxf(0.24, _prompt_label.text.length() * 0.036 + 0.14)
	var badge_spacing := 0.21
	var count := _order_numbers.size()
	for i in range(count):
		var offset_from_right := (count - 1 - i) * badge_spacing
		var badge_node := _create_single_order_badge(_order_numbers[i])
		badge_node.position = Vector3(-half_width - offset_from_right, 0.0, 0.0)
		_order_badge_container.add_child(badge_node)


func _create_single_order_badge(order_value: int) -> Node3D:
	var badge_root := Node3D.new()
	var circle := Sprite3D.new()
	circle.texture = _order_badge_texture
	circle.pixel_size = 0.0028
	circle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	circle.no_depth_test = true
	circle.render_priority = 1
	badge_root.add_child(circle)

	var digit := Label3D.new()
	digit.text = str(order_value)
	digit.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	digit.font_size = 24
	digit.outline_size = 4
	digit.modulate = Color(1.0, 0.98, 0.92, 1.0)
	digit.outline_modulate = Color(0.12, 0.10, 0.09, 0.95)
	digit.no_depth_test = true
	digit.render_priority = 2
	badge_root.add_child(digit)
	return badge_root


func _on_indicator_visual_updated(snapshot: InteractionIndicatorSnapshot) -> void:
	if snapshot == null:
		return

	var color: Color = STATE_COLORS.get(snapshot.indicator_state, Color.WHITE)
	var is_idle := snapshot.indicator_state == INDICATOR_STATE.IDLE

	_outline_base_color = color
	_is_fading = snapshot.indicator_state == INDICATOR_STATE.FOCUSED
	_fade_time = 0.0

	if _prompt_label != null:
		_prompt_label.text = _format_world_prompt(snapshot)
		_prompt_label.modulate = Color(1.0, 0.97, 0.90) if is_idle else color
		_prompt_label.visible = (
			show_prompt_when_idle or not is_idle or not _order_numbers.is_empty()
		)
	_refresh_order_badge()

	_apply_visual_root_outline(color, not is_idle)


func _format_world_prompt(snapshot: InteractionIndicatorSnapshot) -> String:
	var label_display := (
		snapshot.object_label
		if not snapshot.object_label.is_empty()
		else String(snapshot.object_id)
	)
	if snapshot.indicator_state == INDICATOR_STATE.LOCKED:
		var reason := snapshot.lock_reason if not snapshot.lock_reason.is_empty() else "Unavailable"
		return "Locked - %s" % reason
	if snapshot.indicator_state == INDICATOR_STATE.IN_USE:
		return "In use - %s" % label_display
	if not _value_display.is_empty():
		return "%s: %s" % [label_display, _value_display]
	return label_display


func _apply_visual_root_outline(tint: Color, enabled: bool) -> void:
	var slot_resolved := _resolve_slot()
	if slot_resolved == null or slot_resolved.visual_root == null:
		return

	if _outline_material != null:
		_outline_material.grow_amount = outline_thickness
		_outline_material.albedo_color = Color(tint.r, tint.g, tint.b, outline_alpha_max)

	var overlay: Material = _outline_material if enabled else null
	_set_overlay_recursive(slot_resolved.visual_root, overlay)


func _set_overlay_recursive(node: Node, overlay: Material) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).material_overlay = overlay
	for child in node.get_children():
		_set_overlay_recursive(child, overlay)
