@tool
class_name CoworkerAvoidedLook
extends Resource

## A combination that random picks never put together, for instance because it would look
## like a named character. Hand-made picks may still make it.

## Why it is avoided. Only for whoever reads the catalogue.
@export var reason := "":
	set(value):
		reason = value
		resource_name = value
## The look is avoided when every trait listed here has one of its listed values. Traits are
## CoworkerLook keys ("hair", "shirt_colour") or "accessory", which means either accessory.
@export var traits: Dictionary[String, PackedStringArray] = {}


func involves(key: String) -> bool:
	return traits.has(key) or traits.has(CoworkerLook.slot_of(key))


func matches(picks: Dictionary[String, String]) -> bool:
	if traits.is_empty():
		return false
	for trait_key: String in traits:
		var values := traits[trait_key]
		var keys: Array[String] = [trait_key]
		if trait_key == "accessory":
			keys = CoworkerLook.ACCESSORY_KEYS
		if not keys.any(func(key: String) -> bool: return values.has(picks.get(key, ""))):
			return false
	return true
