extends TestCase


func test_the_tuned_values_let_trees_grow_back() -> void:
	var settings: ForestSettings = preload("res://src/core/forest_settings.tres")
	assert_true(settings.fall_seconds > 0.5, "too short for the pictures of the fall")
	assert_true(settings.stump_seconds > 0.0 and settings.young_seconds > 0.0, "both stages show")
