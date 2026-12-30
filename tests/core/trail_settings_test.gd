extends TestCase

const SETTINGS: TrailSettings = preload("res://src/core/trail_settings.tres")


func test_a_building_wears_the_ground_faster_than_it_recovers() -> void:
	assert_true(SETTINGS.building_wear_per_second > SETTINGS.recovery_per_second, "it stays worn")
	assert_true(SETTINGS.wear_per_second > SETTINGS.recovery_per_second, "trails can form")
