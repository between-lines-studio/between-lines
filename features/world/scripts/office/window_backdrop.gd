@tool
class_name WindowBackdrop
extends Node3D
## Paints and animates the cardboard backdrop seen through a floor's windows.
##
## The backdrop model is a Blender module (window_backdrop_model.glb): shallow
## cardboard boxes behind the back, left and right walls, filled with layered cut-outs
## (sky, sun, clouds, hills, trees, rain, snow). All of its movement is
## keyframed in Blender as one looping animation.
##
## This node only does three things:
## - paints each "Backdrop_<Role>" material with the color from [member weather],
## - shows the weather pieces this weather needs (sun, moon, stars, rain, snow,
##   lightning; the lighting scene's own AnimationPlayer flashes the bolts),
## - plays the Blender animation on a loop (in the game, not in the editor).
##
## The backdrop model is drawn on its own render layer. The lights under this node
## light only that layer, and the room's lights leave it out, so the two
## never mix.

## Material names start with this prefix, followed by the color role.
const MATERIAL_PREFIX := "Backdrop_"

## Render layer 2. The backdrop lights use the same value as their cull mask.
const BACKDROP_LAYER := 2

## Pieces that cast no shadow. The hanging clouds and strings swing right next to
## the backdrop lights, so their shadows would land on the sky blown up and
## swimming. Rain, snow and outline cards are too thin to cast a clean shadow,
## and the glowing lightning bolts should not darken the sky behind them.
const NO_SHADOW_PIECES := ["_CloudNear", "_Rain", "_Snow", "_Outline", "_Lightning"]

## Pieces that only some weathers show: part of the piece name -> weather setting.
const WEATHER_PIECES := {
	"_Sun": "show_sun",
	"_Moon": "show_moon",
	"_Stars": "show_stars",
	"_Rain": "show_rain",
	"_Snow": "show_snow",
	"_Lightning": "show_lightning",
}

## Falling pieces. Each one falls one pattern repeat, then jumps back to the top,
## which looks the same because the pattern repeats exactly. Godot would slide
## between the last pose before a jump and the top over one frame, which shows
## as a flicker, so that slide is shortened to JUMP_SECONDS.
const FALLING_PIECES := ["_Rain", "_Snow"]
const JUMP_SECONDS := 0.001

## The weather to paint. Changing it in the inspector repaints the backdrop.
@export var weather: BackdropWeather:
	set(value):
		_stop_listening_to_weather()
		weather = value
		_start_listening_to_weather()
		apply_weather()

## Editor only: keeps the preview materials alive. Not exported, so not saved.
var _editor_preview_materials: Array[Material] = []

## Editor only: true while a repaint is waiting for the end of the frame.
var _repaint_queued := false


func _ready() -> void:
	_start_listening_to_weather()
	apply_weather()
	if not Engine.is_editor_hint():
		_play_animation_loop()
	elif not _reimport_signal().is_connected(_on_reimported):
		_reimport_signal().connect(_on_reimported)


func _exit_tree() -> void:
	_stop_listening_to_weather()
	if Engine.is_editor_hint() and _reimport_signal().is_connected(_on_reimported):
		_reimport_signal().disconnect(_on_reimported)


# In the editor, re-importing the backdrop model (for example after a Blender export)
# swaps its mesh data, which drops the preview weather. Repaint after any
# re-import, once the editor has finished.
func _on_reimported(_paths: PackedStringArray) -> void:
	if _repaint_queued:
		return
	_repaint_queued = true
	_repaint_after_reimport.call_deferred()


func _repaint_after_reimport() -> void:
	_repaint_queued = false
	apply_weather()


# The editor's "files were re-imported" signal. EditorInterface is looked up by
# name because it does not exist in the exported game.
func _reimport_signal() -> Signal:
	var editor: Object = Engine.get_singleton("EditorInterface")
	return editor.get_resource_filesystem().resources_reimported


## Paints the backdrop and shows only the pieces the weather needs.
func apply_weather() -> void:
	if weather == null or not is_inside_tree():
		return

	var painted_copies: Dictionary = {}
	_editor_preview_materials.clear()

	for mesh_instance in _find_meshes(self):
		_put_on_backdrop_layer(mesh_instance)
		_set_casts_shadow(mesh_instance, _casts_shadow(mesh_instance.name))
		_set_shown(mesh_instance, _weather_shows(mesh_instance.name))
		_paint_mesh(mesh_instance, painted_copies)


func _weather_shows(piece_name: String) -> bool:
	for name_part in WEATHER_PIECES:
		if name_part in piece_name:
			# A weather file saved before a switch existed has no value for it: hide the piece.
			return weather.get(WEATHER_PIECES[name_part]) == true
	return true


