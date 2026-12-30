extends TestCase


func test_the_level_rises_with_the_amount() -> void:
	var settings: WaterSettings = WaterSettings.new()
	assert_eq(settings.level(0), WaterSettings.Level.DRY)
	assert_eq(settings.level(settings.low_from - 1), WaterSettings.Level.DRY)
	assert_eq(settings.level(settings.low_from), WaterSettings.Level.LOW)
	assert_eq(settings.level(settings.middle_from), WaterSettings.Level.MIDDLE)
	assert_eq(settings.level(settings.high_from), WaterSettings.Level.HIGH)


func test_more_water_is_faster_and_dry_beds_stand_still() -> void:
	var settings: WaterSettings = WaterSettings.new()
	assert_eq(settings.speed(WaterSettings.Level.DRY), 0.0)
	assert_true(settings.speed(WaterSettings.Level.LOW) > 0.0, "low water drifts")
	assert_true(
		settings.speed(WaterSettings.Level.HIGH) > settings.speed(WaterSettings.Level.LOW),
		"high water is faster"
	)
