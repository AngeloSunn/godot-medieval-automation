class_name GrainFieldView
extends BuildingView
## A field on the map: the soil with its landing, a scarecrow, and grain that people wade through.

## The sheet has these for each variant and stage: the plants behind the middle of a cell, and
## those in front of it.
const HALVES: int = 2
## How far the feet of each half are from the middle of the cell, in pixels.
const HALF_DEPTH: int = 8

@export var variants: int = 3

@onready var _crops: Array[Node] = $Crops.get_children()


func show_building(building: Building, _beat: int) -> void:
	_show_picture(building, 0)
	var crops: Crops = (building as GrainField).crops
	var cells: Array[Vector2i] = crops.cells()
	for index: int in _crops.size():
		var plants: Sprite2D = _crops[index]
		var cell: Vector2i = cells[floori(float(index) / HALVES)]
		var half: int = index % HALVES
		var depth: int = HALF_DEPTH if half == 1 else -HALF_DEPTH
		var middle: Vector2 = Ground.to_pixels(Vector2(cell) + Vector2(0.5, 0.5)) - position
		plants.position = middle + Vector2(0, depth)
		var variant: int = posmod(cell.x * 7 + cell.y * 5, variants)
		plants.frame = (variant * Crops.Stage.size() + crops.stage(cell)) * HALVES + half
