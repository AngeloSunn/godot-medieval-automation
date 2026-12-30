extends TestCase

const WORLD: PackedScene = preload("res://src/game/world/world.tscn")
const BESIDE_THE_RIVER: Vector2i = Vector2i(1, 0)

var _world: World


func test_dragging_the_mouse_digs_a_channel_without_gaps() -> void:
	_start()
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER, true)
	_move(BESIDE_THE_RIVER + Vector2i(-6, 2))
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER + Vector2i(-6, 2), false)
	_move(Vector2i(-10, 2))
	for cell: Vector2i in GridLine.between(BESIDE_THE_RIVER, BESIDE_THE_RIVER + Vector2i(-6, 2)):
		assert_true(_world.water.is_wet(cell), "%s should hold water" % cell)
	assert_true(not _world.water.is_carved(Vector2i(-10, 2)), "nothing is dug after letting go")


func test_the_right_button_closes_a_channel() -> void:
	_start()
	_world.dig(GridLine.between(BESIDE_THE_RIVER, Vector2i(-3, 0)))
	_press(MOUSE_BUTTON_RIGHT, Vector2i(0, 0), true)
	_press(MOUSE_BUTTON_RIGHT, Vector2i(0, 0), false)
	assert_true(not _world.water.is_carved(Vector2i(0, 0)), "closed")
	assert_eq(_world.water.level(Vector2i(-3, 0)), WaterSettings.Level.DRY)


func test_trees_stand_on_dry_land() -> void:
	_start()
	assert_true(_world.trees.size() > 20, "a wood")
	for tree: Vector2i in _world.trees:
		assert_true(not _world.water.has_bed(tree), "%s is in a river" % tree)


func test_trees_stop_a_channel() -> void:
	_start()
	_world.dig(GridLine.between(_world.trees[0], _world.trees[0] + Vector2i.LEFT))
	assert_true(not _world.water.is_carved(_world.trees[0]), "roots are in the way")
	assert_true(_world.water.is_carved(_world.trees[0] + Vector2i.LEFT), "beside it is free")


func test_a_woodcutters_hut_is_built_with_the_mouse() -> void:
	_start()
	_type(KEY_2)
	_type(KEY_1)
	_move(Vector2i(0, -5))
	_press(MOUSE_BUTTON_LEFT, Vector2i(0, -5), true)
	_press(MOUSE_BUTTON_LEFT, Vector2i(0, -5), false)
	assert_eq(_world.settlement.buildings.size(), 1)
	var hut: WoodcutterHut = _world.settlement.buildings[0] as WoodcutterHut
	assert_true(hut != null, "1 replaces the sawmill in the hand")
	assert_true(not hut.trees_in_reach().is_empty(), "it stands near a wood")


func test_a_sawmill_is_built_with_the_mouse_and_turns_to_the_water() -> void:
	_start()
	_type(KEY_2)
	_move(Vector2i(-2, -5))
	_press(MOUSE_BUTTON_LEFT, Vector2i(-2, -5), true)
	_move(Vector2i(-2, -7))
	_press(MOUSE_BUTTON_LEFT, Vector2i(-2, -7), false)
	assert_eq(_world.settlement.buildings.size(), 1)
	assert_eq(_world.settlement.buildings[0].water_cell(), Vector2i(-2, -4))
	assert_true(not _world.water.is_carved(Vector2i(-2, -7)), "the click that builds does not dig")
	_world.dig(GridLine.between(Vector2i(-2, -5), Vector2i(-2, -9)))
	assert_true(not _world.water.is_carved(Vector2i(-2, -6)), "no digging below a building")
	assert_true(_world.water.is_carved(Vector2i(-2, -7)), "but behind it")


func test_the_right_button_puts_the_tool_away_and_tears_down_a_sawmill() -> void:
	_start()
	var mill: Building = _world.settlement.plan(
		Building.Kind.SAWMILL, Vector2i(-2, -5), Vector2i.DOWN
	)
	_world.settlement.build(mill)
	_type(KEY_2)
	_press(MOUSE_BUTTON_RIGHT, Vector2i(-2, -5), true)
	_press(MOUSE_BUTTON_RIGHT, Vector2i(-2, -5), false)
	assert_eq(_world.settlement.buildings.size(), 1)
	_press(MOUSE_BUTTON_RIGHT, Vector2i(-2, -5), true)
	_press(MOUSE_BUTTON_RIGHT, Vector2i(-2, -5), false)
	assert_eq(_world.settlement.buildings.size(), 0)


func test_digging_goes_on_when_the_map_moves_below_the_mouse() -> void:
	_start()
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER, true)
	_world.position -= Vector2(Ground.HALF_TILE) * Vector2(-3, 3)
	await get_tree().create_timer(0.1).timeout
	assert_true(_world.water.is_carved(BESIDE_THE_RIVER + Vector2i(0, 3)), "three cells further")
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER + Vector2i(0, 3), false)


func test_a_grid_shows_only_while_digging_or_building() -> void:
	_start()
	var grid: BuildGrid = _world.get_node("Grid") as BuildGrid
	_move(BESIDE_THE_RIVER)
	assert_true(not grid.visible, "only looking around")
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER, true)
	assert_true(grid.visible, "digging")
	_press(MOUSE_BUTTON_LEFT, BESIDE_THE_RIVER, false)
	_move(BESIDE_THE_RIVER)
	assert_true(not grid.visible, "done digging")
	_type(KEY_2)
	_move(BESIDE_THE_RIVER)
	assert_true(grid.visible, "a sawmill in the hand")


func test_the_grid_fades_away_from_the_mouse() -> void:
	var grid: BuildGrid = BuildGrid.new()
	add_child(grid)
	assert_true(grid.strength_at(Vector2i.ZERO) > grid.strength_at(Vector2i(3, 0)), "weaker")
	assert_eq(grid.strength_at(Vector2i(6, 0)), 0.0)


func _start() -> void:
	_world = add_scene(WORLD) as World


func _press(button: MouseButton, cell: Vector2i, is_pressed: bool) -> void:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = is_pressed
	_send(event, cell)


func _move(cell: Vector2i) -> void:
	_send(InputEventMouseMotion.new(), cell)


func _send(event: InputEventMouse, cell: Vector2i) -> void:
	event.position = _world.get_global_transform_with_canvas() * _world.place_of(cell)
	event.global_position = event.position
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _type(key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
