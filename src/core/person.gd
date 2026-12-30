class_name Person
extends RefCounted
## Someone who works in a building.

## The part of a throw after which the hands are empty: four of its six pictures.
const LET_GO_AT: float = 4.0 / 6.0

## Where they stand, in cells, and the way they look.
var place: Vector2
var heading: Vector2i
## Since they began what they are doing.
var task_seconds: float = 0.0


func advance(_seconds: float) -> void:
	pass


## Called when their building is torn down.
func leave() -> void:
	pass
