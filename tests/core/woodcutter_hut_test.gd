extends TestCase

const HUT: Building.Kind = Building.Kind.WOODCUTTER_HUT


func test_the_landing_is_at_the_near_end_and_can_be_walked_on() -> void:
	var lands: Lands = Lands.with_river()
	for side: Vector2i in WaterMap.SIDES:
		var hut: Building = lands.settlement.plan(HUT, Vector2i(6, -4), side)
		assert_eq(hut.cells().size(), 6)
		for cell: Vector2i in hut.cells():
			var is_landing: bool = cell == hut.front - side
			assert_eq(hut.is_walkable(cell), is_landing)
			if cell != hut.front and not is_landing:
				var across: Vector2i = (cell - hut.front) * Vector2i(side.y, side.x).abs()
				assert_true(across.x + across.y < 0, "the cabin hides the landing at %s" % side)


func test_it_knows_the_trees_in_reach() -> void:
	var lands: Lands = Lands.with_river([Vector2i(6, -5), Vector2i(12, -8)])
	var hut: WoodcutterHut = lands.settlement.plan(HUT, Vector2i(4, -1), Vector2i.DOWN)
	assert_eq(hut.trees_in_reach(), [Vector2i(6, -5)] as Array[Vector2i])


func test_a_removed_hut_leaves_its_tree_to_others() -> void:
	var lands: Lands = Lands.with_river([Vector2i(3, -6)])
	lands.build(HUT, Vector2i(4, -1), Vector2i.DOWN)
	lands.wait(2.5)
	assert_true(not lands.forest.is_free(Vector2i(3, -6)), "on the way to it")
	lands.settlement.remove_at(Vector2i(4, -1))
	assert_true(lands.forest.is_free(Vector2i(3, -6)), "free again")
