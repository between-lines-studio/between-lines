@tool
class_name FloorStop
extends Control

## One floor on the level map with four dots around it. When the floor is selected the dots open
## into its challenges, numbered 1 to 120 like the office memo. The movement is the "open"
## animation in the scene. floor_stop_left.tscn has the challenges on the left and
## floor_stop_right.tscn on the right. C1 is at the bottom, since the map climbs. Each state's
## look is a style in level_map_theme.tres (FloorOpen, ChallengeOpen, BadgeOpen); this script only
## picks it.

## A button took focus or was clicked: 0 is the floor itself, 1 to 4 a challenge.
signal selected(challenge: int)
## Enter or controller A was pressed on the floor or a challenge.
signal confirmed

enum State { LOCKED, OPEN, NEXT_UP, APPROVED, NOT_READY }

## The end of each state's style names in the theme.
const STYLE_NAMES: Array[String] = ["Locked", "Open", "NextUp", "Approved", "NotReady"]

@export_range(1, 30) var floor_number := 1
## The floor its branch starts from, or 0 for the lobby.
@export_range(0, 29) var came_from := 0

## The colour of what the floor teaches, as in the map's legend.
@export var topic_color := Color.WHITE

## How a floor in the fog looks: dimmed, without its challenges or badge.
@export var fog_tint: Color

var state := State.LOCKED
## The states of C1 to C4.
var challenge_states: Array[State] = []
## Too far ahead to show more than its number.
var is_fogged := false
var is_open := true

## The floor's button, then C1 to C4.
@onready var buttons: Array[Button] = [
	$Floor, $Challenges/C1, $Challenges/C2, $Challenges/C3, $Challenges/C4
]


# This also runs in the editor (@tool), so the board shows the real numbers there, with every
# floor open.
func _ready() -> void:
	$Floor.text = "%02d" % floor_number
	$Backing.self_modulate = topic_color
	_show_numbers()
	if not Engine.is_editor_hint():
		set_open(false, false)


## 1 to 120 across the game, as on the office memo: Floor 2's first challenge is 5.
func level_number(challenge: int) -> int:
	return LevelProgress.level_number(floor_number, challenge)


func set_open(open: bool, animated: bool) -> void:
	if open == is_open or (open and is_fogged):
		return
	is_open = open
	_show_numbers()
	# A closed floor's dots can be clicked, but the arrow keys skip them.
	for challenge: int in range(1, buttons.size()):
		buttons[challenge].focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
	if open:
		$Animation.play(&"open")
	else:
		$Animation.play_backwards(&"open")
	if not animated:
		$Animation.advance($Animation.current_animation_length)


## Where a button is once the floor is open. 0 is the floor itself.
func open_rect(challenge: int) -> Rect2:
	var rect := Rect2(buttons[challenge].position, buttons[challenge].size)
	if challenge > 0:
		rect.position += $Challenges.position
	return rect


func show_progress(new_state: State, new_challenge_states: Array[State], fogged: bool) -> void:
	state = new_state
	challenge_states = new_challenge_states
	is_fogged = fogged
	modulate = fog_tint if fogged else Color.WHITE
	$Challenges.visible = not fogged
	$Badge.visible = not fogged
	$Badge.theme_type_variation = "Badge" + STYLE_NAMES[state]
	$NextUpTag.visible = state == State.NEXT_UP
	for index: int in buttons.size():
		var button := buttons[index]
		var style := STYLE_NAMES[state_of(index)]
		var state_word := style.capitalize().to_lower()
		button.theme_type_variation = ("Challenge" if index > 0 else "Floor") + style
		if index > 0:
			var twig: Line2D = get_node("Challenges/Twig%d" % index)
			twig.default_color = button.get_theme_color(&"twig_color")
		var title := "Level %d" % level_number(index) if index > 0 else "Floor %d" % floor_number
		var room := FloorDirectory.title_for(floor_number)
		button.accessibility_name = "%s, %s, %s" % [title, room, state_word]
	_show_numbers()


## The state of a challenge, or of the floor itself for 0.
func state_of(challenge: int) -> State:
	return challenge_states[challenge - 1] if challenge > 0 else state


func can_enter(challenge: int = 0) -> bool:
	return state_of(challenge) not in [State.LOCKED, State.NOT_READY]


## Plays "approve" (the stamp lands) or "light_up" (the next floor brightens).
func play_moment(moment: StringName) -> void:
	$Moments.play(moment)


## Jumps to the end of the moment that is playing, if any.
func finish_moment() -> void:
	if $Moments.is_playing():
		$Moments.advance($Moments.current_animation_length)


func _show_numbers() -> void:
	for challenge: int in range(1, buttons.size()):
		var button := buttons[challenge]
		button.text = str(level_number(challenge)) if is_open else ""
		if not challenge_states.is_empty():
			button.get_node(^"Tick").visible = is_open and state_of(challenge) == State.APPROVED


func _on_button_focused(challenge: int) -> void:
	selected.emit(challenge)


# A click only selects; GO TO FLOOR enters. Enter and controller A enter straight away.
func _on_button_pressed(challenge: int) -> void:
	if not is_open:
		buttons[0].grab_focus()
		buttons[challenge].grab_focus()
	elif not OfficeUiStyle.pointer_mode():
		confirmed.emit()
