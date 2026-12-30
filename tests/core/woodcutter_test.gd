extends TestCase

const HUT: Building.Kind = Building.Kind.WOODCUTTER_HUT
const FRONT: Vector2i = Vector2i(5, -1)
const HOME: Vector2i = Vector2i(5, -2)
const TREE: Vector2i = Vector2i(5, -5)

var _lands: Lands
var _worker: Woodcutter


func _start(trees: Array[Vector2i]) -> void:
	_lands = Lands.with_river(trees)
	_worker = _lands.build(HUT, FRONT, Vector2i.DOWN).worker as Woodcutter


## Waits until they do this, for at most a minute.
func _wait_for(task: Woodcutter.Task) -> void:
	for step: int in 60 * 30:
		if _worker.task == task:
			return
		_lands.wait(Lands.STEP)
	assert_true(false, "they never get to %s" % Woodcutter.Task.find_key(task))


func test_a_tree_becomes_a_log_in_the_water() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.WORK)
	assert_eq(Vector2i(_worker.place.floor()) + _worker.heading, TREE)
	_wait_for(Woodcutter.Task.WATCH)
	assert_eq(_lands.forest.tree_at(TREE).stage, Forest.Stage.FALLING)
	_wait_for(Woodcutter.Task.THROW)
	assert_eq(Vector2i(_worker.place.floor()), HOME)
	assert_eq(_lands.items.all().size(), 0)
	_wait_for(Woodcutter.Task.REST)
	assert_eq(_lands.items.all().size(), 0)
	_lands.wait(1.0)
	assert_eq(_lands.items.all().size(), 1)


func test_they_take_the_nearest_tree() -> void:
	_start([Vector2i(1, -6), Vector2i(7, -3)])
	_wait_for(Woodcutter.Task.WATCH)
	assert_true(not _lands.forest.is_grown(Vector2i(7, -3)), "the near one")
	assert_true(_lands.forest.is_grown(Vector2i(1, -6)), "not the far one")


func test_two_woodcutters_do_not_share_a_tree() -> void:
	_start([TREE, Vector2i(8, -6)])
	_lands.build(HUT, Vector2i(9, -1), Vector2i.DOWN)
	_lands.wait(14.0)
	assert_true(not _lands.forest.is_grown(TREE), "one each")
	assert_true(not _lands.forest.is_grown(Vector2i(8, -6)), "one each")


func test_they_rest_until_a_tree_has_grown() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.THROW)
	_lands.wait(50.0)
	assert_eq(_worker.task, Woodcutter.Task.REST)
	assert_eq(Vector2i(_worker.place.floor()), HOME)
	_wait_for(Woodcutter.Task.GO)


func test_they_hold_the_log_while_another_one_is_on_the_slide() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.THROW)
	(_lands.settlement.buildings[0] as WoodcutterHut).chute.put(FloatingItems.Kind.LOG)
	for step: int in 30:
		_worker.advance(Lands.STEP)
	assert_eq(_worker.task, Woodcutter.Task.THROW)
	assert_true(_worker.has_load(), "still in their hands")
	_lands.wait(3.0)
	assert_true(not _worker.has_load(), "thrown when there is room")


func test_a_new_channel_makes_them_go_around() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.CARRY)
	for cell: Vector2i in GridLine.between(Vector2i(3, -3), Vector2i(8, -3)):
		_lands.land.dig(cell)
	_wait_for(Woodcutter.Task.THROW)
	assert_eq(Vector2i(_worker.place.floor()), HOME)


func test_they_wait_when_the_way_home_is_cut_off() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.CARRY)
	for cell: Vector2i in GridLine.between(Vector2i(0, -3), Vector2i(12, -3)):
		_lands.land.dig(cell)
	_lands.wait(10.0)
	assert_eq(_worker.task, Woodcutter.Task.CARRY)
	assert_true(not _worker.is_walking(), "nowhere to go")
	_lands.water.fill_in(Vector2i(6, -3))
	_wait_for(Woodcutter.Task.THROW)


func test_they_stand_right_in_front_of_the_trunk() -> void:
	_start([TREE])
	_wait_for(Woodcutter.Task.WORK)
	var gap: Vector2 = Forest.place_of(TREE) - _worker.place
	assert_true(gap.is_equal_approx(Vector2(_worker.heading)), "one step away: %s" % gap)
