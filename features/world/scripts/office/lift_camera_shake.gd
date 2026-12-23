class_name LiftCameraShake
extends RefCounted

## The lift camera's shake (docs/ux/level_map.md, "Lift backdrop and arrival intro", Shake): the
## idle layers while the car is parked behind the floor directory, the travel layers while it
## moves, and the start and stop jolts. advance() steps its own clock, so pausing is not
## calling it, and a fixed seed makes every run the same. It only computes the offset; LiftRide
## writes it to ShakePivot. Offsets are local to the pivot: x right, y up, in metres; rotation
## in degrees as pitch (x), yaw (y) and roll (z).

## The Shake table, travel layers. Translation in mm, rotation in degrees.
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
## The idle layers: the travel sway at half amplitude and half rate, the hum at 40%, bumps at
## half strength every IDLE_BUMP_GAP_MIN-MAX seconds.
const IDLE_SWAY_RATE := 0.6
const IDLE_SWAY_GAIN := 0.5
const IDLE_HUM_GAIN := 0.4
const IDLE_BUMP_GAIN := 0.5
const IDLE_BUMP_GAP_MIN := 2.5
const IDLE_BUMP_GAP_MAX := 5.0
const IDLE_FADE_IN := 0.5
const IDLE_FADE_OUT := 0.25
## Hard caps, applied to the summed layers every sample.
const MAX_ROTATION := 0.35
const MAX_TRANSLATION_MM := 6.0
const IDLE_MAX_ROTATION := 0.15
const IDLE_MAX_TRANSLATION_MM := 2.0
## A spring's envelope has decayed to this share of its start at its settle time; after it,
## the spring is exactly zero.
const SETTLED_SHARE := 0.05
const DEFAULT_SEED := 20261223


## One sampled offset: position in metres, rotation in degrees (pitch x, yaw y, roll z).
class Offset:
	var position := Vector3.ZERO
	var rotation := Vector3.ZERO

	func _init(p_position := Vector3.ZERO, p_rotation := Vector3.ZERO) -> void:
		position = p_position
		rotation = p_rotation

	func is_zero() -> bool:
		return position.is_zero_approx() and rotation.is_zero_approx()


## What window_has_focus() reports without a display (headless runs and tests).
static var headless_has_focus := true

var _seed := DEFAULT_SEED
var _time := 0.0
var _rng := RandomNumberGenerator.new()
## Sway noise per axis: x, y (translation), then pitch, yaw, roll.
var _noise: Array[FastNoiseLite] = []
## -1 while not travelling, else the clock time travel started and how long it lasts.
var _travel_start := -1.0
var _travel_duration := 0.0
## Springs running now: each {start, hz, settle, y_mm, pitch}.
var _springs: Array[Dictionary] = []
## Travel bump times still to fire, on this clock.
var _travel_bumps: Array[float] = []
var _idle_gain := 0.0
var _idle_from := 0.0
var _idle_to := 0.0
var _idle_fade_start := 0.0
var _idle_fade_time := 0.0
var _next_idle_bump := INF
var _idle_bump_start := -INF
var _last := Offset.new()


func _init(seed_value: int = DEFAULT_SEED) -> void:
	_seed = seed_value
	_rng.seed = seed_value
	for axis: int in 5:
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
		noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		noise.frequency = 1.0
		noise.seed = seed_value + axis * 101
		_noise.append(noise)


## A damped spring's response to one kick: 0 at t = 0, a peak of amplitude soon after, then
## swinging back and decaying to SETTLED_SHARE of its envelope at settle; 0 from settle on.
static func spring(t: float, hz: float, settle: float, amplitude: float) -> float:
	if t <= 0.0 or t >= settle:
		return 0.0
	var decay := log(1.0 / SETTLED_SHARE) / settle
	var omega := TAU * hz
	var peak_t := atan(omega / decay) / omega
	var peak := exp(-decay * peak_t) * sin(omega * peak_t)
	return amplitude * exp(-decay * t) * sin(omega * t) / peak


## Sway and hum gain during travel: 0 -> 1 over ENVELOPE_RISE after the start, 1 -> 0 over the
## last ENVELOPE_FALL before the end (sine), 0 outside the travel.
static func envelope(t: float, duration: float) -> float:
	if t <= 0.0 or t >= duration:
		return 0.0
	var rise := ease_sine(t / ENVELOPE_RISE)
	var fall := ease_sine((duration - t) / ENVELOPE_FALL)
	return minf(rise, fall)


## TRANS_SINE in-out on 0..1, clamped.
static func ease_sine(x: float) -> float:
	var clamped := clampf(x, 0.0, 1.0)
	return 0.5 - 0.5 * cos(PI * clamped)


