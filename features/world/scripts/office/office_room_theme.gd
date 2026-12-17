@tool
class_name OfficeRoomTheme
extends Resource
## The color set for one office floor.
##
## Each floor has its own theme file in
## features/world/resources/office/themes/. The room shell
## (office_room_shell.gd) reads these colors and paints the shared modules
## with them.
##
## Colors are display colors (sRGB), exactly as picked in the color picker.
## Each color belongs to a role. A role matches a Blender material named
## "Office_<Role>", for example "Office_Walls".

## Every role a theme can color. Each one must exist as a material in the
## shared modules.
const COLOR_ROLES: Array[String] = [
	"FloorGrout",
	"FloorTileDark",
	"FloorTileLight",
	"ThemeTrim",
	"Walls",
]

@export_group("Floor")

## The thin lines between floor tiles.
@export var floor_grout: Color = Color(0.45, 0.36, 0.26):
	set(value):
		floor_grout = value
		emit_changed()

## The darker tiles of the checker pattern.
@export var floor_tile_dark: Color = Color(0.42, 0.34, 0.24):
	set(value):
		floor_tile_dark = value
		emit_changed()

## The lighter tiles of the checker pattern.
@export var floor_tile_light: Color = Color(0.49, 0.40, 0.29):
	set(value):
		floor_tile_light = value
		emit_changed()

@export_group("Walls")

## The accent stripe and trim that give each floor its signature color.
@export var theme_trim: Color = Color(0.47, 0.57, 0.47):
	set(value):
		theme_trim = value
		emit_changed()

## The main wall color above the wooden wainscot.
@export var walls: Color = Color(0.90, 0.86, 0.78):
	set(value):
		walls = value
		emit_changed()


## Returns true when this theme has a color for [param role].
func has_color_for_role(role: String) -> bool:
	return role in COLOR_ROLES


## Returns the color for [param role], or white for an unknown role.
func color_for_role(role: String) -> Color:
	match role:
		"FloorGrout":
			return floor_grout
		"FloorTileDark":
			return floor_tile_dark
		"FloorTileLight":
			return floor_tile_light
		"ThemeTrim":
			return theme_trim
		"Walls":
			return walls
	return Color.WHITE
