extends TestCase

const VIEW: PackedScene = preload("res://src/game/storehouse/storehouse_view.tscn")

var _store: Storehouse
var _view: StorehouseView


func test_the_stack_grows_with_the_planks() -> void:
	_start()
	assert_eq(_stack(), 0)
	_store.stock[FloatingItems.Kind.PLANK] = 1
	assert_eq(_stack(), 1)
	_store.stock[FloatingItems.Kind.PLANK] = StorehouseSettings.new().capacity
	assert_eq(_stack(), StorehouseView.STACKS - 1)


func test_the_crane_moves_for_each_plank_and_rests_after_it() -> void:
	var lands: Lands = _start()
	assert_eq(_crane(), 0)
	lands.items.drop(_store.water_cell(), FloatingItems.Kind.PLANK)
	var seen: Dictionary[int, bool] = {}
	for step: int in 40:
		lands.wait(Lands.STEP)
		seen[_crane()] = true
	assert_eq(seen.size(), StorehouseView.CRANE_FRAMES)
	assert_eq(_crane(), 0)


func test_barrels_have_their_own_place_and_hang_on_the_crane() -> void:
	var lands: Lands = _start()
	var barrels: Sprite2D = _view.get_node("Barrels") as Sprite2D
	assert_eq(_stack(), 0)
	assert_true(not barrels.visible, "none yet")
	lands.items.drop(_store.water_cell(), FloatingItems.Kind.FLOUR)
	lands.wait(0.5)
	assert_true(_crane() >= StorehouseView.CRANE_FRAMES, "a barrel, not a plank")
	lands.wait(1.0)
	assert_eq(_stack(), 0)
	assert_true(barrels.visible, "the first barrel")


func _start() -> Lands:
	var lands: Lands = Lands.with_river()
	_store = lands.build(Building.Kind.STOREHOUSE, Vector2i(6, -1), Vector2i.DOWN) as Storehouse
	_view = add_scene(VIEW) as StorehouseView
	return lands


func _column() -> int:
	_view.show_building(_store, 0)
	var body: Sprite2D = _view.get_node("Body") as Sprite2D
	return body.frame % body.hframes


func _stack() -> int:
	return floori(float(_column()) / StorehouseView.COLUMNS_PER_STACK)


func _crane() -> int:
	return _column() % StorehouseView.COLUMNS_PER_STACK
