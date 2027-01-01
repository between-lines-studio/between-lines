class_name FloorTree
extends ScrollContainer

## The scrolling board of 30 floors. floor_tree.tscn places every floor and draws the branches;
## this script shows each floor's state, opens the selected one, moves the selection glow and
## scrolls to a floor.

signal selected(stop: FloorStop, challenge: int)
signal confirmed(stop: FloorStop)

const SCROLL_TIME := 0.18
## How many floors past the next one stay clear of the fog.
const CLEAR_FLOORS_AHEAD := 2

## The tint of a branch to a floor the player hasn't reached yet, and to one in the fog.
@export var locked_branch_tint: Color
@export var fog_branch_tint: Color

var reduce_motion := false:
	set(value):
		reduce_motion = value
		$GlowBreath.play(&"RESET" if value else &"breathe")

var _open_stop: FloorStop
var _approval: Tween
var _approval_stops: Array[FloorStop] = []

@onready var _floors: Control = %Floors
@onready var _branches: Control = %Branches
@onready var _glow: Control = %SelectionGlow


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
		var number := stop.floor_number
		var state := _state_of(profile, number, next_up)
		var fogged := (
			not LevelProgress.is_unlocked(profile, number) and number > next_up + CLEAR_FLOORS_AHEAD
		)
		stop.show_progress(state, _challenge_states(profile, number, state), fogged)
		var branch: Line2D = _branches.get_child(number - 1)
		if state == FloorStop.State.APPROVED or state == FloorStop.State.NEXT_UP:
			branch.modulate = Color.WHITE
		else:
			branch.modulate = fog_branch_tint if fogged else locked_branch_tint
	if _open_stop != null:
		_open_stop.set_open(not _open_stop.is_fogged, false)


## The moment after a floor is approved: its stamp lands, the path to the next floor brightens
## and that floor lights up. next_floor is 0 when there is none.
func play_approval(approved_floor: int, next_floor: int) -> void:
	if reduce_motion:
		return
	_approval_stops = [stop_for(approved_floor)]
	_approval_stops[0].play_moment(&"approve")
	if next_floor == 0:
		return
	_approval_stops.append(stop_for(next_floor))
	_approval_stops[1].play_moment(&"light_up")
	var branch: Line2D = _branches.get_child(next_floor - 1)
	branch.modulate = locked_branch_tint
	_approval = create_tween()
	_approval.tween_property(branch, ^"modulate", Color.WHITE, 0.3).set_delay(0.25)


## Skips to the end of play_approval.
func finish_approval() -> void:
	for stop: FloorStop in _approval_stops:
		stop.finish_moment()
	_approval_stops.clear()
	if _approval != null and _approval.is_valid():
		_approval.custom_step(1.0)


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


static func _challenge_states(
	profile: PlayerProfile, floor_number: int, floor_state: FloorStop.State
) -> Array[FloorStop.State]:
	var states: Array[FloorStop.State] = []
	var next := LevelProgress.next_challenge(profile, floor_number)
	for challenge: int in range(1, LevelProgress.CHALLENGES_PER_FLOOR + 1):
		if floor_state == FloorStop.State.NOT_READY:
			states.append(floor_state)
		elif LevelProgress.is_level_approved(profile, floor_number, challenge):
			states.append(FloorStop.State.APPROVED)
		elif not LevelProgress.is_level_unlocked(profile, floor_number, challenge):
			states.append(FloorStop.State.LOCKED)
		elif floor_state == FloorStop.State.NEXT_UP and challenge == next:
			states.append(FloorStop.State.NEXT_UP)
		else:
			states.append(FloorStop.State.OPEN)
	return states


func _on_stop_selected(challenge: int, stop: FloorStop) -> void:
	if stop != _open_stop:
		if _open_stop != null:
			_open_stop.set_open(false, not reduce_motion)
		_open_stop = stop
		stop.set_open(true, not reduce_motion)
	var rect := stop.open_rect(challenge)
	_glow.size = rect.size
	_glow.global_position = stop.global_position + rect.position
	if not OfficeUiStyle.pointer_mode():
		scroll_to(stop, true)
	selected.emit(stop, challenge)
