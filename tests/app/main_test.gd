extends TestCase

const MAIN: PackedScene = preload("res://src/app/main.tscn")


func test_main_scene_shows_the_world_through_a_camera() -> void:
	var main: Node = add_scene(MAIN)
	var camera: Camera2D = get_viewport().get_camera_2d()
	assert_true(camera != null and main.is_ancestor_of(camera), "main scene has no active camera")
	var ground: Ground = main.get_node("World/Ground") as Ground
	var cell: Vector2i = ground.local_to_map(ground.to_local(camera.global_position))
	assert_true(ground.get_cell_tile_data(cell) != null, "the camera looks at no ground tile")


func test_the_build_bar_puts_a_building_in_the_hand() -> void:
	var main: Node = add_scene(MAIN)
	var world: World = main.get_node("World") as World
	var button: BuildButton = main.get_node("Hud/%Storehouse") as BuildButton
	button.pressed.emit()
	assert_eq(world.kind_in_hand(), Building.Kind.STOREHOUSE)
	button.pressed.emit()
	assert_eq(world.kind_in_hand(), -1)


func test_the_start_pays_for_everything_that_makes_planks() -> void:
	var world: World = add_scene(MAIN).get_node("World") as World
	var price: int = 0
	for kind: Building.Kind in [
		Building.Kind.WOODCUTTER_HUT, Building.Kind.SAWMILL, Building.Kind.STOREHOUSE
	]:
		price += world.settlement.cost(kind)
	assert_true(
		world.settlement.stock(FloatingItems.Kind.PLANK) >= price, "the first planks need all three"
	)
