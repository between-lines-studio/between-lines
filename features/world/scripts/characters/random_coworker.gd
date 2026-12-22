@tool
class_name RandomCoworker
extends OfficeCoworker

## A background coworker put together from mix-and-match parts. Everything left on "Random"
## is picked for you. Coworkers in the same 3D world are cast together, so they differ from
## each other and the number of women and men is balanced. Choices made here always win.

const RANDOM := "Random"
const NO_ACCESSORY := "None"
const GROUP := &"random_coworkers"

@export_enum("Random", "Woman", "Man") var gender := 0:
	set(value):
		gender = value
		_request_update()
## 0 gives a new look every run. Any other number keeps the same look every time, as long as
## the other seeded coworkers and hand-made choices in the scene stay the same.
@export var look_seed := 0:
	set(value):
		look_seed = value
		_request_update()
## Picks again for everything left on Random. With a look seed, it chooses a new seed.
@export_tool_button("Re-roll", "RandomNumberGenerator") var reroll_button := _reroll_in_editor

@export_group("Parts")
@export var hair := RANDOM:
	set(value):
		hair = value
		_request_update()
@export var face := RANDOM:
	set(value):
		face = value
		_request_update()
@export var shirt := RANDOM:
	set(value):
		shirt = value
		_request_update()
@export var trousers := RANDOM:
	set(value):
		trousers = value
		_request_update()
@export var shoes := RANDOM:
	set(value):
		shoes = value
		_request_update()
@export var accessory_1 := RANDOM:
	set(value):
		accessory_1 = value
		_request_update()
@export var accessory_2 := RANDOM:
	set(value):
		accessory_2 = value
		_request_update()

@export_group("Colours")
@export var skin_colour := RANDOM:
	set(value):
		skin_colour = value
		_request_update()
@export var hair_colour := RANDOM:
	set(value):
		hair_colour = value
		_request_update()
@export var eye_colour := RANDOM:
	set(value):
		eye_colour = value
		_request_update()
@export var shirt_colour := RANDOM:
	set(value):
		shirt_colour = value
		_request_update()
@export var trousers_colour := RANDOM:
	set(value):
		trousers_colour = value
		_request_update()
@export var shoes_colour := RANDOM:
	set(value):
		shoes_colour = value
		_request_update()
## For the cap and the tie.
@export var accent_colour := RANDOM:
	set(value):
		accent_colour = value
		_request_update()

@export_group("Catalogue")
## All available styles, colours and rules.
@export var catalogue: CoworkerCatalogue:
	set(value):
		catalogue = value
		notify_property_list_changed()
		_request_update()

## The finished look, or null until this coworker has been cast.
var look: CoworkerLook

var _roll_seed := randi()
var _needs_casting := true
var _update_is_queued := false
## Everyone's looks when this coworker was last in a cast. Anyone else is a stranger, and
## strangers may have clashing looks. With a big crowd, some sharing is unavoidable.
var _known_looks: Array[CoworkerLook] = []

@onready var _rig: CoworkerRig = $Visual


func _enter_tree() -> void:
	# The whole scene enters the tree before anyone is ready, so the first coworker to be
	# cast already sees the hand-made choices of all the others.
	add_to_group(GROUP)
	if is_node_ready():
		_queue_update()  # Back after being away: others may have been cast meanwhile.


func _ready() -> void:
	if _needs_casting:
		_cast()
	else:
		_show_look()
	if _is_in_editor():
		set_process(false)
		return
	super()


func _notification(what: int) -> void:
	# A part may have been redrawn in another program while the editor was in the background.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN and _is_in_editor() and is_node_ready():
		_show_look()


func _validate_property(property: Dictionary) -> void:
	var key: String = property.name
	if catalogue == null or not _is_pick(key):
		return
	var options := PackedStringArray([RANDOM])
	for option: String in catalogue.options_for(key):
		options.append(_label(key, option))
	property.hint = PROPERTY_HINT_ENUM
	property.hint_string = ",".join(options)


func _get_configuration_warnings() -> PackedStringArray:
	if catalogue == null:
		return ["Choose a coworker catalogue, or there is nothing to draw."]
	var warnings := catalogue.find_problems()
	for key: String in _unknown_picks():
		warnings.append("%s is not in the catalogue, so %s is random." % [get(key), key])
	return warnings


## Gives these coworkers new looks, as different from each other and everyone else as the
## catalogue allows. Coworkers with a look seed get a new seed. Anyone outside the scene tree
## changes on the way back in.
static func reroll_all(coworkers: Array[RandomCoworker]) -> void:
	for coworker: RandomCoworker in coworkers:
		coworker._roll_seed = randi()
		if coworker.look_seed != 0:
			coworker.look_seed = _new_look_seed()
		coworker._needs_casting = true
	for coworker: RandomCoworker in coworkers:
		if coworker._needs_casting and coworker.is_inside_tree():
			coworker._cast()


func reroll() -> void:
	reroll_all([self])


static func _new_look_seed() -> int:
	return randi_range(1, 999999)


func _reroll_in_editor() -> void:
	if look_seed == 0:
		reroll()
		return
	# The seed is saved with the scene, so changing it belongs in the undo history. The
	# editor singleton doesn't exist in exported games and can't be named directly.
	var history: Object = Engine.get_singleton(&"EditorInterface").get_editor_undo_redo()
	history.create_action("Re-roll coworker")
	history.add_do_property(self, &"look_seed", _new_look_seed())
	history.add_undo_property(self, &"look_seed", look_seed)
	history.commit_action()


