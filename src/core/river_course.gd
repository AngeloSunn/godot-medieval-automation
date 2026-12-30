class_name RiverCourse
extends Resource
## A natural river on a map.

## The water that comes out of the spring. A channel between two rivers is fed by the greater one.
@export var strength: int = 100
## The spring, each bend and the mouth. The river runs straight from one to the next.
@export var bends: Array[Vector2i] = []


## Every cell from the spring to the mouth.
func cells() -> Array[Vector2i]:
	var course: Array[Vector2i] = bends.slice(0, 1)
	for bend: Vector2i in bends.slice(1):
		course.append_array(GridLine.between(course[-1], bend).slice(1))
	return course
