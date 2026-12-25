extends SceneTree

## Headless test for CardboardThickness: the cast .glb characters and the mix-and-match
## coworkers get the same thick card: each side's silhouette fills the card in kraft,
## culled from the other side so neither view shows kraft outside its drawing.
##
## Usage:
##   godot --headless --path . -s \
##     res://features/world/tests/unit/characters/test_cardboard_thickness.gd

const ANA_PATH := "res://features/world/scenes/npcs/ana.tscn"
const DIRECTOR_PATH := "res://features/world/scenes/npcs/director.tscn"
const PLAYER_PATH := "res://features/player/scenes/player/operations_manager.tscn"
const RANDOM_PATH := "res://features/world/scenes/npcs/random_coworker.tscn"
const SIDE_MIN := CardboardThickness.HALF + 0.0005
const SIDE_MAX := CardboardThickness.HALF + 0.01

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


## Runs once the tree is live, so the characters get their _ready.
func _run() -> void:
	var ana_a := _add(ANA_PATH)
	var ana_b := _add(ANA_PATH)
	var cutout_a := _cutout(ana_a)
	var cutout_b := _cutout(ana_b)
	_check_cast_cutout("ana", cutout_a)
	_check_modelled_figure("player", _add(PLAYER_PATH))
	_check_modelled_figure("director", _add(DIRECTOR_PATH))
	_check_modelled_thick_untouched()
	_expect(cutout_a.mesh == cutout_b.mesh, "a second Ana does not reuse the thick mesh")
	var again := CardboardThickness.thick_cutout(cutout_a.mesh as ArrayMesh)
	_expect(again == cutout_a.mesh, "an already thick mesh was thickened again")
	_check_rig(_add(RANDOM_PATH).get_node(^"Visual"))
	_finish()


func _add(path: String) -> Node3D:
	var character := (load(path) as PackedScene).instantiate() as Node3D
	root.add_child(character)
	return character


func _cutout(character: Node3D) -> MeshInstance3D:
	for node: Node in character.find_children("*_cutout", "MeshInstance3D", true, false):
		return node as MeshInstance3D
	_failures.append("%s has no cutout" % character.name)
	return MeshInstance3D.new()


func _check_cast_cutout(label: String, cutout: MeshInstance3D) -> void:
	var mesh := cutout.mesh as ArrayMesh
	_expect(cutout.skin != null, "%s cutout lost its skin" % label)
	var fronts := 0
	var backs := 0
	var sides := 0
	while sides < mesh.get_surface_count() and mesh.surface_get_material(sides) is BaseMaterial3D:
		var material_name := mesh.surface_get_material(sides).resource_name
		var z_range := _z_range(mesh, sides)
		if material_name.ends_with("_front"):
			fronts += 1
			_expect(
				z_range.x >= SIDE_MIN and z_range.y <= SIDE_MAX, "%s %s z" % [label, material_name]
			)
		elif material_name.ends_with("_back"):
			backs += 1
			_expect(
				z_range.y <= -SIDE_MIN and z_range.x >= -SIDE_MAX,
				"%s %s z" % [label, material_name]
			)
		else:
			_failures.append("%s surface %d is %s" % [label, sides, material_name])
		sides += 1
	_expect(fronts >= 12, "%s has only %d front surfaces" % [label, fronts])
	_expect(
		mesh.get_surface_count() == sides + fronts + backs,
		"%s does not have one filler per drawn surface" % label
	)
	for i: int in range(sides, mesh.get_surface_count()):
		_check_filler("%s filler %d" % [label, i], mesh, i)
		var bones: PackedInt32Array = mesh.surface_get_arrays(i)[Mesh.ARRAY_BONES]
		_expect(not bones.is_empty(), "%s filler %d is not skinned" % [label, i])


## A figure modelled deep in its .glb: skinned, not made any deeper, and its sides painted in
## several colours rather than one.
func _check_modelled_figure(label: String, character: Node3D) -> void:
	var visual := character.get_node(^"Visual") as Node3D
	var skinned := 0
	var painted := false
	var bounds := AABB()
	for node: Node in visual.find_children("*", "MeshInstance3D", true, false):
		var instance := node as MeshInstance3D
		if instance.skin != null:
			skinned += 1
		for i: int in instance.mesh.get_surface_count():
			var material := instance.mesh.surface_get_material(i) as ShaderMaterial
			_expect(
				material == null or material.shader != CardboardThickness.EDGE_SHADER,
				"%s %s surface %d has the card edge shader" % [label, node.name, i]
			)
			if instance.mesh.surface_get_material(i).resource_name.ends_with("_edge"):
				var colours := {}
				for colour: Color in instance.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]:
					colours[colour.to_html()] = true
				painted = painted or colours.size() > 4
		var to_visual := visual.global_transform.affine_inverse() * instance.global_transform
		var box := to_visual * instance.get_aabb()
		if instance.skin != null:  # The flat contact shadow is not part of the figure.
			bounds = box if bounds.size == Vector3.ZERO else bounds.merge(box)
	_expect(skinned > 0, "%s has no skinned mesh" % label)
	_expect(painted, "%s has unpainted sides" % label)
	_expect(
		bounds.size.z >= CardboardThickness.HALF,
		"%s is only %.3f m deep, a flat card" % [label, bounds.size.z]
	)


