extends Resource
## Language-independent memo and answer key. Debug challenges start with faulty code.

@export var mode: String
@export_multiline var instruction: String
@export var expected: Dictionary = {}
@export var before_fix: Dictionary = {}
@export var correction: String
