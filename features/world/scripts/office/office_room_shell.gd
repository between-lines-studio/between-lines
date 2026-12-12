@tool
extends Node3D
## Paints a floor's shared office modules with that floor's colors.
##
## Every floor uses the same exported room modules (floor, walls, windows,
## elevator, decor). Their materials are named after a color role, for example
## "Office_Walls" or "Office_FloorTileLight". This node looks at every mesh
## below it and gives each role-named material the color stored in
## [member room_theme].
##
## The shared materials are never changed. Each floor gets its own copies,
## so one floor's colors cannot leak into another floor.
##
## The colors also show in the editor. There they are sent straight to the
## renderer, so they are never saved into the floor scene file.

## Material names start with this prefix, followed by the color role.
const MATERIAL_PREFIX := "Office_"

## The colors for this floor. Changing a color in the inspector repaints
## the room right away.
@export var room_theme: OfficeRoomTheme:
	set(value):
		_stop_listening_to_theme()
		room_theme = value
		_start_listening_to_theme()
		apply_theme()

## Editor only: keeps the preview materials alive. Not exported, so not saved.
var _editor_preview_materials: Array[Material] = []

## Editor only: true while a repaint is waiting for the end of the frame.
var _repaint_queued := false


func _ready() -> void:
	_start_listening_to_theme()
	apply_theme()
	if Engine.is_editor_hint() and not _reimport_signal().is_connected(_on_reimported):
		_reimport_signal().connect(_on_reimported)


func _exit_tree() -> void:
	_stop_listening_to_theme()
	if Engine.is_editor_hint() and _reimport_signal().is_connected(_on_reimported):
		_reimport_signal().disconnect(_on_reimported)


# In the editor, re-importing a module (for example after a Blender export)
# swaps its mesh data, which drops the preview colors. Repaint after any
# re-import, once the editor has finished.
func _on_reimported(_paths: PackedStringArray) -> void:
	if _repaint_queued:
		return
	_repaint_queued = true
	_repaint_after_reimport.call_deferred()


func _repaint_after_reimport() -> void:
	_repaint_queued = false
	apply_theme()


# The editor's "files were re-imported" signal. EditorInterface is looked up by
# name because it does not exist in the exported game.
func _reimport_signal() -> Signal:
	var editor: Object = Engine.get_singleton("EditorInterface")
	return editor.get_resource_filesystem().resources_reimported


## Repaints every role-named material below this node with the theme colors.
func apply_theme() -> void:
	if room_theme == null or not is_inside_tree():
		return

	# One themed copy per shared material, so meshes that share a material
	# also share its themed copy.
	var themed_copies: Dictionary = {}
	var roles_found: Dictionary = {}
	_editor_preview_materials.clear()

	for mesh_instance in _find_meshes(self):
		_paint_mesh(mesh_instance, themed_copies, roles_found)

	_report_missing_roles(roles_found)


func _paint_mesh(
	mesh_instance: MeshInstance3D, themed_copies: Dictionary, roles_found: Dictionary
) -> void:
	var mesh := mesh_instance.mesh
	if mesh == null:
		return

	for surface in range(mesh.get_surface_count()):
		var shared_material := mesh.surface_get_material(surface) as StandardMaterial3D
		if shared_material == null:
			continue

		var role := String(shared_material.resource_name).trim_prefix(MATERIAL_PREFIX)
		if not room_theme.has_color_for_role(role):
			continue

		if not themed_copies.has(shared_material):
			var copy := shared_material.duplicate() as StandardMaterial3D
			copy.albedo_color = room_theme.color_for_role(role)
			themed_copies[shared_material] = copy

		_set_surface_material(mesh_instance, surface, themed_copies[shared_material])
		roles_found[role] = true


func _set_surface_material(mesh_instance: MeshInstance3D, surface: int, material: Material) -> void:
	if Engine.is_editor_hint():
		# Editor preview only: the node keeps no reference, so nothing is saved.
		RenderingServer.instance_set_surface_override_material(
			mesh_instance.get_instance(), surface, material.get_rid()
		)
		# The renderer only holds the RID, so keep the material alive here.
		_editor_preview_materials.append(material)
	else:
		mesh_instance.set_surface_override_material(surface, material)


func _find_meshes(node: Node) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		meshes.append_array(_find_meshes(child))
	return meshes


func _report_missing_roles(roles_found: Dictionary) -> void:
	for role in OfficeRoomTheme.COLOR_ROLES:
		if not roles_found.has(role):
			push_error(
				(
					"Office room theme '%s' found no material named '%s%s'."
					% [room_theme.resource_name, MATERIAL_PREFIX, role]
				)
			)


func _start_listening_to_theme() -> void:
	if room_theme != null and not room_theme.changed.is_connected(apply_theme):
		room_theme.changed.connect(apply_theme)


func _stop_listening_to_theme() -> void:
	if room_theme != null and room_theme.changed.is_connected(apply_theme):
		room_theme.changed.disconnect(apply_theme)
