class_name LiftFloors
extends RefCounted

## The lift's floor arithmetic (docs/ux/level_map.md, "Lift ride" and "Lift backdrop and arrival
## intro"): which values the header indicator steps through, how a floor reads on it, which way
## the car goes, and how high the view outside sits. Pure functions, shared by LiftRide and the
## UI that drives it; nothing here touches a scene.

## Indicator values shown, the start and the target included.
const MAX_INDICATOR_VALUES := 8
## Metres between floors, and how far the view sinks for the basement: deep enough that the
## window shows only ground.
const FLOOR_HEIGHT := 3.0
const BASEMENT_DEPTH := 24.0
const GROUND_TEXT := "G"
const BASEMENT_TEXT := "B1"
const BASEMENT_FLOOR := 25


## The indicator's values from G to target: at most MAX_INDICATOR_VALUES, evenly spaced,
## rounded down. Floor 3: G 1 2 3. Floor 24: G 3 6 10 13 17 20 24. Floor 25 (B1): G B1.
static func indicator_values(target: int) -> PackedStringArray:
	var values := PackedStringArray([GROUND_TEXT])
	if target == BASEMENT_FLOOR:
		values.append(BASEMENT_TEXT)
		return values
	if target <= 0:
		return values
	var steps := mini(target, MAX_INDICATOR_VALUES - 1)
	for step: int in range(1, steps + 1):
		values.append(str(int(floor(float(target) * step / steps))))
	return values


## The indicator's values from one floor to another, like indicator_values(): at most
## MAX_INDICATOR_VALUES, evenly spaced by level and rounded toward from_floor. Levels put B1
## below G, so 3 to B1 reads 3 2 1 G B1. The same floor gives just that floor.
static func indicator_values_between(from_floor: int, to_floor: int) -> PackedStringArray:
	var values := PackedStringArray([level_text(level_of(from_floor))])
	var from_level := level_of(from_floor)
	var distance := level_of(to_floor) - from_level
	if distance == 0:
		return values
	var steps := mini(absi(distance), MAX_INDICATOR_VALUES - 1)
	for step: int in range(1, steps):
		var moved := int(floor(float(absi(distance)) * step / steps))
		values.append(level_text(from_level + signi(distance) * moved))
	values.append(level_text(level_of(to_floor)))
	return values


## Where the car stops for a floor, counted in storeys from G: the basement (B1) is -1.
static func level_of(floor_number: int) -> int:
	return -1 if floor_number == BASEMENT_FLOOR else floor_number


## What the indicator shows passing a level: G for 0, B1 below it, else the number.
static func level_text(level: int) -> String:
	if level == 0:
		return GROUND_TEXT
	if level < 0:
		return BASEMENT_TEXT
	return str(level)


## "B1" for floor 25, else the floor number.
static func floor_text(floor_number: int) -> String:
	return BASEMENT_TEXT if floor_number == BASEMENT_FLOOR else str(floor_number)


## Whether the ride goes down (only to B1).
static func goes_down(floor_number: int) -> bool:
	return floor_number == BASEMENT_FLOOR


## How high above the street the car is at a floor, in metres; below 0 for the basement.
static func outside_height_for(floor_number: int) -> float:
	if floor_number == BASEMENT_FLOOR:
		return -BASEMENT_DEPTH
	return floor_number * FLOOR_HEIGHT


## "Lift ride to Floor 12, Records Update."
static func accessible_name_for(floor_number: int) -> String:
	return "Lift ride to Floor %d, %s." % [floor_number, FloorDirectory.title_for(floor_number)]
