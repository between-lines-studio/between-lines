class_name ProfileConfig
extends RefCounted

## Type-checked reads from a profile's ConfigFile. A missing value, or one of the wrong
## type, gives the fallback, so a hand-edited or damaged file never crashes the menu.


static func read_string(file: ConfigFile, section: String, key: String, fallback: String) -> String:
	var value: Variant = file.get_value(section, key, fallback)
	if value is String:
		var text: String = value
		return text
	return fallback


static func read_bool(file: ConfigFile, section: String, key: String, fallback: bool) -> bool:
	var value: Variant = file.get_value(section, key, fallback)
	if value is bool:
		var flag: bool = value
		return flag
	return fallback


static func read_int(file: ConfigFile, section: String, key: String, fallback: int) -> int:
	var value: Variant = file.get_value(section, key, fallback)
	if value is int or value is float:
		var number: float = value
		return roundi(number)
	return fallback


## A count that can't be negative.
static func read_count(file: ConfigFile, section: String, key: String) -> int:
	return maxi(read_int(file, section, key, 0), 0)


static func read_strings(file: ConfigFile, section: String, key: String) -> PackedStringArray:
	var value: Variant = file.get_value(section, key, PackedStringArray())
	if value is PackedStringArray:
		return value
	if value is Array:
		var strings := PackedStringArray()
		for item: Variant in value:
			if item is String:
				strings.append(item)
		return strings
	return PackedStringArray()
