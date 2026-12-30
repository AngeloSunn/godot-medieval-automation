extends TestCase


func test_the_view_follows_the_way_on_the_screen() -> void:
	assert_eq(ItemLayer.view_for(Vector2.RIGHT), 1)
	assert_eq(ItemLayer.view_for(Vector2.DOWN), 3)
	assert_eq(ItemLayer.view_for(Vector2.LEFT), 5)
	assert_eq(ItemLayer.view_for(Vector2.UP), 7)
	assert_eq(ItemLayer.view_for(Vector2(1, 1).normalized()), 2)


func test_every_item_gets_a_picture_and_loses_it_again() -> void:
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(5, 0), 100))
	var items: FloatingItems = FloatingItems.new(water)
	items.drop(Vector2i(1, 0), FloatingItems.Kind.LOG)
	items.drop(Vector2i(4, 0), FloatingItems.Kind.LOG)
	var layer: ItemLayer = ItemLayer.new()
	add_child(layer)
	layer.show_items(items, water)
	assert_eq(_visible_in(layer), 2)
	for step: int in 60:
		items.advance(0.05)
	layer.show_items(items, water)
	assert_eq(_visible_in(layer), 1)


func _visible_in(layer: ItemLayer) -> int:
	return (
		layer
		. get_children()
		. filter(func(child: Node) -> bool: return (child as Sprite2D).visible)
		. size()
	)
