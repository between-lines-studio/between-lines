class_name RunCheck
extends RefCounted

## Compares the room's code values with a challenge's `expected` values. Each wrong
## entry is {variable, expected, actual}; `actual` is null when the room lacks it.


static func compare(expected: Dictionary, actual: Dictionary) -> Dictionary:
	var wrong: Array[Dictionary] = []
	for variable: Variant in expected:
		var name := str(variable)
		var want: Variant = expected[variable]
		var got: Variant = actual.get(name)
		if not actual.has(name) or typeof(got) != typeof(want) or got != want:
			wrong.append({"variable": name, "expected": want, "actual": got})
	return {"passed": not expected.is_empty() and wrong.is_empty(), "wrong": wrong}
