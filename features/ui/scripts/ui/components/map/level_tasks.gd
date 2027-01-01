class_name LevelTasks
extends Resource

## One short line for each level, shown on the map's card. It sets up the problem and never gives
## away the values, steps or result. The full steps are on the office memo.

## In order: the first is Level 1, the last is Level 120.
@export var tasks: Array[String] = []


func task_for(level: int) -> String:
	return tasks[level - 1]
