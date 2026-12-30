extends TestCase


func test_the_tuned_values_let_grain_grow() -> void:
	var settings: GrainFieldSettings = preload("res://src/core/grain_field_settings.tres")
	assert_true(settings.seconds_to_ripen > 0.0, "it takes time")
	assert_true(settings.farmer != null, "someone reaps it")
