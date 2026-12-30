extends Node
## Grain on its way to flour: a field on each side of the water, two mills and two storehouses. The
## third mill stands at a channel with too little water.

const FLOUR: FloatingItems.Kind = FloatingItems.Kind.FLOUR
const SECONDS_BEFORE: float = 75.0

@onready var _world: World = $Main/World


func _ready() -> void:
	_world.settlement.supplies[FloatingItems.Kind.PLANK] = 100
	_world.dig(GridLine.between(Vector2i(-3, -5), Vector2i(-3, -14)))
	_build(Building.Kind.GRAIN_FIELD, Vector2i(-6, -5), Vector2i.DOWN)
	_build(Building.Kind.GRAIN_FIELD, Vector2i(-8, -3), Vector2i.UP)
	_build(Building.Kind.GRAIN_FIELD, Vector2i(1, 0), Vector2i.RIGHT)
	_build(Building.Kind.GRAIN_FIELD, Vector2i(3, 0), Vector2i.LEFT)
	_build(Building.Kind.GRAIN_MILL, Vector2i(-2, -3), Vector2i.UP)
	_build(Building.Kind.GRAIN_MILL, Vector2i(6, 4), Vector2i.DOWN)
	_build(Building.Kind.GRAIN_MILL, Vector2i(-2, -12), Vector2i.LEFT)
	_build(Building.Kind.STOREHOUSE, Vector2i(10, 4), Vector2i.DOWN)
	var store: Building = _build(Building.Kind.STOREHOUSE, Vector2i(1, 4), Vector2i.RIGHT)
	(store as Storehouse).stock[FLOUR] = 15
	_world.let_pass(SECONDS_BEFORE)


## Returns the building, or null when it does not fit there.
func _build(kind: Building.Kind, front: Vector2i, side: Vector2i) -> Building:
	var building: Building = _world.settlement.plan(kind, front, side)
	return building if _world.settlement.build(building) else null
