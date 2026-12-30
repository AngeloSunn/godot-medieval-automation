extends TestCase


func test_the_tuned_values_let_storehouses_work() -> void:
	var settings: StorehouseSettings = preload("res://src/core/storehouse_settings.tres")
	assert_true(settings.capacity > 0, "room for goods")
	assert_true(FloatingItems.Kind.PLANK in settings.kinds, "planks pay for buildings")
	assert_true(settings.seconds_per_item > 0.0, "the crane takes its time")
