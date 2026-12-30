extends TestCase

const FAR: float = 20.0


func test_what_is_in_the_way() -> void:
	var lands: Lands = Lands.with_river([Vector2i(3, -3)])
	var land: Land = lands.land
	assert_true(land.can_walk(Vector2i(5, -3)) and land.can_dig(Vector2i(5, -3)), "a meadow")
	assert_true(not land.can_walk(Vector2i(5, 0)), "nobody walks on water")
	assert_true(not land.can_walk(Vector2i(3, -3)), "or through trees")
	assert_true(not land.can_dig(Vector2i(3, -3)), "roots are in the way")
	assert_true(not land.can_dig(Vector2i(40, 0)), "outside of the map")


func test_digging_clears_a_stump_for_good() -> void:
	var lands: Lands = Lands.with_river([Vector2i(3, -1)])
	lands.forest.fell(Vector2i(3, -1), Vector2i.LEFT)
	lands.forest.advance(2.0)
	assert_true(lands.land.can_walk(Vector2i(3, -1)), "people step over a stump")
	lands.land.dig(Vector2i(3, -1))
	assert_true(lands.water.is_wet(Vector2i(3, -1)), "water")
	assert_true(lands.forest.tree_at(Vector2i(3, -1)) == null, "no stump")


func test_the_way_goes_around_obstacles_and_not_through_water() -> void:
	var lands: Lands = Lands.with_river()
	for cell: Vector2i in GridLine.between(Vector2i(5, -1), Vector2i(5, -4)):
		lands.land.dig(cell)
	var way: Array[Vector2i] = _way(lands, Vector2i(4, -2), Vector2i(6, -2))
	assert_eq(way[0], Vector2i(4, -2))
	assert_eq(way[-1], Vector2i(6, -2))
	assert_true(Vector2i(5, -5) in way, "around the end of the channel")
	assert_true(_way(lands, Vector2i(4, -2), Vector2i(4, 2)).is_empty(), "nobody crosses the river")


func test_the_way_does_not_cut_corners() -> void:
	var lands: Lands = Lands.with_river([Vector2i(5, -4)])
	var way: Array[Vector2i] = _way(lands, Vector2i(4, -4), Vector2i(5, -5))
	assert_eq(way, [Vector2i(4, -4), Vector2i(4, -5), Vector2i(5, -5)] as Array[Vector2i])


func _way(lands: Lands, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var fits: Callable = func(cell: Vector2i) -> bool: return cell == to
	return lands.land.way_to_nearest(from, fits, from, FAR)