## A cutout already modelled thick in the .glb must not be pushed apart a second time.
func _check_modelled_thick_untouched() -> void:
	var mesh := ArrayMesh.new()
	for side: String in ["front", "back", "edge"]:
		var z := {"front": CardboardThickness.HALF, "back": -CardboardThickness.HALF, "edge": 0.0}
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(
			[Vector3(0, 0, z[side]), Vector3(1, 0, z[side]), Vector3(0, 1, z[side])]
		)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var material := StandardMaterial3D.new()
		material.resource_name = "mat_fake_%s" % side
		mesh.surface_set_material(mesh.get_surface_count() - 1, material)
	var visual := Node3D.new()
	var cutout := MeshInstance3D.new()
	cutout.mesh = mesh
	cutout.skin = Skin.new()
	visual.add_child(cutout)
	CardboardThickness.thicken_visual(visual)
	_expect(cutout.mesh == mesh, "a modelled thick cutout was swapped")
	_expect(mesh.get_surface_count() == 3, "a modelled thick cutout gained surfaces")
	_expect(
		absf(mesh.get_aabb().size.z - CardboardThickness.THICKNESS) < 0.001,
		"a modelled thick cutout is %.3f m deep" % mesh.get_aabb().size.z
	)
	visual.free()


func _check_rig(rig: Node3D) -> void:
	var front := rig.find_child("front_art_body", true, false) as MeshInstance3D
	var back := rig.find_child("back_art_body", true, false) as MeshInstance3D
	var joint_z := (front.get_parent() as Node3D).position.z
	_expect(
		absf(front.position.z + joint_z - CardboardThickness.HALF) < 0.01,
		"rig front art is not at +HALF"
	)
	_expect(
		absf(back.position.z + joint_z + CardboardThickness.HALF) < 0.01,
		"rig back art is not at -HALF"
	)
	var fillers := rig.find_children("filler_*", "MeshInstance3D", true, false)
	_expect(fillers.size() == 12, "rig has %d fillers, not 12" % fillers.size())
	for node: Node in fillers:
		var mesh := (node as MeshInstance3D).mesh
		if mesh == null or mesh.get_surface_count() == 0:
			_failures.append("rig %s is empty" % node.name)
			continue
		for i: int in mesh.get_surface_count():
			_check_filler("rig %s" % node.name, mesh, i)
	var copy := rig.duplicate()
	root.add_child(copy)
	var copied := copy.find_children("filler_*", "MeshInstance3D", true, false).size()
	_expect(copied == 12, "a duplicated rig has %d fillers, not 12" % copied)


func _check_filler(label: String, mesh: Mesh, surface: int) -> void:
	var material := mesh.surface_get_material(surface) as ShaderMaterial
	if material == null or material.shader != CardboardThickness.EDGE_SHADER:
		_failures.append("%s has no edge material" % label)
		return
	_expect(material.get_shader_parameter(&"source_texture") != null, "%s has no texture" % label)
	_expect(material.get_shader_parameter(&"paint_texture") != null, "%s has no paint" % label)
	var z_range := _z_range(mesh, surface)
	_expect(
		z_range.x < -CardboardThickness.HALF * 0.8 and z_range.y > CardboardThickness.HALF * 0.8,
		"%s does not span the card" % label
	)
	# Culled like the drawings, or the side shows past the other side.s drawing.
	_expect(material.shader.code.contains("cull_back"), "%s edge is not culled" % label)


func _z_range(mesh: Mesh, surface: int) -> Vector2:
	var vertices: PackedVector3Array = mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
	var z_range := Vector2(INF, -INF)
	for vertex: Vector3 in vertices:
		z_range = Vector2(minf(z_range.x, vertex.z), maxf(z_range.y, vertex.z))
	return z_range


func _expect(condition: bool, failure: String) -> void:
	if not condition:
		_failures.append(failure)


func _finish() -> void:
	if _failures.is_empty():
		print("Cardboard thickness test: PASS")
		quit(0)
		return
	for failure in _failures:
		push_error("Cardboard thickness test: " + failure)
	print("Cardboard thickness test: FAIL (%d issue(s))" % _failures.size())
	quit(1)