## Whether node's window has focus, so the shake and its tweens run (they pause when it doesn't).
## A headless run has no real focus and reports headless_has_focus.
static func window_has_focus(node: Node) -> bool:
	if DisplayServer.get_name() == "headless" or not node.is_inside_tree():
		return headless_has_focus
	return node.get_window().has_focus()


## The offset with each rotation axis inside ±max_degrees and the translation no longer than
## max_mm.
static func clamp_offset(offset: Offset, max_mm: float, max_degrees: float) -> Offset:
	var position := offset.position.limit_length(max_mm * 0.001)
	var rotation := offset.rotation.clamp(Vector3.ONE * -max_degrees, Vector3.ONE * max_degrees)
	return Offset.new(position, rotation)


## Bump times in a travel of duration, drawn from rng: each a random gap of
## BUMP_GAP_MIN-MAX after the one before (the first after the start), dropped when within
## BUMP_CLEARANCE of the start or end jolt.
static func travel_bump_times(rng: RandomNumberGenerator, duration: float) -> Array[float]:
	var times: Array[float] = []
	var t := 0.0
	while true:
		t += rng.randf_range(BUMP_GAP_MIN, BUMP_GAP_MAX)
		if t > duration - BUMP_CLEARANCE:
			break
		if t >= BUMP_CLEARANCE:
			times.append(t)
	return times


## A value in -1..1 from (seed, index), the same every run.
static func unit_hash(seed_value: int, index: int) -> float:
	var h := (seed_value * 73856093) ^ (index * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFF) / 65535.0 * 2.0 - 1.0


## The hum's phase offset in radians at time t: a new jitter each second, eased between.
static func hum_phase(seed_value: int, t: float) -> float:
	var second := floori(t)
	var blend := ease_sine(t - second)
	var jitter := lerpf(unit_hash(seed_value, second), unit_hash(seed_value, second + 1), blend)
	return jitter * HUM_JITTER * TAU


## The car starts to move: the start jolt now, sway and hum under the envelope for duration.
## Idle layers stop at once, so the two never overlap.
func start_travel(duration: float) -> void:
	_set_idle_now(0.0)
	_travel_start = _time
	_travel_duration = duration
	_springs.append(_spring_at(START_JOLT_HZ, START_JOLT_SETTLE, START_JOLT_Y_MM, START_JOLT_PITCH))
	_travel_bumps.clear()
	for t: float in travel_bump_times(_rng, duration):
		_travel_bumps.append(_time + t)


## The car stops: travel layers off, the stop jolt now.
func stop_travel() -> void:
	_travel_start = -1.0
	_travel_bumps.clear()
	_springs.append(_spring_at(STOP_JOLT_HZ, STOP_JOLT_SETTLE, STOP_JOLT_Y_MM, STOP_JOLT_PITCH))


## Parked: the idle layers fade in over IDLE_FADE_IN.
func start_idle() -> void:
	if _travel_start >= 0.0:
		return
	_fade_idle(1.0, IDLE_FADE_IN)
	if _next_idle_bump == INF:
		_next_idle_bump = _time + _rng.randf_range(IDLE_BUMP_GAP_MIN, IDLE_BUMP_GAP_MAX)


## The UI starts to leave: the idle layers fade out over seconds.
func stop_idle(seconds: float = IDLE_FADE_OUT) -> void:
	_fade_idle(0.0, seconds)


## Everything off and zero at once (doors moving, skip, cancel, reduce_motion).
func reset() -> void:
	_travel_start = -1.0
	_travel_bumps.clear()
	_springs.clear()
	_set_idle_now(0.0)
	_next_idle_bump = INF
	_idle_bump_start = -INF
	_last = Offset.new()


## Whether any layer can still move the camera; when false the offset is zero for good.
func is_active() -> bool:
	return _travel_start >= 0.0 or not _springs.is_empty() or _idle_gain > 0.0 or _idle_to > 0.0


func is_travelling() -> bool:
	return _travel_start >= 0.0


func idle_gain() -> float:
	return _idle_gain


func time() -> float:
	return _time


func last_offset() -> Offset:
	return _last


## Steps the clock by delta and returns the clamped, summed offset.
func advance(delta: float) -> Offset:
	_time += delta
	_last = sample()
	return _last


## The clamped, summed offset at the current clock time.
func sample() -> Offset:
	_step_idle_gain()
	var idle := _idle_offset()
	var travel := _travel_offset()
	var total := Offset.new(idle.position + travel.position, idle.rotation + travel.rotation)
	return clamp_offset(total, MAX_TRANSLATION_MM, MAX_ROTATION)


