extends TestCase

const SAWYER: PackedScene = preload("res://src/game/people/sawyer_view.tscn")
const MILLER: PackedScene = preload("res://src/game/people/miller_view.tscn")


func test_they_move_through_all_their_work() -> void:
	_check_all_pictures(Building.Kind.SAWMILL, SAWYER, FloatingItems.Kind.LOG)
	_check_all_pictures(Building.Kind.GRAIN_MILL, MILLER, FloatingItems.Kind.GRAIN)


func _check_all_pictures(
	kind: Building.Kind, scene: PackedScene, takes: FloatingItems.Kind
) -> void:
	var lands: Lands = Lands.with_river()
	var mill: Mill = lands.build(kind, Vector2i(6, -1), Vector2i.DOWN) as Mill
	var view: MillHandView = add_scene(scene) as MillHandView
	var body: Sprite2D = view.get_node("Body") as Sprite2D
	var columns: Dictionary[int, bool] = {}
	for beat: int in 40 * Beat.PER_SECOND:
		if beat % 24 == 0:
			lands.items.drop(mill.water_cell(), takes)
		lands.wait_for_beat()
		view.show_person(mill.worker)
		columns[body.frame % body.hframes] = true
	# why: the way between the water and the machine is too short for all the steps of a walk
	for movement: Vector2i in MillHandView.MOVEMENTS.values():
		for column: int in range(movement.x, movement.x + movement.y):
			assert_true(columns.has(column), "picture %d is skipped" % column)
	assert_true(columns.has(MillHandView.WAIT) and columns.has(MillHandView.WATCH), "they wait")
