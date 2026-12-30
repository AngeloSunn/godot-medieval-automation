extends Node
## Four woodcutters after a while of work, one on each side of the water, two sawmills that cut
## their logs, and a hut in the hand of the player with marks at the trees in its reach.

const SECONDS_BEFORE: float = 48.0

@onready var _world: World = $Main/World
@onready var _build_tool: BuildTool = $Main/World/BuildTool


func _ready() -> void:
	_world.settlement.supplies[FloatingItems.Kind.PLANK] = 200
	_world.dig(GridLine.between(Vector2i(-8, -3), Vector2i(-8, 7)))
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(0, -5), Vector2i.DOWN)
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(3, -1), Vector2i.LEFT)
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(-9, 4), Vector2i.RIGHT)
	_build(Building.Kind.WOODCUTTER_HUT, Vector2i(4, 6), Vector2i.UP)
	_build(Building.Kind.SAWMILL, Vector2i(1, 2), Vector2i.RIGHT)
	_build(Building.Kind.SAWMILL, Vector2i(-7, 6), Vector2i.LEFT)
	_world.let_pass(SECONDS_BEFORE)
	_build_tool.toggle(Building.Kind.WOODCUTTER_HUT)
	_build_tool.point_at(Vector2i(-5, 9))


func _build(kind: Building.Kind, front: Vector2i, side: Vector2i) -> void:
	_world.settlement.build(_world.settlement.plan(kind, front, side))
