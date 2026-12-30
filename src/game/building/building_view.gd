class_name BuildingView
extends Node2D
## A building on the map. Its sheet has a row for each side that the water can be on.

const ROWS: Dictionary[Vector2i, int] = {
	Vector2i.RIGHT: 0,
	Vector2i.DOWN: 1,
	Vector2i.LEFT: 2,
	Vector2i.UP: 3,
}

@onready var _body: Sprite2D = $Body
@onready var _shadow: Sprite2D = $Shadow


## Every kind of building picks its column of the sheet here.
func show_building(building: Building, _beat: int) -> void:
	_show_picture(building, 0)


func _show_picture(building: Building, column: int) -> void:
	position = Ground.to_pixels(building.middle()).floor()
	_body.frame = ROWS[building.side] * _body.hframes + column
	_shadow.frame = _body.frame
