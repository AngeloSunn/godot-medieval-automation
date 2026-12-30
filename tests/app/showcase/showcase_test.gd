extends TestCase

const SHOWCASE: PackedScene = preload("res://src/app/showcase/showcase.tscn")
const FLOUR: FloatingItems.Kind = FloatingItems.Kind.FLOUR


func test_everything_stands_and_works() -> void:
	var showcase: Showcase = add_scene(SHOWCASE) as Showcase
	var settlement: Settlement = (showcase.get_node("Main/World") as World).settlement
	assert_eq(settlement.buildings.size(), Showcase.BUILDINGS.size())
	assert_true(settlement.stock(FLOUR) > 0, "flour has arrived")
	var stored: Array[float] = []
	for building: Building in settlement.buildings:
		var store: Storehouse = building as Storehouse
		if store != null:
			stored.append(store.fullness(FloatingItems.Kind.PLANK) + store.fullness(FLOUR))
	assert_true(0.0 not in stored, "every storehouse is in use: %s" % [stored])
