class_name FloorTree
extends ScrollContainer

## The scrolling board of 30 floors. floor_tree.tscn places every floor and draws the branches;
## this script shows each floor's state, opens the selected one, moves the selection ring and
## scrolls to a floor.

signal selected(stop: FloorStop, challenge: int)
signal confirmed(stop: FloorStop)

const SCROLL_TIME := 0.18
const RING_MARGIN := Vector2(8.0, 8.0)
const LOCKED_BRANCH := Color(1.0, 1.0, 1.0, 0.45)

var reduce_motion := false

var _open_stop: FloorStop

@onready var _floors: Control = %Floors
@onready var _branches: Control = %Branches
@onready var _ring: Control = %SelectionRing


func _ready() -> void:
	for stop: FloorStop in _floors.get_children():
		stop.selected.connect(_on_stop_selected.bind(stop))
		stop.confirmed.connect(confirmed.emit.bind(stop))
		if stop.came_from > 0:
			_link_arrows(stop, stop_for(stop.came_from))


## The floors are in order under Floors, and so are the branches that lead to them.
func stop_for(floor_number: int) -> FloorStop:
	return _floors.get_child(floor_number - 1)


func show_progress(profile: PlayerProfile) -> void:
	var next_up := LevelProgress.next_floor(profile)
	for stop: FloorStop in _floors.get_children():
		stop.show_state(_state_of(profile, stop.floor_number, next_up))
		var branch: Line2D = _branches.get_child(stop.floor_number - 1)
		branch.modulate = Color.WHITE if stop.can_enter() else LOCKED_BRANCH


func focus_floor(floor_number: int) -> void:
	var stop := stop_for(floor_number)
	stop.buttons[0].grab_focus()
	scroll_to(stop, false)


## Scrolls until the floor is in the middle of the board.
func scroll_to(stop: FloorStop, animated: bool) -> void:
	var target := int(stop.position.y + (stop.size.y - size.y) * 0.5)
	if animated and not reduce_motion:
		create_tween().tween_property(self, ^"scroll_vertical", target, SCROLL_TIME)
	else:
		scroll_vertical = target


## Up and down follow the branches. Where the tree forks, up stays on the main trunk and left or
## right goes to the side branch, which holds the floor numbered straight after the fork.
func _link_arrows(stop: FloorStop, below: FloorStop) -> void:
	stop.buttons[0].focus_neighbor_bottom = below.buttons[0].get_path()
	below.buttons[0].focus_neighbor_top = stop.buttons[0].get_path()
	if stop.floor_number > below.floor_number + 1:
		var branch := stop_for(below.floor_number + 1)
		var side := SIDE_LEFT if branch.position.x < below.position.x else SIDE_RIGHT
		below.buttons[0].set_focus_neighbor(side, branch.buttons[0].get_path())


static func _state_of(profile: PlayerProfile, floor_number: int, next_up: int) -> FloorStop.State:
	if FloorDirectory.needs_interpreter(floor_number):
		return FloorStop.State.NOT_READY
	if LevelProgress.is_approved(profile, floor_number):
		return FloorStop.State.APPROVED
	if not LevelProgress.is_unlocked(profile, floor_number):
		return FloorStop.State.LOCKED
	return FloorStop.State.NEXT_UP if floor_number == next_up else FloorStop.State.OPEN


func _on_stop_selected(challenge: int, stop: FloorStop) -> void:
	if stop != _open_stop:
		if _open_stop != null:
			_open_stop.set_open(false, not reduce_motion)
		_open_stop = stop
		stop.set_open(true, not reduce_motion)
	var rect := stop.open_rect(challenge)
	_ring.size = rect.size + RING_MARGIN * 2.0
	_ring.global_position = stop.global_position + rect.position - RING_MARGIN
	if not OfficeUiStyle.pointer_mode():
		scroll_to(stop, true)
	selected.emit(stop, challenge)
