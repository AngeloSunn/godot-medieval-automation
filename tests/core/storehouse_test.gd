extends TestCase

const STORE: Building.Kind = Building.Kind.STOREHOUSE
const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK
const FLOUR: FloatingItems.Kind = FloatingItems.Kind.FLOUR

var _lands: Lands
var _store: Storehouse


func _start() -> void:
	_lands = Lands.with_river()
	_store = _lands.build(STORE, Vector2i(6, -1), Vector2i.DOWN) as Storehouse


func test_it_takes_passing_planks_and_leaves_logs() -> void:
	_start()
	_lands.items.drop(Vector2i(3, 0), PLANK)
	_lands.items.drop(Vector2i(2, 0), FloatingItems.Kind.LOG)
	_lands.wait(6.0)
	assert_eq(_store.stock[PLANK], 1)
	assert_eq(_lands.items.all().size(), 1)
	assert_eq(_lands.items.all()[0].kind, FloatingItems.Kind.LOG)


func test_it_keeps_up_with_a_sawmill() -> void:
	_start()
	for pair: int in 5:
		_lands.items.drop(Vector2i(3, 0), PLANK)
		_lands.wait(0.6)
		_lands.items.drop(Vector2i(3, 0), PLANK)
		_lands.wait(2.4)
	_lands.wait(5.0)
	assert_eq(_store.stock[PLANK], 10)


func test_planks_drift_past_when_it_is_full() -> void:
	_start()
	_store.stock[PLANK] = StorehouseSettings.new().capacity
	assert_eq(_store.fullness(PLANK), 1.0)
	_lands.items.drop(Vector2i(5, 0), PLANK)
	_lands.wait(3.0)
	assert_eq(_lands.items.all().size(), 1)
	assert_true(_lands.items.all()[0].cell.x > 6, "further downstream")


func test_it_hands_out_what_it_has() -> void:
	_start()
	_store.stock[PLANK] = 3
	assert_eq(_store.hand_out(PLANK, 2), 2)
	assert_eq(_store.hand_out(PLANK, 2), 1)
	assert_eq(_store.stock[PLANK], 0)


func test_it_has_its_own_room_for_flour() -> void:
	_start()
	_store.stock[PLANK] = StorehouseSettings.new().capacity
	_lands.items.drop(Vector2i(4, 0), FLOUR)
	_lands.items.drop(Vector2i(3, 0), FloatingItems.Kind.GRAIN)
	_lands.wait(4.0)
	assert_eq(_store.stock[FLOUR], 1)
	assert_eq(_lands.items.all().size(), 1)
	assert_eq(_lands.items.all()[0].kind, FloatingItems.Kind.GRAIN)
