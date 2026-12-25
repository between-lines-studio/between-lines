@tool
class_name OfficeFloorRecordRow
extends VBoxContainer

@onready var _glyph: OfficeIconView = $Top/StateGlyph
@onready var _title: OfficeLabel = $Top/Title
@onready var _state: OfficeLabel = $Top/State
@onready var _details: OfficeLabel = $Details


## Call once the row is in the tree.
func show_record(record: ProfileFloorRecord, large_text: bool) -> void:
	_glyph.icon_id = OfficeIcons.CHECK if record.approved else OfficeIcons.OPEN_DOT
	_glyph.custom_minimum_size = (
		Vector2.ONE * OfficeUiStyle.text_size(_title.base_size, large_text)
	)
	_title.text = record.title if not record.title.is_empty() else String(record.floor_id)
	_state.text = "APPROVED" if record.approved else "IN PROGRESS"
	var details := PackedStringArray(
		[
			OfficeProfileFile.count_text(record.attempts, "attempt", "attempts"),
			OfficeProfileFile.count_text(record.hints_used, "hint", "hints"),
		]
	)
	match record.first_prediction:
		ProfileFloorRecord.Prediction.CORRECT:
			details.append("first guess right")
		ProfileFloorRecord.Prediction.WRONG:
			details.append("first guess missed")
	# Plain time on the floor, never rated or compared.
	details.append("%s on floor" % ProfileStats.time_text(record.seconds_on_floor))
	_details.text = " · ".join(details)