func _paint_mesh(mesh_instance: MeshInstance3D, painted_copies: Dictionary) -> void:
	var mesh := mesh_instance.mesh
	if mesh == null:
		return

	for surface in range(mesh.get_surface_count()):
		var shared_material := mesh.surface_get_material(surface) as StandardMaterial3D
		if shared_material == null:
			continue

		var role := String(shared_material.resource_name).trim_prefix(MATERIAL_PREFIX)
		if not weather.has_color_for_role(role):
			continue

		if not painted_copies.has(shared_material):
			var copy := shared_material.duplicate() as StandardMaterial3D
			copy.albedo_color = weather.color_for_role(role)
			painted_copies[shared_material] = copy

		_set_surface_material(mesh_instance, surface, painted_copies[shared_material])


# In the editor, changes go straight to the renderer so nothing is saved into
# the floor scene. In the game, the nodes themselves are changed.


func _set_surface_material(mesh_instance: MeshInstance3D, surface: int, material: Material) -> void:
	if Engine.is_editor_hint():
		RenderingServer.instance_set_surface_override_material(
			mesh_instance.get_instance(), surface, material.get_rid()
		)
		_editor_preview_materials.append(material)
	else:
		mesh_instance.set_surface_override_material(surface, material)


func _casts_shadow(piece_name: String) -> bool:
	for name_part in NO_SHADOW_PIECES:
		if name_part in piece_name:
			return false
	return true


func _set_casts_shadow(mesh_instance: MeshInstance3D, casts: bool) -> void:
	var setting := (
		GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if casts
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	)
	if Engine.is_editor_hint():
		RenderingServer.instance_geometry_set_cast_shadows_setting(
			mesh_instance.get_instance(), setting as RenderingServer.ShadowCastingSetting
		)
	else:
		mesh_instance.cast_shadow = setting


func _put_on_backdrop_layer(mesh_instance: MeshInstance3D) -> void:
	if Engine.is_editor_hint():
		RenderingServer.instance_set_layer_mask(mesh_instance.get_instance(), BACKDROP_LAYER)
	else:
		mesh_instance.layers = BACKDROP_LAYER


func _set_shown(mesh_instance: MeshInstance3D, shown: bool) -> void:
	if Engine.is_editor_hint():
		RenderingServer.instance_set_visible(mesh_instance.get_instance(), shown)
	else:
		mesh_instance.visible = shown


## Plays the backdrop model's Blender animation (clouds, trees, sun, rain, snow) forever.
func _play_animation_loop() -> void:
	var players := find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		push_warning("Window backdrop has no animation to play.")
		return

	var player := players[0] as AnimationPlayer
	var animation_names := player.get_animation_list()
	if animation_names.is_empty():
		return

	var animation := player.get_animation(animation_names[0])
	animation.loop_mode = Animation.LOOP_LINEAR
	_make_falling_jumps_instant(animation)
	player.play(animation_names[0])


func _make_falling_jumps_instant(animation: Animation) -> void:
	for track in range(animation.get_track_count()):
		if animation.track_get_type(track) != Animation.TYPE_POSITION_3D:
			continue
		var piece_name := String(animation.track_get_path(track).get_name(0))
		for falling in FALLING_PIECES:
			if piece_name.ends_with(falling):
				_shorten_jumps(animation, track)


# A jump is where a falling piece moves up. Move the key before it to just
# before the jump, continuing the fall in a straight line to that moment.
func _shorten_jumps(animation: Animation, track: int) -> void:
	for key in range(2, animation.track_get_key_count(track)):
		var start: Vector3 = animation.track_get_key_value(track, key - 2)
		var before: Vector3 = animation.track_get_key_value(track, key - 1)
		var after: Vector3 = animation.track_get_key_value(track, key)
		if after.y <= before.y:
			continue
		var start_time := animation.track_get_key_time(track, key - 2)
		var before_time := animation.track_get_key_time(track, key - 1)
		var jump_time := animation.track_get_key_time(track, key) - JUMP_SECONDS
		var velocity := (before - start) / (before_time - start_time)
		animation.track_set_key_value(track, key - 1, before + velocity * (jump_time - before_time))
		animation.track_set_key_time(track, key - 1, jump_time)


func _find_meshes(node: Node) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		meshes.append_array(_find_meshes(child))
	return meshes


func _start_listening_to_weather() -> void:
	if weather != null and not weather.changed.is_connected(apply_weather):
		weather.changed.connect(apply_weather)


func _stop_listening_to_weather() -> void:
	if weather != null and weather.changed.is_connected(apply_weather):
		weather.changed.disconnect(apply_weather)