func _is_in_editor() -> bool:
	return Engine.is_editor_hint()


func _request_update() -> void:
	_needs_casting = true
	if is_node_ready():
		_queue_update()


## Waits for the end of the frame, as several properties or coworkers often change together.
func _queue_update() -> void:
	if not _update_is_queued:
		_update_is_queued = true
		_update.call_deferred()


func _update() -> void:
	_update_is_queued = false
	if not is_inside_tree():
		return  # Entering the tree queues another update.
	var strangers: Array[CoworkerLook] = []
	for coworker: RandomCoworker in _everyone_here():
		if coworker != self and not coworker._needs_casting and not _knows(coworker):
			strangers.append(coworker.look)
	if _clashes_with(strangers):
		_needs_casting = true
	_cast()


## Casts everyone here who needs it, plus anyone whose random hair or shirt colour was just
## taken by a look seed or a hand-made choice.
func _cast() -> void:
	if catalogue == null:
		return
	var seeded: Array[RandomCoworker] = []
	var unseeded: Array[RandomCoworker] = []
	for coworker: RandomCoworker in _everyone_here():
		if coworker.look_seed != 0:
			seeded.append(coworker)
		else:
			unseeded.append(coworker)
	# Seeded looks depend only on what is saved in the scene: the seeds in tree order and
	# the hand-made choices. Everyone else works around them.
	var hand_picks: Array[CoworkerLook] = []
	for coworker: RandomCoworker in unseeded:
		hand_picks.append(coworker._request())
	_cast_group(seeded, hand_picks)

	var recast: Array[RandomCoworker] = []
	var settled: Array[CoworkerLook] = []
	for coworker: RandomCoworker in seeded:
		settled.append(coworker.look)
	for coworker: RandomCoworker in unseeded:
		var reserved: Array[CoworkerLook] = []
		for other: RandomCoworker in seeded + unseeded:
			if other != coworker and (other._needs_casting or not coworker._knows(other)):
				reserved.append(other.look if other.look_seed != 0 else other._request())
		if coworker._needs_casting or coworker._clashes_with(reserved):
			recast.append(coworker)
		else:
			settled.append(coworker.look)
	_cast_group(recast, settled)

	var looks: Array[CoworkerLook] = []
	for coworker: RandomCoworker in seeded + unseeded:
		looks.append(coworker.look)
	for coworker: RandomCoworker in seeded + unseeded:
		coworker._known_looks = looks


func _cast_group(group: Array[RandomCoworker], bystanders: Array[CoworkerLook]) -> void:
	var requests: Array[CoworkerLook] = []
	for coworker: RandomCoworker in group:
		requests.append(coworker._request())
	var looks := CoworkerPicker.cast(catalogue, requests, bystanders)
	for i: int in group.size():
		var coworker := group[i]
		coworker._needs_casting = false
		var old := coworker.look
		if old != null and old.gender == looks[i].gender and old.picks == looks[i].picks:
			continue  # Nothing changed, so the others still know this look.
		coworker.look = looks[i]
		if coworker.is_node_ready():
			coworker._show_look()


func _everyone_here() -> Array[RandomCoworker]:
	var everyone: Array[RandomCoworker] = []
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var coworker := node as RandomCoworker
		if (
			coworker.catalogue == catalogue
			and coworker.get_world_3d() == get_world_3d()
			and not coworker._is_being_removed()
		):
			everyone.append(coworker)
	return everyone


## True in the last frame after queue_free() on this coworker or on anything above it.
func _is_being_removed() -> bool:
	var node: Node = self
	while node != null:
		if node.is_queued_for_deletion():
			return true
		node = node.get_parent()
	return false


func _knows(other: RandomCoworker) -> bool:
	return _known_looks.has(other.look)


func _clashes_with(others: Array[CoworkerLook]) -> bool:
	if look == null:
		return false
	var mine := _request()
	for other: CoworkerLook in others:
		for key: String in ["hair", "shirt_colour"]:
			if not mine.picks.has(key) and other.picks.get(key) == look.picks.get(key):
				return true
	return false


## What has been chosen by hand, ready for CoworkerPicker to complete.
func _request() -> CoworkerLook:
	var request := CoworkerLook.new()
	request.roll_seed = look_seed if look_seed != 0 else _roll_seed
	request.gender = gender as CoworkerLook.Gender
	for key: String in CoworkerLook.STYLE_KEYS + CoworkerLook.COLOUR_KEYS:
		if not _is_pick(key) or get(key) == RANDOM:
			continue
		for option: String in catalogue.options_for(key):
			if _label(key, option) == get(key):
				request.picks[key] = option
	return request


func _unknown_picks() -> PackedStringArray:
	var unknown := PackedStringArray()
	var known := _request().picks
	for key: String in CoworkerLook.STYLE_KEYS + CoworkerLook.COLOUR_KEYS:
		if _is_pick(key) and get(key) != RANDOM and not known.has(key):
			unknown.append(key)
	return unknown


func _is_pick(key: String) -> bool:
	# There is one base body, so it has no setting of its own.
	return key != "base" and (key in CoworkerLook.STYLE_KEYS or key in CoworkerLook.COLOUR_KEYS)


func _label(key: String, option: String) -> String:
	return option if CoworkerLook.is_colour(key) else option.capitalize()


func _show_look() -> void:
	if look != null and catalogue != null:
		_rig.show_look(catalogue, look)
	update_configuration_warnings()
