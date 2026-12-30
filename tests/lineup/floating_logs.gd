extends Node
## The game after a while, with logs in the big river, a full channel, and one with a dry end.

const LOGS: int = 27
const SECONDS_PER_LOG: float = 1.5

@onready var _world: World = $Main/World


func _ready() -> void:
	_world.dig(GridLine.between(Vector2i(-3, -3), Vector2i(-3, 2)))
	_world.dig(GridLine.between(Vector2i(-6, -5), Vector2i(-6, -9)))
	_world.dig(GridLine.between(Vector2i(-5, -9), Vector2i(20, -9)))
	_world.dig(GridLine.between(Vector2i(3, -1), Vector2i(9, -1)))
	for number: int in LOGS:
		_world.items.drop(Vector2i(-14, -4), FloatingItems.Kind.LOG)
		_world.let_pass(SECONDS_PER_LOG)
