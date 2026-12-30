extends TestCase

const MAIN: PackedScene = preload("res://src/app/main.tscn")


func test_main_scene_shows_the_ground_through_a_camera() -> void:
	var main: Node = add_scene(MAIN)
	var camera: Camera2D = get_viewport().get_camera_2d()
	assert_true(camera != null and main.is_ancestor_of(camera), "main scene has no active camera")
	var ground: TileMapLayer = main.get_node("Ground") as TileMapLayer
	assert_true(ground != null, "main scene has no Ground")
	var cell: Vector2i = ground.local_to_map(ground.to_local(camera.global_position))
	assert_true(ground.get_cell_tile_data(cell) != null, "the camera looks at no ground tile")
