class_name Building
extends RefCounted
## Something that stands beside the water, on three cells along it and at least two away from it.

enum Kind { SAWMILL, WOODCUTTER_HUT, STOREHOUSE, GRAIN_FIELD, GRAIN_MILL }

const LENGTH: int = 3

## The cell at the bank where it works, and the side of that cell where the water is.
var front: Vector2i
var side: Vector2i
## Whoever lives and works here, or null.
var worker: Person


func _init(at: Vector2i, water_side: Vector2i) -> void:
	front = at
	side = water_side


func kind() -> Kind:
	return Kind.SAWMILL


## The water cell that it works with.
func water_cell() -> Vector2i:
	return front + side


## The way along the front to the end that is nearer to the viewer.
func near_way() -> Vector2i:
	return Vector2i(absi(side.y), absi(side.x))


func cells() -> Array[Vector2i]:
	var ground: Array[Vector2i] = []
	for along: int in LENGTH:
		for depth: int in _depth():
			ground.append(front + _along() * (along + _first_along()) - side * depth)
	return ground


## The middle of its cells.
func middle() -> Vector2:
	var along: float = _first_along() + (LENGTH - 1) / 2.0
	var depth: float = (_depth() - 1) / 2.0
	return Vector2(front) + Vector2(0.5, 0.5) + Vector2(_along()) * along - Vector2(side) * depth


## True for those of its cells that people can walk on.
func is_walkable(_cell: Vector2i) -> bool:
	return false


func advance(seconds: float) -> void:
	if worker != null:
		worker.advance(seconds)


## Called when it is torn down.
func leave() -> void:
	if worker != null:
		worker.leave()


## How many cells it goes away from the water.
func _depth() -> int:
	return 2


## Where its cells begin, counted from the front cell.
func _first_along() -> int:
	return -1


func _along() -> Vector2i:
	return Vector2i(-side.y, side.x)
