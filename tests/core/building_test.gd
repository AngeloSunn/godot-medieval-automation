extends TestCase


func test_it_stands_on_three_cells_along_the_water_and_two_away_from_it() -> void:
	for side: Vector2i in WaterMap.SIDES:
		var building: Building = Building.new(Vector2i(2, 3), side)
		var cells: Array[Vector2i] = building.cells()
		assert_eq(cells.size(), 6)
		assert_true(Vector2i(2, 3) in cells and Vector2i(2, 3) - side in cells, "front and back")
		assert_true(building.water_cell() not in cells, "the water stays free")
		var sum: Vector2 = Vector2.ZERO
		for cell: Vector2i in cells:
			sum += Vector2(cell) + Vector2(0.5, 0.5)
		assert_true(building.middle().is_equal_approx(sum / cells.size()), "the middle")
