@tool
class_name BackdropWeather
extends Resource
## The paint colors and weather pieces for the cardboard backdrop behind the windows.
##
## Each weather has its own file in features/world/resources/office/weather/.
## The window backdrop (window_backdrop.gd) reads it and paints the backdrop.
##
## Colors are display colors (sRGB), exactly as picked in the color picker.
## Each color belongs to a role. A role matches a Blender material named
## "Backdrop_<Role>", for example "Backdrop_SkyHigh".

## Every role a weather can color. Each one is a material in window_backdrop_model.glb.
## The string and the cut cardboard edges keep their own colors.
const COLOR_ROLES: Array[String] = [
	"SkyHigh",
	"SkyMid",
	"SkyLow",
	"Sun",
	"Moon",
	"Star",
	"Cloud",
	"HillFar",
	"HillNear",
	"Ground",
	"Tree",
	"Trunk",
	"Bush",
	"Rain",
	"Snow",
]

@export_group("Sky")

## The top sheet of the painted sky.
@export var sky_high: Color = Color("6fa8d6"):
	set(value):
		sky_high = value
		emit_changed()

## The middle sheet of the painted sky.
@export var sky_mid: Color = Color("8fc0e0"):
	set(value):
		sky_mid = value
		emit_changed()

## The sheet just above the hills.
@export var sky_low: Color = Color("b8d8e8"):
	set(value):
		sky_low = value
		emit_changed()

@export var sun: Color = Color("f5c842"):
	set(value):
		sun = value
		emit_changed()

@export var moon: Color = Color("f0e6c0"):
	set(value):
		moon = value
		emit_changed()

@export var star: Color = Color("f5e6a8"):
	set(value):
		star = value
		emit_changed()

@export var cloud: Color = Color("f4ecd8"):
	set(value):
		cloud = value
		emit_changed()

@export_group("Land")

@export var hill_far: Color = Color("8fae86"):
	set(value):
		hill_far = value
		emit_changed()

@export var hill_near: Color = Color("6e9a62"):
	set(value):
		hill_near = value
		emit_changed()

@export var ground: Color = Color("5f8a55"):
	set(value):
		ground = value
		emit_changed()

## Tree tops.
@export var tree: Color = Color("4f7d48"):
	set(value):
		tree = value
		emit_changed()

@export var trunk: Color = Color("7a5236"):
	set(value):
		trunk = value
		emit_changed()

@export var bush: Color = Color("5a8a4e"):
	set(value):
		bush = value
		emit_changed()

@export_group("Weather pieces")

@export var rain: Color = Color("a8c0d8"):
	set(value):
		rain = value
		emit_changed()

@export var snow: Color = Color("fafcff"):
	set(value):
		snow = value
		emit_changed()

@export var show_sun: bool = true:
	set(value):
		show_sun = value
		emit_changed()

@export var show_moon: bool = false:
	set(value):
		show_moon = value
		emit_changed()

@export var show_stars: bool = false:
	set(value):
		show_stars = value
		emit_changed()

@export var show_rain: bool = false:
	set(value):
		show_rain = value
		emit_changed()

@export var show_snow: bool = false:
	set(value):
		show_snow = value
		emit_changed()

## Shows the cardboard lightning bolts. The weather's lighting scene flashes them
## with its own AnimationPlayer; without one they stay lit.
@export var show_lightning: bool = false:
	set(value):
		show_lightning = value
		emit_changed()


## Returns true when this weather has a color for [param role].
func has_color_for_role(role: String) -> bool:
	return role in COLOR_ROLES


## Returns the color for [param role], for example "SkyHigh" gives [member sky_high].
func color_for_role(role: String) -> Color:
	if not has_color_for_role(role):
		return Color.WHITE
	return get(role.to_snake_case())
