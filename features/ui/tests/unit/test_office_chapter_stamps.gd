extends SceneTree

## Headless test for the welcome card's chapter stamps. Run it by hand:
##   godot --headless --path . -s res://features/ui/tests/unit/test_office_chapter_stamps.gd

var _failures := 0


func _initialize() -> void:
	var empty := OfficeChapterStamps.chapter_counts(null)
	var floors := 0
	for count: Vector2i in empty:
		_check(count.x == 0, "nothing is approved without a profile")
		floors += count.y
	_check(floors == FloorDirectory.count(), "every floor belongs to one chapter")

	var profile := PlayerProfile.create("T01", PlayerProfile.Language.PYTHON, 0)
	for floor_number: int in range(1, FloorDirectory.chapter_last_floor(1) + 2):
		LevelProgress.mark_approved(profile, floor_number)
	var counts := OfficeChapterStamps.chapter_counts(profile)
	_check(counts[0].x == counts[0].y, "chapter 1 is finished")
	_check(counts[1].x == 1, "chapter 2 has one approved floor")
	_check(counts[2].x == 0, "chapter 3 has none")

	print("Chapter stamps test: %s" % ("PASS" if _failures == 0 else "FAIL"))
	quit(_failures)


func _check(passed: bool, what: String) -> void:
	if not passed:
		_failures += 1
		printerr("FAILED: ", what)
