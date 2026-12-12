class_name ProfileNotice
extends RefCounted

## One message in the active profile's inbox tray, shown in the main menu's notices panel.
## No notice source exists yet, so nothing creates these outside tests. Kept in memory only
## until a source, and with it persistence, is decided.

## Longest title the notices panel lays out on one line.
const MAX_TITLE_LENGTH := 32
## Longest body the notices panel lays out.
const MAX_BODY_LENGTH := 90

var id: StringName
var title := ""
var body := ""
var created_unix := 0
var read := false


static func create(
	notice_id: StringName, notice_title: String, notice_body: String, now_unix: int
) -> ProfileNotice:
	var notice := ProfileNotice.new()
	notice.id = notice_id
	notice.title = notice_title
	notice.body = notice_body
	notice.created_unix = now_unix
	return notice


## True when the notice has an id and a title, and its copy fits the panel.
func is_valid() -> bool:
	if String(id).is_empty() or title.strip_edges().is_empty():
		return false
	return title.length() <= MAX_TITLE_LENGTH and body.length() <= MAX_BODY_LENGTH
