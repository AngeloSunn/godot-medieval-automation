class_name FlowPath
extends RefCounted
## The way of the water through one cell, for everything that drifts on it.


## A place on the way from one side to another, in parts of a cell from its middle.
## The way goes from 0 at the border where the water comes in to 1 where it leaves.
static func point(from: Vector2i, to: Vector2i, way: float) -> Vector2:
	return (Vector2(from) * (1.0 - way) ** 2 + Vector2(to) * way ** 2) / 2.0


static func heading(from: Vector2i, to: Vector2i, way: float) -> Vector2:
	return (Vector2(to) * way - Vector2(from) * (1.0 - way)).normalized()