func _travel_offset() -> Offset:
	var position := Vector3.ZERO
	var rotation := Vector3.ZERO
	if _travel_start >= 0.0:
		var t := _time - _travel_start
		var gain := envelope(t, _travel_duration)
		var sway := _sway(_time, SWAY_RATE)
		position += Vector3(sway.x * SWAY_TRANSLATION_MM.x, sway.y * SWAY_TRANSLATION_MM.y, 0.0)
		rotation += Vector3(
			sway.z * SWAY_ROTATION.x, sway.w * SWAY_ROTATION.y, _roll(_time, SWAY_RATE)
		)
		var hum := sin(TAU * HUM_HZ * _time + hum_phase(_seed, _time))
		position.y += hum * HUM_Y_MM
		rotation.x += hum * HUM_PITCH
		position *= gain
		rotation *= gain
		while not _travel_bumps.is_empty() and _travel_bumps[0] <= _time:
			var at: float = _travel_bumps.pop_front()
			_springs.append(
				{
					"start": at,
					"hz": BUMP_HZ,
					"settle": BUMP_SETTLE,
					"y": BUMP_Y_MM,
					"pitch": BUMP_PITCH
				}
			)
	var kept: Array[Dictionary] = []
	for kick: Dictionary in _springs:
		var since: float = _time - kick.start
		if since >= kick.settle:
			continue
		kept.append(kick)
		position.y += spring(since, kick.hz, kick.settle, kick.y)
		rotation.x += spring(since, kick.hz, kick.settle, kick.pitch)
	_springs = kept
	return Offset.new(position * 0.001, rotation)


func _idle_offset() -> Offset:
	if _idle_gain <= 0.0:
		return Offset.new()
	var sway := _sway(_time, IDLE_SWAY_RATE) * IDLE_SWAY_GAIN
	var position := Vector3(sway.x * SWAY_TRANSLATION_MM.x, sway.y * SWAY_TRANSLATION_MM.y, 0.0)
	var rotation := Vector3(
		sway.z * SWAY_ROTATION.x,
		sway.w * SWAY_ROTATION.y,
		_roll(_time, IDLE_SWAY_RATE) * IDLE_SWAY_GAIN
	)
	var hum := sin(TAU * HUM_HZ * _time + hum_phase(_seed, _time)) * IDLE_HUM_GAIN
	position.y += hum * HUM_Y_MM
	rotation.x += hum * HUM_PITCH
	if _time >= _next_idle_bump:
		_fire_idle_bump()
	var since := _time - _idle_bump_start
	position.y += spring(since, BUMP_HZ, BUMP_SETTLE, BUMP_Y_MM * IDLE_BUMP_GAIN)
	rotation.x += spring(since, BUMP_HZ, BUMP_SETTLE, BUMP_PITCH * IDLE_BUMP_GAIN)
	var offset := Offset.new(position * 0.001 * _idle_gain, rotation * _idle_gain)
	return clamp_offset(offset, IDLE_MAX_TRANSLATION_MM, IDLE_MAX_ROTATION)


func _fire_idle_bump() -> void:
	_idle_bump_start = _next_idle_bump
	_next_idle_bump += _rng.randf_range(IDLE_BUMP_GAP_MIN, IDLE_BUMP_GAP_MAX)


## Sway noise for x, y, pitch and yaw at time t, sampled at rate (Hz), each in about -1..1.
func _sway(t: float, rate: float) -> Vector4:
	var x := t * rate
	return Vector4(
		_noise[0].get_noise_1d(x),
		_noise[1].get_noise_1d(x),
		_noise[2].get_noise_1d(x),
		_noise[3].get_noise_1d(x)
	)


func _roll(t: float, rate: float) -> float:
	return _noise[4].get_noise_1d(t * rate) * SWAY_ROTATION.z


func _spring_at(hz: float, settle: float, y_mm: float, pitch: float) -> Dictionary:
	return {"start": _time, "hz": hz, "settle": settle, "y": y_mm, "pitch": pitch}


func _fade_idle(to: float, seconds: float) -> void:
	_step_idle_gain()
	if seconds <= 0.0:
		_set_idle_now(to)
		return
	_idle_from = _idle_gain
	_idle_to = to
	_idle_fade_start = _time
	_idle_fade_time = seconds


func _set_idle_now(gain: float) -> void:
	_idle_gain = gain
	_idle_from = gain
	_idle_to = gain
	_idle_fade_time = 0.0
	if gain <= 0.0:
		_next_idle_bump = INF


func _step_idle_gain() -> void:
	if _idle_fade_time <= 0.0:
		_idle_gain = _idle_to
	else:
		var progress := (_time - _idle_fade_start) / _idle_fade_time
		_idle_gain = lerpf(_idle_from, _idle_to, ease_sine(progress))
		if progress >= 1.0:
			_idle_fade_time = 0.0
			_idle_gain = _idle_to
	if _idle_gain <= 0.0 and _idle_to <= 0.0:
		_next_idle_bump = INF
