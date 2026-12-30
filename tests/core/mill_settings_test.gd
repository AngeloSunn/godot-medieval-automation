extends TestCase

const SAWMILL: MillSettings = preload("res://src/core/sawmill_settings.tres")
const GRAIN_MILL: MillSettings = preload("res://src/core/grain_mill_settings.tres")


func test_the_mills_of_the_game_can_work() -> void:
	for settings: MillSettings in [SAWMILL, GRAIN_MILL]:
		assert_true(
			settings.seconds_per_item > 0.0 and settings.yield_per_item > 0, "it has a yield"
		)
		assert_true(settings.cells_per_second > 0.0 and settings.hook_seconds > 0.0, "they work")
		assert_true(settings.takes != settings.gives, "it makes something new")


func test_millstones_need_more_water_than_a_saw() -> void:
	assert_eq(SAWMILL.needed_level, WaterSettings.Level.MIDDLE)
	assert_eq(GRAIN_MILL.needed_level, WaterSettings.Level.HIGH)
