class_name LiftFloors
extends RefCounted

## The lift's floor arithmetic (docs/ux/level_map.md, "Lift ride"): which values the header
## indicator steps through, how a floor reads on it, and how high the view outside sits.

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
	var steps := mini(target, MAX_INDICATOR_VALUES - 1)
	for step: int in range(1, steps + 1):
		values.append(str(int(floor(float(target) * step / steps))))
	return values


## "B1" for floor 25, else the floor number.
static func floor_text(floor_number: int) -> String:
	return BASEMENT_TEXT if floor_number == BASEMENT_FLOOR else str(floor_number)


## How high above the street the car is at a floor, in metres; below 0 for the basement.
static func outside_height_for(floor_number: int) -> float:
	if floor_number == BASEMENT_FLOOR:
		return -BASEMENT_DEPTH
	return floor_number * FLOOR_HEIGHT
