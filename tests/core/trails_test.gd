extends TestCase

const HOME: Vector2i = Vector2i(5, -1)
const TREE: Vector2i = Vector2i(5, -6)

var _lands: Lands
var _trails: Trails


func test_a_trail_forms_where_someone_walks_again_and_again() -> void:
	_start()
	_wait(120)
	var on_the_way: float = _wear_in(Vector2i(4, -5))
	assert_true(on_the_way > 0.1, "worn on the way to the trees: %.2f" % on_the_way)
	assert_eq(_wear_in(Vector2i(11, -5)), 0.0)


func test_the_ground_recovers_when_the_building_is_gone() -> void:
	_start()
	_wait(60)
	var cell: Vector2i = _lands.settlement.buildings[0].cells()[0]
	assert_true(_wear_in(cell) > 0.9, "worn out below the hut")
	_lands.settlement.remove_at(cell)
	_wait(300)
	assert_eq(_trails.worn_points().size(), 0)


func _start() -> void:
	_lands = Lands.with_river([TREE, TREE + Vector2i.LEFT, TREE + Vector2i.RIGHT])
	_lands.build(Building.Kind.WOODCUTTER_HUT, HOME, Vector2i.DOWN)
	_trails = Trails.new(TrailSettings.new())


func _wait(seconds: int) -> void:
	for step: int in seconds * 10:
		_lands.wait(0.1)
		_trails.advance(_lands.settlement, 0.1)


## The most worn point of a cell.
func _wear_in(cell: Vector2i) -> float:
	var most: float = 0.0
	for x: int in Trails.POINTS_PER_CELL:
		for y: int in Trails.POINTS_PER_CELL:
			most = maxf(most, _trails.wear_at(cell * Trails.POINTS_PER_CELL + Vector2i(x, y)))
	return most
