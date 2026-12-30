extends TestCase


func test_a_line_has_no_gaps_and_no_corners_only() -> void:
	for to: Vector2i in [Vector2i(5, 2), Vector2i(-3, 7), Vector2i(0, -4), Vector2i(-6, 0)]:
		var cells: Array[Vector2i] = GridLine.between(Vector2i.ZERO, to)
		assert_eq(cells[0], Vector2i.ZERO)
		assert_eq(cells[-1], to)
		assert_eq(cells.size(), absi(to.x) + absi(to.y) + 1)
		for index: int in range(1, cells.size()):
			assert_eq((cells[index] - cells[index - 1]).length_squared(), 1)


func test_a_line_can_be_a_single_cell() -> void:
	assert_eq(GridLine.between(Vector2i(2, 3), Vector2i(2, 3)), [Vector2i(2, 3)] as Array[Vector2i])
