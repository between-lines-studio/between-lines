class_name RoomStockDeparture
extends RefCounted

## A stock's ending on a right RUN: its set-out spares, with what they hold, load onto a
## carrier that then rolls to a spot, such as the trays onto the trolley and off to the lift.

## Challenge number to [carrier path, destination path], relative to the stock.
const DEPARTS_META := &"departs"
const LOAD_SECONDS := 0.6
const TURN_SECONDS := 0.6
const ROLL_SECONDS := 1.4
## Gap between stacked spares on the carrier, in the carrier's own units.
const STACK_PITCH := 0.135


## Returns the spares sent off, or [] when no stock departs in this challenge.
static func depart(actions: RoomConceptActions) -> Array[Node3D]:
	var sent: Array[Node3D] = []
	if not actions._departures.is_empty():
		return sent
	for stock_id: StringName in actions._stock_spares_by_id:
		var stock := actions._get_visual_node(stock_id)
		var route: Array = (stock.get_meta(DEPARTS_META, {}) as Dictionary).get(
			actions.challenge_id, []
		)
		if route.size() < 2:
			continue
		var carrier := stock.get_node_or_null(route[0] as NodePath) as Node3D
		var destination := stock.get_node_or_null(route[1] as NodePath) as Node3D
		if carrier == null or destination == null:
			continue
		_remember(actions, carrier)
		for spare_id in RoomPropStock.set_out_spares(actions, stock_id):
			sent.append(_load_spare(actions, spare_id, carrier))
		_roll(actions, carrier, sent, destination)
	return sent


## Puts every sent spare and its carrier back, for a retry.
static func recall(actions: RoomConceptActions) -> void:
	var tween := actions._prop_tweens.get(&"departure") as Tween
	if tween != null:
		tween.kill()
	actions._prop_tweens.erase(&"departure")
	for node: Node3D in actions._departures:
		if not is_instance_valid(node):
			continue
		var home: Array = actions._departures[node]
		if node.get_parent() != home[0]:
			node.reparent(home[0] as Node, false)
		node.transform = home[1] as Transform3D
	actions._departures.clear()


static func _remember(actions: RoomConceptActions, node: Node3D) -> void:
	actions._departures[node] = [node.get_parent(), node.transform]


static func _load_spare(
	actions: RoomConceptActions, spare_id: StringName, carrier: Node3D
) -> Node3D:
	var spare := actions._get_visual_node(spare_id)
	_remember(actions, spare)
	for token_id in actions._tray_tokens_by_id.get(spare_id, []):
		var token := actions._get_visual_node(token_id)
		if token != null and not TokenAndTrayActions.is_endless(actions, token_id):
			token.reparent(spare, true)
	for copy: Node3D in actions._tray_copies_by_id.get(spare_id, []):
		if is_instance_valid(copy):
			copy.reparent(spare, true)
	spare.reparent(carrier, true)
	return spare


static func _roll(
	actions: RoomConceptActions, carrier: Node3D, sent: Array[Node3D], destination: Node3D
) -> void:
	var deck := _deck(carrier)
	var centre := deck.get_center()
	var slots: Array[Transform3D] = []
	for index in sent.size():
		var origin := Vector3(
			centre.x,
			deck.position.y + floori(index / 2.0) * STACK_PITCH,
			centre.z + (index % 2 - 0.5) * deck.size.z * 0.5
		)
		slots.append(Transform3D(Basis(), origin))
	var end_position := (carrier.get_parent() as Node3D).to_local(destination.global_position)
	var end_turn := (
		carrier.rotation.y
		+ wrapf(destination.global_rotation.y - carrier.global_rotation.y, -PI, PI)
	)
	if not RoomChairSupply.can_animate(carrier):
		for index in sent.size():
			sent[index].transform = slots[index]
		carrier.position = end_position
		carrier.rotation.y = end_turn
		return
	var tween := carrier.create_tween()
	actions._prop_tweens[&"departure"] = tween
	tween.set_parallel()
	for index in sent.size():
		tween.tween_property(sent[index], ^"transform", slots[index], LOAD_SECONDS)
	tween.chain().tween_property(carrier, ^"rotation:y", end_turn, TURN_SECONDS)
	(
		tween
		. chain()
		. tween_property(carrier, ^"position", end_position, ROLL_SECONDS)
		. set_trans(Tween.TRANS_SINE)
		. set_ease(Tween.EASE_IN_OUT)
	)


## Where the carrier's load sits, in its own space: its hidden load mesh, or just above it.
static func _deck(carrier: Node3D) -> AABB:
	for mesh: MeshInstance3D in carrier.find_children("*_load", "MeshInstance3D", true, false):
		return (carrier.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
	return AABB(Vector3(-0.2, 0.2, -0.3), Vector3(0.4, 0.4, 0.6))
