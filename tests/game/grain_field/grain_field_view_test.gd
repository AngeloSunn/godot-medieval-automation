extends TestCase

const VIEW: PackedScene = preload("res://src/game/grain_field/grain_field_view.tscn")


func test_each_cell_shows_how_far_its_grain_is() -> void:
	var lands: Lands = Lands.with_river()
	for side: Vector2i in WaterMap.SIDES:
		var field: GrainField = (
			lands.settlement.plan(Building.Kind.GRAIN_FIELD, Vector2i(6, -4), side) as GrainField
		)
		var view: GrainFieldView = add_scene(VIEW) as GrainFieldView
		var plants: Array[Node] = view.get_node("Crops").get_children()
		assert_eq(plants.size(), field.crops.cells().size() * GrainFieldView.HALVES)
		field.crops.grow(1000.0)
		field.crops.reap(field.crops.cells()[0])
		view.show_building(field, 0)
		for index: int in plants.size():
			var sprite: Sprite2D = plants[index]
			var cell: Vector2i = field.crops.cells()[floori(index / 2.0)]
			var stage: int = floori(sprite.frame / 2.0) % Crops.Stage.size()
			assert_eq(stage, field.crops.stage(cell))
			var feet: Vector2 = Ground.to_pixels(Vector2(cell) + Vector2(0.5, 0.5)) - view.position
			assert_true(absf(sprite.position.y - feet.y) <= 8.0, "it stands in its cell")
