class_name OfficeProfileCard
extends PanelContainer

## The title screen's welcome card: who is clocked in, floors approved, the next floor and a
## stamp per chapter. Everything comes from the PlayerProfile. It only shows information;
## the profile chip in the top bar does the switching.

@onready var _greeting: Label = %Greeting
@onready var _language: Label = %Language
@onready var _progress: ProgressBar = %Progress
@onready var _approved: Label = %Approved
@onready var _next_floor: Label = %NextFloor
@onready var _stamps_heading: Label = %StampsHeading
@onready var _stamps: OfficeChapterStamps = %Stamps


func _ready() -> void:
	# The scene already has this look; style_text records it so large_text can rescale it.
	var body := OfficeUiStyle.BODY_FONT
	OfficeUiStyle.style_text(_greeting, OfficeUiStyle.DISPLAY_FONT, 22)
	OfficeUiStyle.style_text(_language, body, 15)
	OfficeUiStyle.style_text(_approved, body, 15)
	OfficeUiStyle.style_text(_next_floor, body, 16)
	OfficeUiStyle.style_text(_stamps_heading, OfficeUiStyle.DISPLAY_FONT, 14, true)
	minimum_size_changed.connect(_shrink, CONNECT_DEFERRED)
	set_profile(null)


## profile is null while nobody is clocked in.
func set_profile(profile: PlayerProfile) -> void:
	if profile == null:
		_greeting.text = "Welcome to ByteWorks!"
		_language.text = "Nobody is clocked in."
	else:
		_greeting.text = (
			"Welcome back, %s!" % profile.display_code() if profile.has_code() else "Welcome back!"
		)
		_language.text = profile.language_name()
	var approved := LevelProgress.approved_count(profile)
	_progress.max_value = FloorDirectory.count()
	_progress.value = approved
	_approved.text = "%d of %d floors approved" % [approved, FloorDirectory.count()]
	var next_floor := LevelProgress.next_floor(profile)
	_next_floor.text = (
		"Next up: Floor %02d · %s" % [next_floor, FloorDirectory.title_for(next_floor)]
		if next_floor > 0
		else "Every open floor is approved."
	)
	_stamps.set_counts(OfficeChapterStamps.chapter_counts(profile))


func set_large_text(enabled: bool) -> void:
	OfficeUiStyle.apply_large_text(self, enabled)
	_stamps.set_large_text(enabled)


## A wrapped label is very tall until it has its width, and a control never shrinks by itself.
func _shrink() -> void:
	size.y = 0.0
