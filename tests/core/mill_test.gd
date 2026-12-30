extends TestCase

const STEP: float = 1.0 / 60.0
const FRONT: Vector2i = Vector2i(5, -1)
const LOG: FloatingItems.Kind = FloatingItems.Kind.LOG
const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK

var _water: WaterMap
var _items: FloatingItems
var _mill: Mill


## A sawmill on the upper bank of a river that flows to the right.
func _start(strength: int = 100) -> void:
	_water = WaterMap.new(WaterSettings.new())
	_water.add_river(Waters.river(Vector2i(0, 0), Vector2i(12, 0), strength))
	_items = FloatingItems.new(_water)
	_mill = _new_mill()


func _new_mill(settings: MillSettings = MillSettings.new()) -> Mill:
	return Mill.new(Building.Kind.SAWMILL, FRONT, Vector2i.DOWN, _water, _items, settings)


func _wait(seconds: float) -> void:
	for step: int in roundi(seconds / STEP):
		_items.advance(STEP)
		_mill.advance(STEP)


func _count(kind: FloatingItems.Kind) -> int:
	var count: int = 0
	for item: FloatingItems.Item in _items.all():
		count += 1 if item.kind == kind else 0
	return count


func test_it_stands_beside_the_water() -> void:
	_start()
	assert_eq(_mill.cells().size(), 6)
	assert_true(not Vector2i(5, 0) in _mill.cells(), "the wheel cell stays free")
	assert_eq(_mill.water_cell(), Vector2i(5, 0))


func test_a_log_becomes_planks_that_drift_on() -> void:
	_start()
	_items.drop(Vector2i(3, 0), LOG)
	_wait(6.0)
	assert_eq(_count(LOG), 0)
	assert_true(_mill.works.is_working(), "the log is in the machine")
	_wait(5.0)
	assert_eq(_count(PLANK), 2)


func test_logs_drift_past_while_the_mill_hand_is_busy() -> void:
	_start()
	_items.drop(Vector2i(4, 0), LOG)
	_wait(3.0)
	_items.drop(Vector2i(4, 0), LOG)
	_wait(3.5)
	assert_eq(_count(LOG), 1)
	assert_true(_items.all()[0].cell.x > 6, "it is past the sawmill")


func test_low_water_stops_everything() -> void:
	_start(8)
	assert_eq(_water.level(_mill.water_cell()), WaterSettings.Level.LOW)
	_items.drop(Vector2i(4, 0), LOG)
	_wait(5.0)
	assert_true(not _mill.works.is_turning, "the water is too low")
	assert_eq(_count(LOG), 1)
	assert_eq(_mill.wheel_speed(), 0.0)


func test_the_wheel_turns_with_the_water() -> void:
	_start()
	var speed: float = _mill.wheel_speed()
	_mill.front = Vector2i(5, 1)
	_mill.side = Vector2i.UP
	assert_true(speed != 0.0, "it turns")
	assert_eq(_mill.wheel_speed(), -speed)


func test_the_grain_mill_makes_flour_and_needs_high_water() -> void:
	var settings: MillSettings = preload("res://src/core/grain_mill_settings.tres")
	_start(20)
	_mill = _new_mill(settings)
	assert_eq(_water.level(_mill.water_cell()), WaterSettings.Level.MIDDLE)
	_wait(STEP)
	assert_true(not _mill.works.is_turning, "the stones are too heavy for so little water")
	_start(100)
	_mill = _new_mill(settings)
	_items.drop(Vector2i(4, 0), FloatingItems.Kind.GRAIN)
	_wait(12.0)
	assert_eq(_count(FloatingItems.Kind.GRAIN), 0)
	assert_eq(_count(FloatingItems.Kind.FLOUR), 1)
