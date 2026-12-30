extends TestCase

const MILL: Building.Kind = Building.Kind.SAWMILL
const HUT: Building.Kind = Building.Kind.WOODCUTTER_HUT
const STORE: Building.Kind = Building.Kind.STOREHOUSE
const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK
const FLOUR: FloatingItems.Kind = FloatingItems.Kind.FLOUR
const DOWN: Vector2i = Vector2i.DOWN


func test_a_building_needs_water_in_front() -> void:
	var lands: Lands = Lands.with_river()
	assert_true(lands.can_build(MILL, Vector2i(5, -1), DOWN), "beside the river")
	assert_true(not lands.can_build(MILL, Vector2i(5, -1), Vector2i.UP), "turned away from it")
	assert_true(not lands.can_build(MILL, Vector2i(5, -2), DOWN), "too far away")


func test_a_building_needs_free_land() -> void:
	var lands: Lands = Lands.with_river()
	lands.land.dig(Vector2i(4, -2))
	assert_true(lands.build(MILL, Vector2i(5, -1), DOWN) == null, "a channel is in the way")
	assert_true(lands.build(MILL, Vector2i(0, -1), DOWN) == null, "it leaves the map")
	assert_true(lands.build(MILL, Vector2i(7, -1), DOWN) != null, "free")
	assert_true(lands.build(MILL, Vector2i(9, -1), DOWN) == null, "taken by the first one")
	assert_true(lands.build(MILL, Vector2i(10, -1), DOWN) != null, "right beside the first one")
	assert_eq(lands.settlement.buildings.size(), 2)


func test_a_grown_tree_is_in_the_way_and_a_stump_is_cleared() -> void:
	var lands: Lands = Lands.with_river([Vector2i(4, -2)])
	assert_true(not lands.can_build(MILL, Vector2i(5, -1), DOWN), "a tree")
	lands.forest.fell(Vector2i(4, -2), DOWN)
	assert_true(lands.build(MILL, Vector2i(5, -1), DOWN) != null, "a felled one")
	assert_true(lands.forest.cells().is_empty(), "it does not grow back below a building")


func test_a_building_can_be_removed_at_any_of_its_cells() -> void:
	var lands: Lands = Lands.with_river()
	lands.build(MILL, Vector2i(5, -1), DOWN)
	assert_true(not lands.land.can_dig(Vector2i(6, -2)), "its corner")
	assert_true(not lands.settlement.remove_at(Vector2i(8, -2)), "nothing stands there")
	assert_true(lands.settlement.remove_at(Vector2i(6, -2)), "gone")
	assert_true(lands.land.can_dig(Vector2i(5, -1)), "all of it")


func test_two_buildings_do_not_use_the_same_water() -> void:
	var lands: Lands = Lands.with_river()
	lands.build(MILL, Vector2i(5, -1), DOWN)
	assert_true(not lands.can_build(MILL, Vector2i(5, 1), Vector2i.UP), "across the river")
	assert_true(not lands.can_build(HUT, Vector2i(5, 1), Vector2i.UP), "a hut neither")
	assert_true(lands.can_build(MILL, Vector2i(6, 1), Vector2i.UP), "one cell further")


func test_a_hut_feeds_a_sawmill_downstream() -> void:
	var lands: Lands = Lands.with_river([Vector2i(2, -5), Vector2i(4, -5)])
	lands.build(HUT, Vector2i(3, -1), DOWN)
	lands.build(MILL, Vector2i(9, -1), DOWN)
	var planks: int = 0
	for second: int in 60:
		lands.wait(1.0)
		for item: FloatingItems.Item in lands.items.all():
			planks += 1 if item.kind == FloatingItems.Kind.PLANK else 0
	assert_true(planks > 0, "no planks from the logs of the hut")


func test_a_building_costs_planks_and_gives_them_back() -> void:
	var lands: Lands = Lands.with_river()
	var cost: int = lands.settlement.cost(MILL)
	lands.settlement.supplies[PLANK] = cost + 1
	lands.build(MILL, Vector2i(5, -1), DOWN)
	assert_eq(lands.settlement.stock(PLANK), 1)
	assert_true(not lands.settlement.can_pay(HUT), "too poor for a hut")
	assert_true(lands.build(HUT, Vector2i(9, -1), DOWN) == null, "so none is built")
	assert_eq(lands.settlement.stock(PLANK), 1)
	lands.settlement.remove_at(Vector2i(5, -1))
	assert_eq(lands.settlement.stock(PLANK), cost + 1)


func test_planks_in_storehouses_pay_after_the_loose_ones() -> void:
	var lands: Lands = Lands.with_river()
	var store: Storehouse = lands.build(STORE, Vector2i(5, -1), DOWN) as Storehouse
	store.stock[PLANK] = 10
	lands.settlement.supplies[PLANK] = 1
	assert_eq(lands.settlement.stock(PLANK), 11)
	lands.build(HUT, Vector2i(9, -1), DOWN)
	assert_eq(lands.settlement.supplies[PLANK], 0)
	assert_eq(store.stock[PLANK], 11 - lands.settlement.cost(HUT))
	lands.settlement.remove_at(Vector2i(5, -1))
	assert_eq(
		lands.settlement.stock(PLANK),
		11 - lands.settlement.cost(HUT) + lands.settlement.cost(STORE)
	)


func test_flour_outlives_its_storehouse_and_does_not_pay() -> void:
	var lands: Lands = Lands.with_river()
	var store: Storehouse = lands.build(STORE, Vector2i(5, -1), DOWN) as Storehouse
	store.stock[FLOUR] = 7
	lands.settlement.remove_at(Vector2i(5, -1))
	assert_eq(lands.settlement.stock(FLOUR), 7)
	lands.settlement.supplies[PLANK] = 0
	assert_true(not lands.settlement.can_pay(HUT), "buildings cost planks")


func test_a_field_feeds_a_mill_and_a_storehouse_downstream() -> void:
	var lands: Lands = Lands.with_river()
	lands.build(Building.Kind.GRAIN_FIELD, Vector2i(2, -1), DOWN)
	lands.build(Building.Kind.GRAIN_MILL, Vector2i(6, -1), DOWN)
	lands.build(STORE, Vector2i(10, -1), DOWN)
	lands.wait(120.0)
	assert_true(lands.settlement.stock(FLOUR) > 0, "no flour from the grain of the field")
