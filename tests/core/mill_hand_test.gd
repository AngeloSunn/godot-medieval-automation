extends TestCase

const MILL: Building.Kind = Building.Kind.SAWMILL
const FRONT: Vector2i = Vector2i(5, -1)
const LOG: FloatingItems.Kind = FloatingItems.Kind.LOG
const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK

var _lands: Lands
var _mill: Mill
var _hand: MillHand


func _start() -> void:
	_lands = Lands.with_river()
	_mill = _lands.build(MILL, FRONT, Vector2i.DOWN) as Mill
	_hand = _mill.worker as MillHand


func _wait_for(task: MillHand.Task) -> void:
	for step: int in 30 * 30:
		if _hand.task == task:
			return
		_lands.wait(Lands.STEP)
	assert_true(false, "they never get to %s" % MillHand.Task.find_key(task))


func test_they_do_all_their_tasks_in_turn() -> void:
	_start()
	_lands.items.drop(Vector2i(3, 0), LOG)
	for task: MillHand.Task in MillHand.Task.values():
		_wait_for(task)
	_wait_for(MillHand.Task.WAIT)
	assert_eq(_lands.items.all().size(), 2)


func test_the_hooked_item_stops_and_then_leaves_the_water() -> void:
	_start()
	_lands.items.drop(Vector2i(4, 0), LOG)
	_wait_for(MillHand.Task.HOOK)
	var item: FloatingItems.Item = _lands.items.all()[0]
	var way: float = item.way
	_lands.wait(0.2)
	assert_eq(item.way, way)
	_lands.wait(0.4)
	assert_eq(_lands.items.all().size(), 0)
	assert_eq(_hand.task, MillHand.Task.HOOK)


func test_they_stay_on_their_building_and_use_both_places() -> void:
	for side: Vector2i in WaterMap.SIDES:
		var water: WaterMap = WaterMap.new(WaterSettings.new())
		water.add_river(Waters.river(Vector2i(0, 0), Vector2i(0, 0) + side.abs(), 100))
		var plan: Mill = Lands.with_river().settlement.plan(MILL, Vector2i(6, -4), side) as Mill
		assert_true(Vector2i(plan.worker.place.floor()) in plan.cells(), "at the bank")
		var ahead: Vector2 = plan.worker.place - plan.middle()
		assert_true(ahead.dot(plan.near_way()) > 0.5, "at the near end, where they are seen")


func test_planks_wait_in_their_hands_while_the_water_is_full() -> void:
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 5), Vector2i(12, 5), 100))
	Waters.carve_line(water, Vector2i(5, 4), Vector2i(5, 0))
	var items: FloatingItems = FloatingItems.new(water)
	var mill: Mill = Mill.new(MILL, FRONT, Vector2i.DOWN, water, items, MillSettings.new())
	var hand: MillHand = mill.worker as MillHand
	items.drop(Vector2i(5, 0), LOG)
	for step: int in 20 * 60:
		mill.advance(1.0 / 60)
	assert_eq(hand.task, MillHand.Task.THROW)
	assert_eq(items.all().size(), 1)
	assert_eq(items.all()[0].kind, PLANK)
	assert_true(items.take(Vector2i(5, 0), PLANK), "now there is room")
	for step: int in 60:
		mill.advance(1.0 / 60)
	assert_eq(hand.task, MillHand.Task.WAIT)


func test_a_torn_down_mill_lets_go_of_the_item_on_the_hook() -> void:
	_start()
	_lands.items.drop(Vector2i(4, 0), LOG)
	_wait_for(MillHand.Task.HOOK)
	_lands.settlement.remove_at(FRONT)
	assert_true(not _lands.items.all()[0].is_held, "it drifts on")
