extends TestCase

const AREA: Rect2i = Rect2i(-10, -10, 20, 20)

var _camera: MapCamera


func test_the_keys_move_it() -> void:
	_start()
	Input.action_press(&"move_right")
	await get_tree().create_timer(0.2).timeout
	Input.action_release(&"move_right")
	assert_true(_camera.position.x > 0.0, "to the right")
	assert_eq(_camera.position.y, 0.0)


func test_it_stays_on_the_map_and_on_whole_pixels() -> void:
	_start()
	for way: Vector2 in [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]:
		_camera.move_by(way * 5000.3)
		var place: Vector2 = Ground.to_place(_camera.position)
		assert_true(Rect2(AREA).grow(0.1).has_point(place), "%s is off the map" % place)
		assert_eq(_camera.position * _camera.zoom, (_camera.position * _camera.zoom).round())


func test_slow_movements_add_up() -> void:
	_start()
	for step: int in 100:
		_camera.move_by(Vector2(0.1, 0.0))
	assert_true(absf(_camera.position.x - 10.0) < 0.5, "%s" % _camera.position)


func _start() -> void:
	_camera = MapCamera.new()
	_camera.zoom = Vector2(2, 2)
	_camera.area = AREA
	add_child(_camera)
