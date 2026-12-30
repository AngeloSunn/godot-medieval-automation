class_name BuildGrid
extends Node2D
## A faint grid around the mouse, for counting cells while digging and building.

## The two upper edges of a cell. The lower ones belong to its neighbours.
@export var edges: Texture2D
## How far the grid reaches from the mouse, in cells.
@export var reach: float = 5.5
## How strong the lines are below the mouse. They fade out towards the reach.
@export var strength: float = 0.55

var _middle: Vector2i


func _draw() -> void:
	var cells: int = ceili(reach)
	for x: int in range(-cells, cells + 1):
		for y: int in range(-cells, cells + 1):
			var alpha: float = strength_at(Vector2i(x, y))
			if alpha > 0.0:
				var corner: Vector2 = Ground.middle_of(_middle + Vector2i(x, y)) - Ground.HALF_TILE
				draw_texture(edges, corner, Color(1, 1, 1, alpha))


func show_around(cell: Vector2i) -> void:
	show()
	if cell != _middle:
		_middle = cell
		queue_redraw()


## In four steps, because a smooth fade would look out of place next to flat colours.
func strength_at(offset: Vector2i) -> float:
	var nearness: float = 1.0 - offset.length() / reach
	return ceilf(maxf(nearness, 0.0) * 4.0) / 4.0 * strength
