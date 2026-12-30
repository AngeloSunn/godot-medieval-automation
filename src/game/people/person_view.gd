class_name PersonView
extends Node2D
## Someone on the map. The sheet has a row for each way to look, and a column for each picture.

## The rows go clockwise and start at the right of the screen.
const VIEWS: int = 8
## The view for someone who looks along the x axis of the grid.
const FIRST_VIEW: int = 1

@onready var _body: Sprite2D = $Body
@onready var _shadow: Sprite2D = $Shadow


func show_person(person: Person) -> void:
	position = Ground.to_pixels(person.place).floor()
	var angle: float = Vector2(person.heading).angle()
	var view: int = posmod(FIRST_VIEW + roundi(angle / TAU * VIEWS), VIEWS)
	_body.frame = view * _body.hframes + _column_for(person)
	_shadow.frame = _body.frame


## Every kind of worker picks the picture here.
func _column_for(_person: Person) -> int:
	return 0


## A movement that goes on until the task is done. Each has its first column and its length.
static func _loop(movement: Vector2i, person: Person) -> int:
	return movement.x + Beat.count(person.task_seconds) % movement.y


## A movement that is done once.
static func _once(movement: Vector2i, progress: float) -> int:
	return movement.x + Beat.picture(progress, movement.y)
