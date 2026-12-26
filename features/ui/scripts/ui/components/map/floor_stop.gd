@tool
class_name FloorStop
extends Control

## One floor on the level map with its four challenges, C1 to C4. floor_stop.tscn has the
## challenges on the left and floor_stop_right.tscn on the right. Each state's look is a style
## in level_map_theme.tres (FloorOpen, ChallengeOpen, BadgeOpen); this script only picks it.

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

var state := State.LOCKED

## The floor's button, then C1 to C4.
@onready var buttons: Array[Button] = [$Floor, $C1, $C2, $C3, $C4]


# This also runs in the editor (@tool), so the board shows the real floor numbers there.
func _ready() -> void:
	$Floor.text = "%02d" % floor_number


func show_state(new_state: State) -> void:
	state = new_state
	var style := STYLE_NAMES[state]
	var state_word := style.capitalize().to_lower()
	$Badge.theme_type_variation = "Badge" + style
	$NextUpFlag.visible = state == State.NEXT_UP
	for index: int in buttons.size():
		var button := buttons[index]
		button.theme_type_variation = ("Challenge" if index > 0 else "Floor") + style
		var title := "C%d" % index if index > 0 else FloorDirectory.title_for(floor_number)
		button.accessibility_name = "Floor %d, %s, %s" % [floor_number, title, state_word]


func can_enter() -> bool:
	return state != State.LOCKED and state != State.NOT_READY


func _on_button_focused(challenge: int) -> void:
	selected.emit(challenge)


# A click only selects; GO TO FLOOR enters. Enter and controller A enter straight away.
func _on_button_pressed() -> void:
	if not OfficeUiStyle.pointer_mode():
		confirmed.emit()
