class_name Lands
extends RefCounted
## Builds small maps with a settlement for tests: a river along y = 0, with land on both sides.

const STEP: float = 1.0 / 30.0
const AREA: Rect2i = Rect2i(0, -8, 13, 17)

var water: WaterMap = WaterMap.new(WaterSettings.new())
var items: FloatingItems = FloatingItems.new(water)
var forest: Forest = Forest.new(ForestSettings.new())
var land: Land = Land.new(AREA, water, forest)
var settlement: Settlement = Settlement.new(land, water, items, SettlementSettings.new())


static func with_river(trees: Array[Vector2i] = []) -> Lands:
	var lands: Lands = Lands.new()
	lands.water.add_river(Waters.river(Vector2i(0, 0), Vector2i(12, 0), 100))
	trees.map(lands.forest.plant)
	lands.settlement.supplies[FloatingItems.Kind.PLANK] = 1000
	return lands


func can_build(kind: Building.Kind, front: Vector2i, side: Vector2i) -> bool:
	return settlement.can_build(settlement.plan(kind, front, side))


## Returns the new building, or null when it does not fit there.
func build(kind: Building.Kind, front: Vector2i, side: Vector2i) -> Building:
	var building: Building = settlement.plan(kind, front, side)
	return building if settlement.build(building) else null


func wait(seconds: float) -> void:
	for step: int in roundi(seconds / STEP):
		items.advance(STEP)
		settlement.advance(STEP)


## Waits for as long as a picture is shown, in the steps of the game.
func wait_for_beat() -> void:
	var ticks: int = Engine.physics_ticks_per_second
	for tick: int in floori(float(ticks) / Beat.PER_SECOND):
		items.advance(1.0 / ticks)
		settlement.advance(1.0 / ticks)
