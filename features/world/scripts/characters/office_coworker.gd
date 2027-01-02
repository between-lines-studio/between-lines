class_name OfficeCoworker
extends PaperDollWalker

## A ByteWorks coworker. Never reads player input: it idles on its spot and, when
## stroll_distance is set, now and then wanders a short way along the floor and back.
## With reduced motion it stands still on its spot instead.

## How far the coworker may stroll left or right of its spot, in metres. 0 keeps it in place.
@export_range(0.0, 2.0, 0.05) var stroll_distance := 0.0
## Seconds of standing between strolls, picked between x and y.
@export var stroll_pause := Vector2(3.0, 7.0)

var _home := Vector3.ZERO
var _stroll_target := Vector3.ZERO
var _pause_left := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	# Until the stage calls set_home(), the spot the coworker was placed on is home.
	_home = position
	_stroll_target = position
	if seated:
		stroll_distance = 0.0
	super()
	if not is_processing():
		return  # The base class found no walk/idle clips and already reported it.
	if not _reduced_motion:
		_desync_idle()
	_pause_left = _rng.randf_range(stroll_pause.x, stroll_pause.y)


## Places the coworker on its spot. Called again whenever the stage resizes, since the
## same screen spot then maps to a different floor point; the coworker snaps to it.
func set_home(spot: Vector3) -> void:
	_home = _clamp_to_walk_area(spot)
	position = _home
	_stroll_target = _home


## Also ends any stroll: the coworker is back on its spot at once and stays there until
## reduced motion is turned off.
func set_reduced_motion(enabled: bool) -> void:
	var was_holding := _holding_rest_pose
	super(enabled)
	if not _animated:
		return  # Not ready yet: _ready applies it, once home is known.
	if enabled:
		position = _home
		_stroll_target = _home
	elif was_holding:
		_desync_idle()
		_pause_left = _rng.randf_range(stroll_pause.x, stroll_pause.y)


func _process(delta: float) -> void:
	var to_target := Vector2(_stroll_target.x - position.x, _stroll_target.z - position.z)
	if _reduced_motion or stroll_distance <= 0.0 or to_target.length() < 0.02:
		walk(Vector2.ZERO, delta)
		_pause_left -= delta
		if not _reduced_motion and stroll_distance > 0.0 and _pause_left <= 0.0:
			_pick_stroll_target()
		return
	var before := position
	# Scale the last step down so the coworker stops on the target instead of overshooting.
	walk(to_target / maxf(walk_speed * delta, to_target.length()), delta)
	# Barely moving means someone is in the way: stop and wait here instead of creeping.
	if position.distance_to(before) < walk_speed * delta * 0.25:
		_stroll_target = position


## Coworkers never slide around someone in the way: a step that ends inside someone's
## personal space and closer to them is refused, so the stroll stops and they wait on
## their own row. Stepping away is always allowed. Only the player steps around people.
func _keep_clear(target: Vector3) -> Vector3:
	return position if _crowds_someone(target) else target


## Starts the idle at a random moment so the cast doesn't breathe in sync.
func _desync_idle() -> void:
	var idle_length := _animation_player.get_animation(IDLE_ANIMATION).length
	_animation_player.seek(_rng.randf() * idle_length, true)


func _pick_stroll_target() -> void:
	_pause_left = _rng.randf_range(stroll_pause.x, stroll_pause.y)
	var offset := _rng.randf_range(-stroll_distance, stroll_distance)
	_stroll_target = _clamp_to_walk_area(_home + Vector3(offset, 0.0, 0.0))
