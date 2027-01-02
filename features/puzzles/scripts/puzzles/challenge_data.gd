extends Resource
## Language-independent memo and answer key. Debug challenges start with faulty code.

@export var mode: String
@export_multiline var instruction: String
@export var expected: Dictionary = {}
@export var before_fix: Dictionary = {}
@export var correction: String
## Pip's request when the challenge opens, and his lines after a right or a wrong RUN.
@export_multiline var pip_request: String
@export_multiline var pip_right: String
@export_multiline var pip_wrong: String
## Explain challenges: the question Pip asks after a right RUN; the player reflects and goes on.
@export_multiline var explain_question: String
