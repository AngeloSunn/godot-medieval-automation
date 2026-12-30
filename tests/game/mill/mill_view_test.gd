extends TestCase

const VIEW: PackedScene = preload("res://src/game/mill/sawmill_view.tscn")


func test_the_wheel_hangs_over_the_water_cell() -> void:
	for side: Vector2i in WaterMap.SIDES:
		var mill: Mill = _new_mill(100, side)
		var view: MillView = add_scene(VIEW) as MillView
		view.show_building(mill, 0)
		var body: Sprite2D = view.get_node("Body") as Sprite2D
		var wheel: Vector2 = Ground.to_pixels(Vector2(mill.water_cell()) + Vector2(0.5, 0.5))
		var hub: Vector2 = body.to_local(wheel) - Vector2(0, 9)
		var solid: int = 0
		for x: int in range(-12, 12):
			for y: int in range(-12, 12):
				solid += 1 if body.is_pixel_opaque(hub + Vector2(x, y)) else 0
		assert_true(solid > 200, "the wheel is not at %s: %d" % [side, solid])


func test_the_wheel_moves_only_in_enough_water() -> void:
	assert_true(_pictures_in_a_second(100) > 1, "the wheel stands still in a strong river")
	assert_eq(_pictures_in_a_second(5), 1)


func _new_mill(strength: int, side: Vector2i) -> Mill:
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(8, 0), strength))
	var items: FloatingItems = FloatingItems.new(water)
	return Mill.new(
		Building.Kind.SAWMILL, Vector2i(4, 0) - side, side, water, items, MillSettings.new()
	)


func _pictures_in_a_second(strength: int) -> int:
	var mill: Mill = _new_mill(strength, Vector2i.DOWN)
	var view: MillView = add_scene(VIEW) as MillView
	var pictures: Dictionary[int, bool] = {}
	for beat: int in Beat.PER_SECOND:
		view.show_building(mill, beat)
		pictures[(view.get_node("Body") as Sprite2D).frame] = true
	return pictures.size()
