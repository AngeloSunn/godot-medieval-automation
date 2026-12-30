extends TestCase

const STEP: float = 1.0 / 60.0
const DEAD_END: Vector2i = Vector2i(3, -4)

var _water: WaterMap
var _items: FloatingItems


## A river along y = 0 to the right, with a channel of four cells that leaves it at x = 3.
func _start() -> void:
	_water = WaterMap.new(WaterSettings.new())
	_water.add_river(Waters.river(Vector2i(0, 0), Vector2i(9, 0), 100))
	Waters.carve_line(_water, Vector2i(3, -1), DEAD_END)
	_items = FloatingItems.new(_water)


func _wait(seconds: float) -> void:
	for step: int in roundi(seconds / STEP):
		_items.advance(STEP)


func test_an_item_drifts_down_the_river_and_leaves_at_the_mouth() -> void:
	_start()
	assert_true(_items.drop(Vector2i(5, 0), FloatingItems.Kind.LOG), "there is room")
	_wait(2.0)
	assert_true(_items.all()[0].cell.x > 5, "it drifts")
	_wait(10.0)
	assert_eq(_items.all().size(), 0)


func test_items_need_a_bed_and_room() -> void:
	_start()
	assert_true(not _items.drop(Vector2i(5, 5), FloatingItems.Kind.LOG), "not on land")
	assert_true(_items.drop(Vector2i(5, 0), FloatingItems.Kind.LOG), "in the river")
	assert_true(not _items.drop(Vector2i(5, 0), FloatingItems.Kind.LOG), "there is one already")


func test_items_pile_up_at_a_dead_end_and_block_the_channel() -> void:
	_start()
	var dropped: int = 0
	for tries: int in 40:
		if _items.drop(Vector2i(3, -1), FloatingItems.Kind.LOG):
			dropped += 1
		_wait(1.0)
	assert_eq(_items.all().size(), dropped)
	for y: int in [-4, -3, -2]:
		assert_eq(_items.count_in(Vector2i(3, y)), 2)
	assert_eq(dropped, 7)
	assert_true(not _items.drop(Vector2i(3, -1), FloatingItems.Kind.LOG), "the channel is full")


func test_items_never_overlap() -> void:
	_start()
	for tries: int in 300:
		_items.drop(Vector2i(0, 0), FloatingItems.Kind.LOG)
		_wait(0.1)
		var ways: Dictionary[Array, Array] = {}
		for item: FloatingItems.Item in _items.all():
			for other: float in ways.get_or_add([item.cell, item.to], []):
				if absf(other - item.way) < FloatingItems.GAP - 0.001:
					assert_true(false, "two items overlap at %s" % item.cell)
			ways[[item.cell, item.to]].append(item.way)
	assert_true(_items.all().size() > 5, "there is traffic")


func test_a_fork_takes_turns_and_a_blocked_branch_does_not_stop_the_river() -> void:
	_start()
	for tries: int in 60:
		_items.drop(Vector2i(1, 0), FloatingItems.Kind.LOG)
		_wait(1.5)
	assert_eq(_items.count_in(DEAD_END), 2)
	assert_eq(_items.count_in(Vector2i(3, -1)), 2)
	_items.drop(Vector2i(1, 0), FloatingItems.Kind.LOG)
	_wait(1.0)
	var before: int = _items.all().size()
	_wait(20.0)
	assert_true(_items.all().size() < before, "the river still carries items away")
	assert_eq(_items.count_in(Vector2i(4, 0)), 0)


func test_items_lie_still_in_a_dry_bed_until_the_water_returns() -> void:
	_start()
	_items.drop(Vector2i(3, -2), FloatingItems.Kind.LOG)
	_water.fill_in(Vector2i(3, -1))
	_items.follow_water()
	_wait(3.0)
	assert_eq(_items.all()[0].cell, Vector2i(3, -2))
	_water.carve(Vector2i(3, -1))
	_items.follow_water()
	_wait(8.0)
	assert_eq(_items.count_in(DEAD_END), 1)


func test_a_longer_channel_lets_the_pile_drift_on() -> void:
	_start()
	_items.drop(DEAD_END, FloatingItems.Kind.LOG)
	_wait(3.0)
	assert_eq(_items.count_in(DEAD_END), 1)
	_water.carve(DEAD_END + Vector2i.LEFT)
	_items.follow_water()
	_wait(4.0)
	assert_eq(_items.count_in(DEAD_END + Vector2i.LEFT), 1)


func test_closing_a_channel_buries_what_lies_in_it() -> void:
	_start()
	_items.drop(DEAD_END, FloatingItems.Kind.LOG)
	_water.fill_in(DEAD_END)
	_items.follow_water()
	assert_eq(_items.all().size(), 0)


func test_two_streams_that_meet_take_turns() -> void:
	_start()
	Waters.carve_line(_water, Vector2i(4, -4), Vector2i(6, -4))
	Waters.carve_line(_water, Vector2i(6, -3), Vector2i(6, -1))
	var from_channel: int = 0
	var from_river: int = 0
	for tries: int in 1200:
		_items.drop(Vector2i(6, -1), FloatingItems.Kind.LOG)
		_items.drop(Vector2i(5, 0), FloatingItems.Kind.LOG)
		_items.advance(STEP * 3)
		for item: FloatingItems.Item in _items.all():
			if item.cell == Vector2i(6, 0) and item.way == 0.0:
				from_channel += 1 if item.from == Vector2i.UP else 0
				from_river += 1 if item.from == Vector2i.LEFT else 0
	assert_true(from_channel > 10, "the channel gets its turn: %d" % from_channel)
	assert_true(from_river > 10, "the river gets its turn: %d" % from_river)


func test_a_held_item_stays_and_blocks_until_it_is_lifted() -> void:
	_start()
	_items.drop(Vector2i(5, 0), FloatingItems.Kind.LOG)
	assert_true(_items.hold(Vector2i(5, 0), FloatingItems.Kind.PLANK) == null, "no plank")
	var item: FloatingItems.Item = _items.hold(Vector2i(5, 0), FloatingItems.Kind.LOG)
	assert_true(_items.hold(Vector2i(5, 0), FloatingItems.Kind.LOG) == null, "only one hook")
	assert_true(not _items.take(Vector2i(5, 0), FloatingItems.Kind.LOG), "nobody else gets it")
	_wait(1.0)
	assert_eq(item.way, FloatingItems.MIDDLE)
	assert_true(_items.lift(item), "out of the water")
	assert_true(not _items.lift(item), "only once")
