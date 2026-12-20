class_name OfficeDirectoryBand
extends Control

## The floor directory's decorative strips (level_map.md, Components): a chapter band
## ("CH 1 · LOBBY" in tape caps, then a 1 px paper_edge rule to the end of the line), the
## roof cap above the top chapter and the "GROUND · ENTRANCE" strip under floor 1. None of
## them takes focus or the mouse, and none carries text for assistive tech: the floor tiles
## and the floor card say everything they say.

enum Kind { CHAPTER, ROOF, GROUND }

const CHAPTER_HEIGHT := 40.0
const LARGE_TEXT_CHAPTER_HEIGHT := 44.0
const ROOF_HEIGHT := 32.0
const GROUND_HEIGHT := 40.0
const CHAPTER_TEXT_SIZE := 14
const GROUND_TEXT_SIZE := 13
## The chapter text's baseline sits this far above the band's bottom.
const CHAPTER_BASELINE_FROM_BOTTOM := 12.0
const RULE_GAP := 10.0
const RULE_WIDTH := 1.0
const ROOF_RADIUS := 10
const GROUND_TEXT := "GROUND · ENTRANCE"

var kind := Kind.CHAPTER
var chapter := 0
var _large_text := false
var _font: Font
var _font_size := -1


static func create(band_kind: Kind, chapter_number: int = 0) -> OfficeDirectoryBand:
	var band := OfficeDirectoryBand.new()
	band.kind = band_kind
	band.chapter = chapter_number
	band.name = (
		"Chapter%dBand" % chapter_number
		if band_kind == Kind.CHAPTER
		else ("Roof" if band_kind == Kind.ROOF else "Ground")
	)
	return band


## "CH 1 · LOBBY"
static func chapter_text(chapter_number: int) -> String:
	return "CH %d · %s" % [chapter_number, FloorDirectory.chapter_short(chapter_number)]


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	_update_height()


func set_large_text(enabled: bool) -> void:
	_large_text = enabled
	_update_height()
	queue_redraw()


func band_text() -> String:
	match kind:
		Kind.CHAPTER:
			return chapter_text(chapter)
		Kind.GROUND:
			return GROUND_TEXT
	return ""


func _update_height() -> void:
	match kind:
		Kind.CHAPTER:
			custom_minimum_size.y = LARGE_TEXT_CHAPTER_HEIGHT if _large_text else CHAPTER_HEIGHT
		Kind.ROOF:
			custom_minimum_size.y = ROOF_HEIGHT
		Kind.GROUND:
			custom_minimum_size.y = GROUND_HEIGHT


func _draw() -> void:
	match kind:
		Kind.ROOF:
			var roof := StyleBoxFlat.new()
			roof.bg_color = OfficeUiStyle.KRAFT_DARK
			roof.corner_radius_top_left = ROOF_RADIUS
			roof.corner_radius_top_right = ROOF_RADIUS
			roof.anti_aliasing = true
			draw_style_box(roof, Rect2(Vector2.ZERO, size))
		Kind.GROUND:
			var ground := StyleBoxFlat.new()
			ground.bg_color = OfficeUiStyle.SIDEBAR_EDGE
			draw_style_box(ground, Rect2(Vector2.ZERO, size))
			var font := _band_font(GROUND_TEXT_SIZE, OfficeUiStyle.BODY_FONT)
			var text_size := OfficeUiStyle.text_size(GROUND_TEXT_SIZE, _large_text)
			var width := (
				font.get_string_size(GROUND_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
			)
			var baseline := (size.y - font.get_height(text_size)) * 0.5 + font.get_ascent(text_size)
			draw_string(
				font,
				Vector2((size.x - width) * 0.5, baseline),
				GROUND_TEXT,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				text_size,
				OfficeUiStyle.HINT_TEXT
			)
		_:
			var font := _band_font(CHAPTER_TEXT_SIZE, OfficeUiStyle.DISPLAY_FONT)
			var text_size := OfficeUiStyle.text_size(CHAPTER_TEXT_SIZE, _large_text)
			var text := band_text()
			var baseline := size.y - CHAPTER_BASELINE_FROM_BOTTOM
			draw_string(
				font,
				Vector2(0.0, baseline),
				text,
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				text_size,
				OfficeUiStyle.TAPE
			)
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, text_size).x
			# The rule runs through the middle of the capitals.
			var rule_y := roundf(baseline - font.get_ascent(text_size) * 0.35) + 0.5
			if width + RULE_GAP < size.x:
				draw_line(
					Vector2(width + RULE_GAP, rule_y),
					Vector2(size.x, rule_y),
					OfficeUiStyle.PAPER_EDGE,
					RULE_WIDTH
				)


func _band_font(base_size: int, base: Font) -> Font:
	var text_size := OfficeUiStyle.text_size(base_size, _large_text)
	if _font == null or _font_size != text_size:
		_font_size = text_size
		_font = OfficeUiStyle.bold(base, text_size, true)
	return _font
