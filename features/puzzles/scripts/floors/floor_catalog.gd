class_name FloorCatalog
extends Resource

## All configured floors in one asset. Add more FloorConfig entries to scale.

@export var floors: Array[FloorConfig] = []


func get_floor(number: int) -> FloorConfig:
	for floor_item in floors:
		if floor_item != null and floor_item.floor_number == number:
			return floor_item
	return null


func count() -> int:
	return floors.size()
