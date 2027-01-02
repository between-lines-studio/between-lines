@tool
class_name OfficeNoticeCard
extends VBoxContainer

@onready var _tag: OfficeTag = $Top/NewTag
@onready var _title: OfficeLabel = $Top/Title
@onready var _body: OfficeLabel = $Body
@onready var _date: OfficeLabel = $Date


## Takes an OfficeNoticesPanel entry. Call once the card is in the tree.
func show_entry(entry: Dictionary, large_text: bool) -> void:
	_tag.visible = bool(entry.get("is_new", false))
	_tag.set_large_text(large_text)
	_title.text = str(entry.get("title", ""))
	_body.text = str(entry.get("body", ""))
	_body.visible = not _body.text.is_empty()
	_date.text = str(entry.get("date", ""))
	_date.visible = not _date.text.is_empty()
