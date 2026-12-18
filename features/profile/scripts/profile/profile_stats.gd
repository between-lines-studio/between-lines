class_name ProfileStats
extends RefCounted

## Summary numbers worked out from a profile's floor records. Counts only: there are no
## points, ranks or ratings, so nothing here scores the player.


static func floors_played(profile: PlayerProfile) -> int:
	return profile.floor_records.size()


static func floors_approved(profile: PlayerProfile) -> int:
	var count := 0
	for record: ProfileFloorRecord in profile.floor_records.values():
		if record.approved:
			count += 1
	return count


## True when the profile has played a floor it has not had approved yet, so there is
## something to resume. False for no profile, no floors, or every played floor approved.
static func has_unfinished_floor(profile: PlayerProfile) -> bool:
	if profile == null:
		return false
	return floors_played(profile) > floors_approved(profile)


static func attempts(profile: PlayerProfile) -> int:
	var total := 0
	for record: ProfileFloorRecord in profile.floor_records.values():
		total += record.attempts
	return total


static func hints_used(profile: PlayerProfile) -> int:
	var total := 0
	for record: ProfileFloorRecord in profile.floor_records.values():
		total += record.hints_used
	return total


## Floors where the player made a first prediction.
static func predictions_made(profile: PlayerProfile) -> int:
	var count := 0
	for record: ProfileFloorRecord in profile.floor_records.values():
		if record.first_prediction != ProfileFloorRecord.Prediction.NONE:
			count += 1
	return count


## Floors where the player's first prediction was right.
static func predictions_correct(profile: PlayerProfile) -> int:
	var count := 0
	for record: ProfileFloorRecord in profile.floor_records.values():
		if record.first_prediction == ProfileFloorRecord.Prediction.CORRECT:
			count += 1
	return count


static func terms_met(profile: PlayerProfile) -> int:
	return profile.notebook_terms.size()


## Plain time for the floor record, rounded to whole minutes: "Under 1 min", "6 min",
## "1 h 5 min". Never compared or rated.
static func time_text(seconds: int) -> String:
	var minutes := roundi(seconds / 60.0)
	if minutes < 1:
		return "Under 1 min"
	if minutes < 60:
		return "%d min" % minutes
	return "%d h %d min" % [minutes / 60, minutes % 60]
