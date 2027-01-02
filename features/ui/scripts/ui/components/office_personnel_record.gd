@tool
class_name OfficePersonnelRecord
extends HBoxContainer

## The staff ID card, stats and floor record of one profile.

const ROW_SCENE := preload("res://features/ui/scenes/ui/components/office_floor_record_row.tscn")
const ID_CARD_WIDTH := 196.0
const LARGE_TEXT_ID_CARD_WIDTH := 228.0
const RECORD_WIDTH := 440.0
const LARGE_TEXT_RECORD_WIDTH := 500.0
const STAT_COLUMNS := 3
const LARGE_TEXT_STAT_COLUMNS := 2
const LIST_GAP := 8
## Longer floor lists scroll, so the memo fits at 720 px.
const MAX_FLOOR_ROWS := 2
const FLOOR_ROW_HEIGHT := 44.0
const LARGE_TEXT_FLOOR_ROW_HEIGHT := 52.0

@onready var _id_card: PanelContainer = $IdCard
@onready var _code: OfficeLabel = $IdCard/Lines/Code
@onready var _language: OfficeLabel = $IdCard/Lines/Language
@onready var _since: OfficeLabel = $IdCard/Lines/Since
@onready var _last_in: OfficeLabel = $IdCard/Lines/LastIn
@onready var _record: VBoxContainer = $Record
@onready var _stats: GridContainer = $Record/Stats
@onready var _approved: OfficeStatCard = $Record/Stats/Approved
@onready var _attempts: OfficeStatCard = $Record/Stats/Attempts
@onready var _hints: OfficeStatCard = $Record/Stats/Hints
@onready var _guesses: OfficeStatCard = $Record/Stats/Guesses
@onready var _terms: OfficeStatCard = $Record/Stats/Terms
@onready var _no_floors: OfficeLabel = $Record/NoFloors
@onready var _short_list: VBoxContainer = $Record/Floors
@onready var _scroll: ScrollContainer = $Record/FloorScroll
@onready var _long_list: VBoxContainer = $Record/FloorScroll/Margin/Rows


func show_profile(profile: PlayerProfile, large_text: bool) -> void:
	_id_card.custom_minimum_size.x = LARGE_TEXT_ID_CARD_WIDTH if large_text else ID_CARD_WIDTH
	_record.custom_minimum_size.x = LARGE_TEXT_RECORD_WIDTH if large_text else RECORD_WIDTH
	_stats.columns = LARGE_TEXT_STAT_COLUMNS if large_text else STAT_COLUMNS
	_code.text = profile.display_code()
	_language.text = profile.language_name()
	_since.text = "Since %s" % OfficeProfileFile.date_text(profile.created_unix)
	_last_in.text = "Last in %s" % OfficeProfileFile.date_text(profile.last_played_unix)
	_show_stats(profile)
	_show_floors(profile.floor_records.values(), large_text)


func _show_stats(profile: PlayerProfile) -> void:
	var made := ProfileStats.predictions_made(profile)
	var correct := ProfileStats.predictions_correct(profile)
	var approved := ProfileStats.floors_approved(profile)
	var attempts := ProfileStats.attempts(profile)
	var hints := ProfileStats.hints_used(profile)
	var terms := ProfileStats.terms_met(profile)
	_approved.show_stat(str(approved), "floor approved" if approved == 1 else "floors approved")
	_attempts.show_stat(str(attempts), "attempt" if attempts == 1 else "attempts")
	_hints.show_stat(str(hints), "hint used" if hints == 1 else "hints used")
	_guesses.show_stat(
		"%d of %d" % [correct, made] if made > 0 else "none yet", "first guesses right"
	)
	_terms.show_stat(str(terms), "notebook term" if terms == 1 else "notebook terms")


func _show_floors(records: Array, large_text: bool) -> void:
	for list: VBoxContainer in [_short_list, _long_list]:
		for child: Node in list.get_children():
			list.remove_child(child)
			child.queue_free()
	var scrolls := records.size() > MAX_FLOOR_ROWS
	_no_floors.visible = records.is_empty()
	_short_list.visible = not records.is_empty() and not scrolls
	_scroll.visible = scrolls
	_scroll.scroll_vertical = 0
	var row_height := LARGE_TEXT_FLOOR_ROW_HEIGHT if large_text else FLOOR_ROW_HEIGHT
	_scroll.custom_minimum_size.y = MAX_FLOOR_ROWS * (row_height + LIST_GAP)
	for record: ProfileFloorRecord in records:
		var row: OfficeFloorRecordRow = ROW_SCENE.instantiate()
		(_long_list if scrolls else _short_list).add_child(row)
		row.show_record(record, large_text)
