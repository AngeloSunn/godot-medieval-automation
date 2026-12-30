extends TestCase


func test_cells_follow_the_bends_without_gaps() -> void:
	var course: RiverCourse = RiverCourse.new()
	course.bends = [Vector2i(0, 0), Vector2i(2, 0), Vector2i(2, -2)]
	var expected: Array[Vector2i] = [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, -1), Vector2i(2, -2)
	]
	assert_eq(course.cells(), expected)
