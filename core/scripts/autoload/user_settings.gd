extends Node

## Player preferences that several features read live: the menu, the office characters and
## later the HUD. Registered as the UserSettings autoload, so it has no class_name. Every
## change is saved at once and announced with setting_changed; saved values load at startup.

signal setting_changed(key: StringName)

const SECTION := "settings"
const KEYS: Array[StringName] = [&"reduce_motion", &"large_text", &"music_volume", &"sfx_volume"]
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const MAX_VOLUME := 100

## Where settings are saved. Tests point it at a temporary file before adding the node.
var save_path := "user://settings.cfg"

## Figures hold their rest pose, coworkers stay home and UI animations become instant.
var reduce_motion := false:
	set(value):
		if reduce_motion != value:
			reduce_motion = value
			_changed(&"reduce_motion")
var large_text := false:
	set(value):
		if large_text != value:
			large_text = value
			_changed(&"large_text")
## 0 to 100, applied to the Music bus.
var music_volume := MAX_VOLUME:
	set(value):
		value = clampi(value, 0, MAX_VOLUME)
		if music_volume != value:
			music_volume = value
			_apply_volume(MUSIC_BUS, value)
			_changed(&"music_volume")
## 0 to 100, applied to the SFX bus.
var sfx_volume := MAX_VOLUME:
	set(value):
		value = clampi(value, 0, MAX_VOLUME)
		if sfx_volume != value:
			sfx_volume = value
			_apply_volume(SFX_BUS, value)
			_changed(&"sfx_volume")

var _loading := false


func _ready() -> void:
	load_settings()
	_apply_volume(MUSIC_BUS, music_volume)
	_apply_volume(SFX_BUS, sfx_volume)


## Reads save_path. A missing or unreadable file, or a value of the wrong type, keeps the
## current value. Volumes out of range are clamped. Loading never writes the file back.
func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(save_path) != OK:
		return
	_loading = true
	reduce_motion = _read_bool(file, &"reduce_motion", reduce_motion)
	large_text = _read_bool(file, &"large_text", large_text)
	music_volume = _read_volume(file, &"music_volume", music_volume)
	sfx_volume = _read_volume(file, &"sfx_volume", sfx_volume)
	_loading = false


func save_settings() -> Error:
	var file := ConfigFile.new()
	for key: StringName in KEYS:
		file.set_value(SECTION, key, get(key))
	var error := file.save(save_path)
	if error != OK:
		push_warning("UserSettings: could not save %s (error %d)" % [save_path, error])
	return error


func _changed(key: StringName) -> void:
	if not _loading:
		save_settings()
	setting_changed.emit(key)


func _apply_volume(bus_name: StringName, volume: int) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus != -1:
		AudioServer.set_bus_volume_linear(bus, float(volume) / MAX_VOLUME)


func _read_bool(file: ConfigFile, key: StringName, fallback: bool) -> bool:
	var value: Variant = file.get_value(SECTION, key, fallback)
	if value is bool:
		var flag: bool = value
		return flag
	return fallback


func _read_volume(file: ConfigFile, key: StringName, fallback: int) -> int:
	var value: Variant = file.get_value(SECTION, key, fallback)
	if value is int or value is float:
		var number: float = value
		return clampi(roundi(number), 0, MAX_VOLUME)
	return fallback
