class_name Waters
extends RefCounted
## Builds rivers and channels for tests.


static func river(from: Vector2i, to: Vector2i, strength: int) -> RiverCourse:
	var course: RiverCourse = RiverCourse.new()
	course.bends = [from, to]
	course.strength = strength
	return course


static func carve_line(water: WaterMap, from: Vector2i, to: Vector2i) -> void:
	for cell: Vector2i in river(from, to, 0).cells():
		water.carve(cell)


## Follows the first outflow from a cell to where the water stops.
static func end_of_flow(water: WaterMap, start: Vector2i) -> Vector2i:
	var cell: Vector2i = start
	while not water.outflows(cell).is_empty():
		cell = water.outflows(cell)[0]
	return cell
