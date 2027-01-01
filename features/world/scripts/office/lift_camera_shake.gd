class_name LiftCameraShake
extends RefCounted

## The lift camera's shake (docs/ux/level_map.md, "Lift ride"): sway, hum and bumps while the
## car moves, and the start and stop jolts. advance() steps its own clock, so pausing is not
## calling it, and the fixed seed makes every run the same. It only computes the offset; LiftRide
## writes it to ShakePivot.

## Translation in mm, rotation in degrees as pitch (x), yaw (y) and roll (z).
const SWAY_RATE := 1.2
const SWAY_TRANSLATION_MM := Vector2(1.0, 1.5)
const SWAY_ROTATION := Vector3(0.10, 0.04, 0.08)
const HUM_HZ := 14.0
const HUM_Y_MM := 0.4
const HUM_PITCH := 0.03
## Phase jitter of the hum, as a share of one cycle, chosen afresh each second.
const HUM_JITTER := 0.1
const BUMP_GAP_MIN := 0.9
const BUMP_GAP_MAX := 1.6
## No bump this close to a jolt (the start of travel or its end).
const BUMP_CLEARANCE := 0.3
const BUMP_Y_MM := -2.5
const BUMP_PITCH := -0.12
const BUMP_HZ := 6.0
const BUMP_SETTLE := 0.25
const START_JOLT_Y_MM := -4.0
const START_JOLT_PITCH := -0.25
const START_JOLT_HZ := 5.0
const START_JOLT_SETTLE := 0.35
const STOP_JOLT_Y_MM := 3.0
const STOP_JOLT_PITCH := 0.20
const STOP_JOLT_HZ := 6.0
const STOP_JOLT_SETTLE := 0.30
## Sway and hum rise over this after the start jolt and fall over the last FALL before the stop.
const ENVELOPE_RISE := 0.25
const ENVELOPE_FALL := 0.30
## Hard caps, applied to the summed layers every sample.
const MAX_ROTATION := 0.35
const MAX_TRANSLATION_MM := 6.0
## A spring's envelope has decayed to this share of its start at its settle time; after it,
## the spring is exactly zero.
const SETTLED_SHARE := 0.05
const SEED := 20261223

var _time := 0.0
var _rng := RandomNumberGenerator.new()
## Sway noise per axis: x, y (translation), then pitch, yaw, roll.
var _noise: Array[FastNoiseLite] = []
## -1 while not travelling, else the clock time travel started and how long it lasts.
var _travel_start := -1.0
var _travel_duration := 0.0
## Springs running now: each {start, hz, settle, y, pitch}.
var _springs: Array[Dictionary] = []
## Travel bump times still to fire, on this clock.
var _travel_bumps: Array[float] = []


func _init() -> void:
	_rng.seed = SEED
	for axis: int in 5:
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		noise.frequency = 1.0
		noise.seed = SEED + axis * 101
		_noise.append(noise)


## The car starts to move: the start jolt now, sway and hum under the envelope for duration.
func start_travel(duration: float) -> void:
	_travel_start = _time
	_travel_duration = duration
	_add_spring(_time, START_JOLT_HZ, START_JOLT_SETTLE, START_JOLT_Y_MM, START_JOLT_PITCH)
	_travel_bumps = _bump_times(duration)


## The car stops: travel layers off, the stop jolt now.
func stop_travel() -> void:
	_travel_start = -1.0
	_travel_bumps.clear()
	_add_spring(_time, STOP_JOLT_HZ, STOP_JOLT_SETTLE, STOP_JOLT_Y_MM, STOP_JOLT_PITCH)


## Everything off and zero at once.
func reset() -> void:
	_travel_start = -1.0
	_travel_bumps.clear()
	_springs.clear()


## Whether any layer can still move the camera.
func is_active() -> bool:
	return _travel_start >= 0.0 or not _springs.is_empty()


