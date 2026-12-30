extends TestCase

const HOME: Vector2i = Vector2i(5, -1)
const GRAIN: FloatingItems.Kind = FloatingItems.Kind.GRAIN

var _lands: Lands
var _field: GrainField
var _farmer: Worker


func _start() -> void:
	_lands = Lands.with_river()
	_field = _lands.build(Building.Kind.GRAIN_FIELD, HOME, Vector2i.DOWN) as GrainField
	_farmer = _field.worker as Worker


func _wait_for(task: Worker.Task) -> void:
	for step: int in 90 * 30:
		if _farmer.task == task:
			return
		_lands.wait(Lands.STEP)
	assert_true(false, "they never get to %s" % Worker.Task.find_key(task))


func test_they_rest_until_something_is_ripe() -> void:
	_start()
	_lands.wait(20.0)
	assert_eq(_farmer.task, Worker.Task.REST)
	assert_eq(Vector2i(_farmer.place.floor()), HOME)


func test_ripe_grain_becomes_a_sheaf_in_the_water() -> void:
	_start()
	_wait_for(Worker.Task.WORK)
	var cell: Vector2i = Vector2i(_farmer.place.floor()) + _farmer.heading
	assert_true(_field.crops.is_ripe(cell), "they look at ripe grain")
	_wait_for(Worker.Task.CARRY)
	assert_eq(_field.crops.stage(cell), Crops.Stage.STUBBLE)
	_wait_for(Worker.Task.THROW)
	assert_eq(Vector2i(_farmer.place.floor()), HOME)
	_wait_for(Worker.Task.REST)
	assert_eq(_lands.items.all()[0].kind, GRAIN)
