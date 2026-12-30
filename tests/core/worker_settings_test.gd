extends TestCase

const WOODCUTTER: WorkerSettings = preload("res://src/core/woodcutter_settings.tres")
const FARMER: WorkerSettings = preload("res://src/core/farmer_settings.tres")


func test_the_tuned_values_let_people_work() -> void:
	for settings: WorkerSettings in [WOODCUTTER, FARMER]:
		assert_true(settings.reach >= 3.0, "the building alone is three cells long")
		assert_true(settings.cells_per_second > 0.0, "they walk")
		assert_true(settings.work_seconds > 0.0 and settings.throw_seconds > 0.0, "it takes time")
		assert_true(settings.rest_seconds > 0.0, "and so does a rest")
