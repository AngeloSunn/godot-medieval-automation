extends Node
## A sawmill on each side of the water after a while of work, one that stands at low water, and one
## in the hand of the player.

const LOGS: int = 27
const SECONDS_PER_LOG: float = 1.75

@onready var _world: World = $Main/World
@onready var _build_tool: BuildTool = $Main/World/BuildTool
@onready var _grid: BuildGrid = $Main/World/Grid


func _ready() -> void:
	_world.settlement.supplies[FloatingItems.Kind.PLANK] = 200
	_world.dig(GridLine.between(Vector2i(-7, -3), Vector2i(-7, 3)))
	_world.dig(GridLine.between(Vector2i(-6, 3), Vector2i(-1, 3)))
	_world.dig(GridLine.between(Vector2i(3, 1), Vector2i(16, 1)))
	_build(Vector2i(-2, -5), Vector2i.DOWN)
	_build(Vector2i(-6, 0), Vector2i.LEFT)
	_build(Vector2i(-3, 4), Vector2i.UP)
	_build(Vector2i(1, -1), Vector2i.RIGHT)
	_build(Vector2i(14, 0), Vector2i.DOWN)
	for number: int in LOGS:
		_world.items.drop(Vector2i(-14, -4), FloatingItems.Kind.LOG)
		_world.let_pass(SECONDS_PER_LOG)
	_build_tool.toggle(Building.Kind.SAWMILL)
	_build_tool.point_at(Vector2i(-1, 9))
	_grid.show_around(Vector2i(-1, 9))


func _build(front: Vector2i, side: Vector2i) -> void:
	_world.settlement.build(_world.settlement.plan(Building.Kind.SAWMILL, front, side))
