@tool
class_name OfficeProfileRow
extends OfficePaperButton

const ROW_HEIGHT := 52.0
const LARGE_TEXT_ROW_HEIGHT := 61.0

var _least_height := ROW_HEIGHT

@onready var _margin: MarginContainer = $Margin
@onready var _avatar: OfficeAvatar = $Margin/Content/Avatar
@onready var _code: OfficeLabel = $Margin/Content/Lines/Code
@onready var _record: OfficeLabel = $Margin/Content/Lines/Record


func _ready() -> void:
	super()
	# A button can't size itself to its children.
	_margin.minimum_size_changed.connect(_fit)


static func height_for(large_text: bool) -> float:
	return LARGE_TEXT_ROW_HEIGHT if large_text else ROW_HEIGHT


## Call once the row is in the tree.
func show_profile(caption: String, record: String, large_text: bool) -> void:
	_code.text = caption
	_record.text = record
	_avatar.set_large_text(large_text)
	_least_height = height_for(large_text)
	_fit()


func _fit() -> void:
	custom_minimum_size.y = maxf(_least_height, _margin.get_combined_minimum_size().y)
