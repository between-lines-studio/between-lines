@tool
class_name CoworkerRig
extends Node3D

## The paper-doll rig for mix-and-match coworkers: joints and walk/idle clips that match the
## imported characters, plus one flat cutout per bone, side and layer. The cutouts are
## created here and never saved into a scene.

const CATALOGUE_PATH := "res://features/world/resources/characters/coworker_catalogue.tres"
## Cutouts from back to front. The steps between them are hairline thin, as in the .glb cast.
const LAYERS: Array[String] = [
	"backing/leg_r",
	"backing/leg_l",
	"backing/body",
	"backing/arm_r",
	"backing/arm_l",
	"backing/head",
	"art/leg_r",
	"art/leg_l",
	"art/body",
	"art/arm_r",
	"art/arm_l",
	"art/chest",
	"art/head",
]
const FIRST_DEPTH := 0.001
const DEPTH_STEP := 0.0006

var _cutouts: Dictionary[String, MeshInstance3D] = {}

@onready var _joints: Dictionary[String, Node3D] = {
	"leg_r": $Root/LegR,
	"leg_l": $Root/LegL,
	"body": $Root/Body,
	"chest": $Root/Body,
	"arm_r": $Root/Body/ArmR,
	"arm_l": $Root/Body/ArmL,
	"head": $Root/Body/Head,
}


func _ready() -> void:
	for i: int in LAYERS.size():
		_add_cutout("front", LAYERS[i], FIRST_DEPTH + DEPTH_STEP * i)
		_add_cutout("back", LAYERS[i], FIRST_DEPTH + DEPTH_STEP * i)
	# Opened on its own in the editor, for example to edit the clips: show somebody.
	if Engine.is_editor_hint() and owner == null:
		var catalogue := load(CATALOGUE_PATH) as CoworkerCatalogue
		show_look(catalogue, CoworkerPicker.cast(catalogue, [CoworkerLook.new()], [])[0])


func show_look(catalogue: CoworkerCatalogue, look: CoworkerLook) -> void:
	var pieces := CoworkerComposer.compose(catalogue, look)
	for piece: String in _cutouts:
		_cutouts[piece].mesh = pieces.get(piece)


func _add_cutout(view: String, layer: String, depth: float) -> void:
	var joint := _joints[layer.get_slice("/", 1)]
	var cutout_name := "%s_%s" % [view, layer.replace("/", "_")]
	# A duplicated rig arrives with copies of the cutouts, already in the right place.
	var copied := joint.get_node_or_null(cutout_name) as MeshInstance3D
	if copied != null:
		_cutouts["%s/%s" % [view, layer]] = copied
		return
	var joint_spot := Vector3.ZERO
	var node: Node = joint
	while node != self:
		joint_spot += (node as Node3D).position
		node = node.get_parent()
	# Drawings cover the whole figure, so move them back by where the joint rests.
	var cutout := MeshInstance3D.new()
	cutout.name = cutout_name
	cutout.position = Vector3(0.0, 0.0, depth if view == "front" else -depth) - joint_spot
	if view == "back":
		cutout.rotation.y = PI
	joint.add_child(cutout)
	_cutouts["%s/%s" % [view, layer]] = cutout
