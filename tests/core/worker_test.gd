extends TestCase

const HOME: Vector2i = Vector2i(5, -1)


func test_without_a_trade_they_stay_at_home() -> void:
	var lands: Lands = Lands.with_river([Vector2i(5, -3)])
	var worker: Worker = Worker.new(
		lands.land, lands.items, WorkerSettings.new(), FloatingItems.Kind.LOG, HOME, Vector2i.DOWN
	)
	for second: int in 10:
		worker.advance(1.0)
	assert_eq(worker.task, Worker.Task.REST)
	assert_eq(Vector2i(worker.place.floor()), HOME)
	assert_true(not worker.has_load() and not worker.is_walking(), "nothing to do")