## Steps the clock by delta and returns the capped, summed offset, local to the pivot.
func advance(delta: float) -> Transform3D:
	_time += delta
	var position := Vector3.ZERO
	var rotation := Vector3.ZERO
	if _travel_start >= 0.0:
		var gain := _envelope(_time - _travel_start, _travel_duration)
		var hum := sin(TAU * HUM_HZ * _time + _hum_phase(_time))
		position.x = _sway(0) * SWAY_TRANSLATION_MM.x * gain
		position.y = (_sway(1) * SWAY_TRANSLATION_MM.y + hum * HUM_Y_MM) * gain
		rotation = Vector3(_sway(2), _sway(3), _sway(4)) * SWAY_ROTATION * gain
		rotation.x += hum * HUM_PITCH * gain
		while not _travel_bumps.is_empty() and _travel_bumps[0] <= _time:
			_add_spring(_travel_bumps.pop_front(), BUMP_HZ, BUMP_SETTLE, BUMP_Y_MM, BUMP_PITCH)
	_springs = _springs.filter(
		func(kick: Dictionary) -> bool: return _time - kick.start < kick.settle
	)
	for kick: Dictionary in _springs:
		var since: float = _time - kick.start
		position.y += _spring(since, kick.hz, kick.settle, kick.y)
		rotation.x += _spring(since, kick.hz, kick.settle, kick.pitch)
	position = position.limit_length(MAX_TRANSLATION_MM) * 0.001
	rotation = rotation.clampf(-MAX_ROTATION, MAX_ROTATION) * (PI / 180.0)
	return Transform3D(Basis.from_euler(rotation), position)


func _add_spring(start: float, hz: float, settle: float, y_mm: float, pitch: float) -> void:
	_springs.append({"start": start, "hz": hz, "settle": settle, "y": y_mm, "pitch": pitch})


## A damped spring's response to one kick: 0 at t = 0, a peak of amplitude soon after, then
## swinging back and decaying to SETTLED_SHARE of its envelope at settle.
func _spring(t: float, hz: float, settle: float, amplitude: float) -> float:
	var decay := log(1.0 / SETTLED_SHARE) / settle
	var omega := TAU * hz
	var peak_t := atan(omega / decay) / omega
	var peak := exp(-decay * peak_t) * sin(omega * peak_t)
	return amplitude * exp(-decay * t) * sin(omega * t) / peak


## Sway and hum gain during travel: 0 -> 1 over ENVELOPE_RISE after the start, 1 -> 0 over the
## last ENVELOPE_FALL before the end.
func _envelope(t: float, duration: float) -> float:
	return minf(_ease_sine(t / ENVELOPE_RISE), _ease_sine((duration - t) / ENVELOPE_FALL))


## TRANS_SINE in-out on 0..1, clamped.
func _ease_sine(x: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(x, 0.0, 1.0))


## Bump times in a travel of duration, on this clock: each a random gap after the one before,
## none within BUMP_CLEARANCE of the end jolt.
func _bump_times(duration: float) -> Array[float]:
	var times: Array[float] = []
	var t := _rng.randf_range(BUMP_GAP_MIN, BUMP_GAP_MAX)
	while t <= duration - BUMP_CLEARANCE:
		times.append(_time + t)
		t += _rng.randf_range(BUMP_GAP_MIN, BUMP_GAP_MAX)
	return times


## The hum's phase offset in radians at time t: a new jitter each second, eased between.
func _hum_phase(t: float) -> float:
	var second := floori(t)
	var jitter := lerpf(_unit_hash(second), _unit_hash(second + 1), _ease_sine(t - second))
	return jitter * HUM_JITTER * TAU


## A value in -1..1 from index, the same every run.
func _unit_hash(index: int) -> float:
	var h := (SEED * 73856093) ^ (index * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFF) / 65535.0 * 2.0 - 1.0


## Sway noise for one axis (see _noise) at the current time, about -1..1.
func _sway(axis: int) -> float:
	return _noise[axis].get_noise_1d(_time * SWAY_RATE)
