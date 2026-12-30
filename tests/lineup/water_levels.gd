extends Node
## The game with channels that show every water level: a long one that runs dry, one with many
## branches, a bypass, and one from the big river into the small one.

@onready var _world: World = $Main/World


func _ready() -> void:
	_dig(Vector2i(-6, -5), Vector2i(-6, -12))
	_dig(Vector2i(-5, -12), Vector2i(20, -12))
	_dig(Vector2i(3, -1), Vector2i(12, -1))
	for x: int in [5, 7, 9, 11]:
		_dig(Vector2i(x, 0), Vector2i(x, 2))
	_dig(Vector2i(-3, -3), Vector2i(-3, 0))
	_dig(Vector2i(-2, 0), Vector2i(1, 0))
	_dig(Vector2i(1, 4), Vector2i(-4, 4))
	_dig(Vector2i(-4, 5), Vector2i(-4, 9))


func _dig(from: Vector2i, to: Vector2i) -> void:
	_world.dig(GridLine.between(from, to))
