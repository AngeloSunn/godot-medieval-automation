extends TestCase

const CELL: Vector2i = Vector2i(3, 3)


func test_a_felled_tree_grows_back() -> void:
	var settings: ForestSettings = ForestSettings.new()
	var forest: Forest = Forest.new(settings)
	forest.plant(CELL)
	forest.fell(CELL, Vector2i.LEFT)
	assert_eq(forest.tree_at(CELL).stage, Forest.Stage.FALLING)
	forest.advance(settings.fall_seconds)
	assert_eq(forest.tree_at(CELL).stage, Forest.Stage.STUMP)
	forest.advance(settings.stump_seconds)
	assert_eq(forest.tree_at(CELL).stage, Forest.Stage.YOUNG)
	assert_true(not forest.is_free(CELL), "too young to fell")
	forest.advance(settings.young_seconds)
	assert_true(forest.is_free(CELL), "grown again")


func test_a_claimed_tree_is_not_free() -> void:
	var forest: Forest = Forest.new(ForestSettings.new())
	forest.plant(CELL)
	forest.claim(CELL)
	assert_true(not forest.is_free(CELL), "claimed")
	forest.release(CELL)
	assert_true(forest.is_free(CELL), "released")


func test_an_uprooted_tree_is_gone() -> void:
	var forest: Forest = Forest.new(ForestSettings.new())
	forest.plant(CELL)
	forest.uproot(CELL)
	forest.release(CELL)
	assert_true(forest.tree_at(CELL) == null, "gone")


func test_trees_stray_from_the_grid_but_stay_in_their_cell() -> void:
	var places: Dictionary[Vector2, bool] = {}
	var middle: Vector2 = Vector2.ZERO
	for x: int in 10:
		for y: int in 10:
			var stray: Vector2 = Forest.place_of(Vector2i(x, y)) - Vector2(x, y) - Vector2(0.5, 0.5)
			assert_true(stray.length() <= Forest.STRAY, "in its cell")
			places[stray] = true
			middle += stray / 100.0
	assert_true(places.size() > 80, "hardly two are alike: %d" % places.size())
	assert_true(middle.length() < 0.05, "to all sides: %s" % middle)
