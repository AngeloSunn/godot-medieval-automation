extends TestCase

const BIG: int = 100
const SMALL: int = 50


## A big river along y = 0 and a small one along y = 4, both flowing to the right.
func _two_rivers() -> WaterMap:
	var water: WaterMap = WaterMap.new(_settings())
	water.add_river(Waters.river(Vector2i(0, 4), Vector2i(9, 4), SMALL))
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(9, 0), BIG))
	return water


func _settings() -> WaterSettings:
	var settings: WaterSettings = WaterSettings.new()
	settings.channel_share = 0.25
	settings.loss_per_cell = 1
	settings.low_from = 4
	return settings


func test_a_river_flows_from_spring_to_mouth() -> void:
	var water: WaterMap = _two_rivers()
	assert_eq(Waters.end_of_flow(water, Vector2i(0, 0)), Vector2i(9, 0))
	assert_eq(water.amount(Vector2i(9, 0)), BIG)


func test_a_channel_without_a_river_is_dry() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(20, 1), Vector2i(20, 3))
	assert_true(water.is_carved(Vector2i(20, 2)), "the channel exists")
	assert_true(not water.is_wet(Vector2i(20, 2)), "nothing feeds it")


func test_a_channel_flows_away_from_its_river() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -4))
	assert_eq(water.outflows(Vector2i(3, 0)), [Vector2i(4, 0), Vector2i(3, -1)] as Array[Vector2i])
	assert_eq(water.outflows(Vector2i(3, -1)), [Vector2i(3, -2)] as Array[Vector2i])
	assert_eq(water.outflows(Vector2i(3, -4)), [] as Array[Vector2i])


func test_a_channel_runs_dry_behind_a_closed_cell_and_fills_again() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -4))
	assert_true(water.fill_in(Vector2i(3, -2)), "a channel can be closed")
	assert_true(water.is_wet(Vector2i(3, -1)), "still next to the river")
	assert_true(not water.is_wet(Vector2i(3, -4)), "cut off")
	water.carve(Vector2i(3, -2))
	assert_true(water.is_wet(Vector2i(3, -4)), "connected again")


func test_between_two_rivers_the_greater_one_feeds_the_channel() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, 3), Vector2i(3, 1))
	for y: int in [1, 2, 3]:
		assert_true(water.is_wet(Vector2i(3, y)), "the channel is full")
	assert_eq(water.outflows(Vector2i(3, 3)), [Vector2i(3, 4)] as Array[Vector2i])
	assert_eq(water.outflows(Vector2i(3, 4)), [Vector2i(4, 4)] as Array[Vector2i])
	assert_eq(water.amount(Vector2i(4, 0)), BIG - 25)
	assert_eq(water.amount(Vector2i(4, 4)), SMALL + 25 - 3)


func test_the_lesser_river_takes_over_when_the_greater_one_is_cut_off() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, 1), Vector2i(3, 3))
	water.fill_in(Vector2i(3, 1))
	assert_true(water.is_wet(Vector2i(3, 2)), "the small river feeds it")
	assert_eq(water.outflows(Vector2i(3, 3)), [Vector2i(3, 2)] as Array[Vector2i])


func test_a_bypass_flows_downstream() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(7, -1), Vector2i(7, -2))
	Waters.carve_line(water, Vector2i(6, -2), Vector2i(2, -2))
	water.carve(Vector2i(2, -1))
	assert_eq(water.outflows(Vector2i(2, -1)), [Vector2i(2, -2)] as Array[Vector2i])
	assert_eq(water.outflows(Vector2i(7, -1)), [Vector2i(7, 0)] as Array[Vector2i])


func test_rivers_cannot_be_carved_or_closed() -> void:
	var water: WaterMap = _two_rivers()
	assert_true(not water.carve(Vector2i(3, 0)), "a river is water already")
	assert_true(not water.fill_in(Vector2i(3, 0)), "a river cannot be closed")
	assert_true(water.is_wet(Vector2i(3, 0)), "the river still runs")


func test_a_channel_that_is_too_long_runs_dry_at_its_end() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -40))
	assert_eq(water.amount(Vector2i(3, -1)), 25)
	assert_eq(water.amount(Vector2i(3, -22)), 4)
	assert_eq(water.level(Vector2i(3, -22)), WaterSettings.Level.LOW)
	assert_eq(water.level(Vector2i(3, -23)), WaterSettings.Level.DRY)
	assert_true(water.is_carved(Vector2i(3, -40)), "the dry end is still there")


func test_branches_share_the_water_and_run_dry_sooner() -> void:
	var water: WaterMap = _two_rivers()
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -12))
	assert_eq(water.amount(Vector2i(3, -12)), 14)
	water.carve(Vector2i(2, -5))
	assert_eq(water.amount(Vector2i(2, -5)), 10)
	assert_eq(water.amount(Vector2i(3, -6)), 10)
	assert_eq(water.amount(Vector2i(3, -12)), 4)
	water.carve(Vector2i(4, -5))
	assert_true(not water.is_wet(Vector2i(3, -12)), "three ways are too many")


func test_too_many_channels_dry_the_river_downstream() -> void:
	var water: WaterMap = WaterMap.new(_settings())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(40, 0), 20))
	for x: int in range(1, 20, 2):
		water.carve(Vector2i(x, 1))
	assert_eq(water.amount(Vector2i(0, 0)), 20)
	assert_true(water.is_wet(Vector2i(1, 1)), "the first channel gets water")
	assert_true(not water.is_wet(Vector2i(19, 1)), "nothing is left for the last one")
	assert_true(water.amount(Vector2i(40, 0)) < 20, "the mouth gets less")


func test_a_river_can_run_dry_and_a_bypass_brings_its_water_back() -> void:
	var settings: WaterSettings = _settings()
	settings.channel_share = 0.9
	var water: WaterMap = WaterMap.new(settings)
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(9, 0), 30))
	Waters.carve_line(water, Vector2i(2, 1), Vector2i(2, 2))
	assert_eq(water.level(Vector2i(3, 0)), WaterSettings.Level.DRY)
	assert_true(water.has_bed(Vector2i(3, 0)), "the bed stays")
	Waters.carve_line(water, Vector2i(3, 2), Vector2i(6, 2))
	water.carve(Vector2i(6, 1))
	assert_eq(water.level(Vector2i(5, 0)), WaterSettings.Level.DRY)
	assert_eq(water.amount(Vector2i(6, 0)), 27 - 7 + 1 - 1)
