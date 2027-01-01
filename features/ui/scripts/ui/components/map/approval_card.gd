class_name ApprovalCard
extends PanelContainer

## How many floors are approved, with one spot per floor in its topic's colour. A spot fills in
## when its floor is approved.

@onready var _count: Label = %Count
@onready var _spots: GridContainer = %Spots


func show_progress(profile: PlayerProfile) -> void:
	_count.text = "%d/%d" % [LevelProgress.approved_count(profile), FloorDirectory.count()]
	for index in _spots.get_child_count():
		var spot: Panel = _spots.get_child(index)
		var approved := LevelProgress.is_approved(profile, index + 1)
		spot.theme_type_variation = &"SpotFilled" if approved else &"SpotEmpty"
