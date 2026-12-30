extends TestCase

const FIELD: Building.Kind = Building.Kind.GRAIN_FIELD
const FRONT: Vector2i = Vector2i(5, -1)


func test_it_is_three_cells_deep_with_grain_around_the_landing() -> void:
	var lands: Lands = Lands.with_river()
	for side: Vector2i in WaterMap.SIDES:
		var field: GrainField = lands.settlement.plan(FIELD, Vector2i(6, -4), side) as GrainField
		assert_eq(field.cells().size(), 9)
		assert_eq(field.crops.cells().size(), 8)
		assert_true(field.front not in field.crops.cells(), "the landing stays free")
		assert_eq(field.middle(), Vector2(field.front - side) + Vector2(0.5, 0.5))


func test_grain_grows_only_beside_water() -> void:
	var lands: Lands = Lands.with_river()
	for cell: Vector2i in GridLine.between(Vector2i(8, -1), Vector2i(8, -3)):
		lands.land.dig(cell)
	var field: GrainField = lands.build(FIELD, Vector2i(7, -3), Vector2i.RIGHT) as GrainField
	assert_true(field.is_watered(), "the channel reaches it")
	lands.water.fill_in(Vector2i(8, -1))
	assert_true(not field.is_watered(), "cut off from the river")
	lands.wait(70.0)
	assert_eq(_ripe(field), 0)
	lands.water.carve(Vector2i(8, -1))
	lands.wait(35.0)
	var farmer: Worker = field.worker as Worker
	assert_true(_ripe(field) > 0 or farmer.task != Worker.Task.REST, "it grows again")


func test_the_farmer_can_walk_on_all_of_it() -> void:
	var lands: Lands = Lands.with_river()
	var field: Building = lands.build(FIELD, FRONT, Vector2i.DOWN)
	assert_true(field.cells().all(lands.land.can_walk), "every cell")


func _ripe(field: GrainField) -> int:
	return field.crops.cells().filter(field.crops.is_ripe).size()
