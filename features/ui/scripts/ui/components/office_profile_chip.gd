@tool
class_name OfficeProfileChip
extends OfficePaperButton

## The top bar's profile chip: the avatar, who is clocked in ("E01 · PYTHON") and a chevron
## that points down, or up while the profile drop-down is open. It is a secondary paper
## button, so it has the same hover, pressed and focus states; the avatar and chevron sink
## with the caption. It only shows what it is given.

enum Mode {
	## Someone is clocked in; the caption is their code and language.
	CLOCKED_IN,
	## Nobody is clocked in but profiles exist; the caption is CLOCK IN.
	CLOCK_IN,
	## There are no profiles yet: a plus avatar, CLOCK IN and no chevron.
	FIRST_PROFILE,
}

const HEIGHT := 40.0
const CHIP_TEXT_SIZE := 16
const MIN_WIDTH := 160.0
const MAX_WIDTH := 300.0
const AVATAR_PADDING := 6.0
const AVATAR_GAP := 8.0
const CHEVRON_SIZE := 12.0
const CHEVRON_GAP := 8.0
const CHEVRON_PADDING := 10.0
## Right padding when there is no chevron.
const PLAIN_PADDING := 12.0

var _mode := Mode.CLOCK_IN
var _open := false


func _ready() -> void:
	text_size = CHIP_TEXT_SIZE
	custom_minimum_size.y = HEIGHT
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	# One line; past MAX_WIDTH the caption ends in an ellipsis.
	clip_text = true
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	super()
	_fit_width()


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_fit_width()


func set_profile(caption: String, mode: Mode) -> void:
	text = caption
	_mode = mode
	_update_content_margins()
	_fit_width()


func mode() -> Mode:
	return _mode


## The drop-down is open: the chevron points up.
func set_open(open: bool) -> void:
	_open = open
	queue_redraw()


func is_open() -> bool:
	return _open


func has_chevron() -> bool:
	return _mode != Mode.FIRST_PROFILE


func avatar_icon() -> StringName:
	return OfficeIcons.PLUS if _mode == Mode.FIRST_PROFILE else OfficeIcons.PERSON


func chevron_icon() -> StringName:
	return OfficeIcons.CHEVRON_UP if _open else OfficeIcons.CHEVRON_DOWN


func content_margins() -> Vector2:
	var left := AVATAR_PADDING + OfficeAvatar.diameter_for(is_large_text()) + AVATAR_GAP
	var right := CHEVRON_PADDING + CHEVRON_SIZE + CHEVRON_GAP if has_chevron() else PLAIN_PADDING
	return Vector2(left, right)


func _draw_extra() -> void:
	var diameter := OfficeAvatar.diameter_for(is_large_text())
	var centre := Vector2(AVATAR_PADDING + diameter * 0.5, size.y * 0.5 + sink())
	OfficeAvatar.draw_avatar(self, centre, diameter, avatar_icon())
	if has_chevron():
		var chevron := Rect2(
			size.x - CHEVRON_PADDING - CHEVRON_SIZE,
			(size.y - CHEVRON_SIZE) * 0.5 + sink(),
			CHEVRON_SIZE,
			CHEVRON_SIZE
		)
		draw_texture_rect(icon_texture(chevron_icon()), chevron, false, content_color())


## As wide as the caption needs, from MIN_WIDTH to MAX_WIDTH.
func _fit_width() -> void:
	var font := get_theme_font(&"font")
	var font_size := get_theme_font_size(&"font_size")
	var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var margins := content_margins()
	custom_minimum_size.x = clampf(ceilf(text_width + margins.x + margins.y), MIN_WIDTH, MAX_WIDTH)


## "E01 · PYTHON", or CLOCK IN with nobody clocked in.
static func caption_for(profile: PlayerProfile) -> String:
	return "CLOCK IN" if profile == null else OfficeProfileDropDown.profile_caption(profile)


static func mode_for(profile: PlayerProfile, profile_count: int) -> Mode:
	if profile != null:
		return Mode.CLOCKED_IN
	return Mode.CLOCK_IN if profile_count > 0 else Mode.FIRST_PROFILE


static func accessible_name_for(profile: PlayerProfile) -> String:
	if profile == null:
		return "Clock in: pick or make a profile."
	return (
		"Profile: %s, %s. Open the profile list."
		% [profile.display_code(), profile.language_name()]
	)


## Stands in for the drop-down's on-shift card.
static func description_for(profile: PlayerProfile) -> String:
	if profile == null:
		return "Nobody is clocked in."
	return (
		"On shift: %s, %s. %s."
		% [
			profile.display_code(),
			profile.language_name(),
			OfficeProfileDropDown.record_line(profile),
		]
	)
