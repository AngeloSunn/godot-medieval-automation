extends TestCase

const WOODCUTTER: PackedScene = preload("res://src/game/people/woodcutter_view.tscn")
const FARMER: PackedScene = preload("res://src/game/people/farmer_view.tscn")


func test_they_move_through_all_their_work() -> void:
	_check_all_pictures(Building.Kind.WOODCUTTER_HUT, WOODCUTTER)
	_check_all_pictures(Building.Kind.GRAIN_FIELD, FARMER)


func _check_all_pictures(kind: Building.Kind, scene: PackedScene) -> void:
	var lands: Lands = Lands.with_river([Vector2i(5, -5)])
	var worker: Person = lands.build(kind, Vector2i(5, -1), Vector2i.DOWN).worker
	var view: WorkerView = add_scene(scene) as WorkerView
	var body: Sprite2D = view.get_node("Body") as Sprite2D
	var columns: Dictionary[int, bool] = {}
	for beat: int in 70 * Beat.PER_SECOND:
		lands.wait_for_beat()
		view.show_person(worker)
		columns[body.frame % body.hframes] = true
	assert_eq(columns.size(), body.hframes)
