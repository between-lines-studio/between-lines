class_name FloorManager
extends Node

## Autoload named "Floors".
## Tracks the current floor and tells the reusable FloorPanel when it changes.

signal current_floor_changed(config: FloorConfig)

const DEFAULT_CATALOG_PATH := "res://features/puzzles/resources/puzzles/floors/floor_catalog.tres"

@export var catalog: FloorCatalog

var current_index: int = -1

var current_floor: FloorConfig:
	get:
		return get_current()


func _ready() -> void:
	if catalog == null:
		load_default_catalog()
	if current_index < 0 and count() > 0:
		current_index = 0
		current_floor_changed.emit(get_current())


func load_default_catalog() -> bool:
	var loaded := ResourceLoader.load(DEFAULT_CATALOG_PATH)
	if loaded is FloorCatalog:
		catalog = loaded
		return true
	return false


func count() -> int:
	if catalog == null:
		return 0
	return catalog.count()


func get_current() -> FloorConfig:
	if catalog == null or current_index < 0 or current_index >= count():
		return null
	return catalog.floors[current_index]


func get_floor(number: int) -> FloorConfig:
	if catalog == null:
		return null
	return catalog.get_floor(number)


func enter_floor(number: int) -> bool:
	var index := _index_of(number)
	if index < 0:
		return false
	current_index = index
	current_floor_changed.emit(get_current())
	return true


func next_floor() -> bool:
	if catalog == null or count() == 0:
		return false
	if current_index < 0:
		current_index = 0
	elif current_index + 1 >= count():
		return false
	else:
		current_index += 1
	current_floor_changed.emit(get_current())
	return true


func previous_floor() -> bool:
	if catalog == null or count() == 0:
		return false
	if current_index <= 0:
		return false
	current_index -= 1
	current_floor_changed.emit(get_current())
	return true


## Adds a floor at runtime. This proves the system is not limited to the sample floors.
func register_floor(config: FloorConfig) -> bool:
	if config == null:
		return false
	if catalog == null:
		catalog = FloorCatalog.new()

	var index := _index_of(config.floor_number)
	if index >= 0:
		catalog.floors[index] = config
	else:
		catalog.floors.append(config)
		index = catalog.floors.size() - 1

	current_index = index
	current_floor_changed.emit(get_current())
	return true


func _index_of(number: int) -> int:
	if catalog == null:
		return -1
	for i in range(catalog.floors.size()):
		var floor_config := catalog.floors[i]
		if floor_config != null and floor_config.floor_number == number:
			return i
	return -1
