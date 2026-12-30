extends Node
## The whole chain after a while: woodcutters, a sawmill and storehouses, one on each side of the
## water. Three were filled before, the one behind the sawmill fills up by itself.

const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK
const SECONDS_BEFORE: float = 70.0

@onready var _world: World = $Main/World


func _ready() -> void:
	_world.settlement.supplies[FloatingItems.Kind.PLANK] = 60
	_world.dig(GridLine.between(Vector2i(-7, -3), Vector2i(-7, 6)))
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(0, -5), Vector2i.DOWN)
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(3, -1), Vector2i.LEFT)
	_build(Building.Kind.SAWMILL, Vector2i(1, 0), Vector2i.RIGHT)
	_build(Building.Kind.STOREHOUSE, Vector2i(3, 3), Vector2i.LEFT)
	_build(Building.Kind.STOREHOUSE, Vector2i(-4, -5), Vector2i.DOWN).stock[PLANK] = 8
	_build(Building.Kind.STOREHOUSE, Vector2i(-8, 1), Vector2i.RIGHT).stock[PLANK] = 20
	_build(Building.Kind.STOREHOUSE, Vector2i(-2, 11), Vector2i.UP).stock[PLANK] = 40
	_world.let_pass(SECONDS_BEFORE)


## Returns the storehouse, or null for another kind of building.
func _build(kind: Building.Kind, front: Vector2i, side: Vector2i) -> Storehouse:
	var building: Building = _world.settlement.plan(kind, front, side)
	_world.settlement.build(building)
	return building as Storehouse
