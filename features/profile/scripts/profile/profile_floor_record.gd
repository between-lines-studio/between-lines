class_name ProfileFloorRecord
extends RefCounted

## What one profile has done on one floor. Gameplay fills it in through the profile once
## the run lifecycle exists; until then only tests and saved files create records.

enum Prediction { NONE, CORRECT, WRONG }

const PREDICTION_KEYS: Dictionary[Prediction, String] = {
	Prediction.NONE: "none",
	Prediction.CORRECT: "correct",
	Prediction.WRONG: "wrong",
}

var floor_id: StringName
## Shown in the floor record, for example "Floor 1 · The Big Report".
var title := ""
var approved := false
var attempts := 0
var hints_used := 0
## Whether the player's first prediction on this floor was right.
var first_prediction := Prediction.NONE
var seconds_on_floor := 0


static func create(id: StringName, floor_title: String) -> ProfileFloorRecord:
	var record := ProfileFloorRecord.new()
	record.floor_id = id
	record.title = floor_title
	return record


func write_to(file: ConfigFile, section: String) -> void:
	file.set_value(section, "title", title)
	file.set_value(section, "approved", approved)
	file.set_value(section, "attempts", attempts)
	file.set_value(section, "hints_used", hints_used)
	file.set_value(section, "first_prediction", PREDICTION_KEYS[first_prediction])
	file.set_value(section, "seconds_on_floor", seconds_on_floor)


## Reads the record in section. A value of the wrong type keeps its default.
static func read_from(file: ConfigFile, section: String, id: StringName) -> ProfileFloorRecord:
	var record := ProfileFloorRecord.create(id, "")
	record.title = ProfileConfig.read_string(file, section, "title", "")
	record.approved = ProfileConfig.read_bool(file, section, "approved", false)
	record.attempts = ProfileConfig.read_count(file, section, "attempts")
	record.hints_used = ProfileConfig.read_count(file, section, "hints_used")
	record.seconds_on_floor = ProfileConfig.read_count(file, section, "seconds_on_floor")
	var prediction := ProfileConfig.read_string(file, section, "first_prediction", "none")
	var found: Variant = PREDICTION_KEYS.find_key(prediction)
	if found != null:
		record.first_prediction = found
	return record
