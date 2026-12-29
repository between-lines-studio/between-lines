class_name FloorObjectConfig
extends Node3D

## Scene-relative paths of objects intended to be interactive in 3D.
@export var interactive_objects: Array[NodePath] = []
## When true, objects still highlight and show their name, but using them does nothing.
@export var interactions_visual_only := false
