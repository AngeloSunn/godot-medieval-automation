class_name Showcase
extends Node
## A settlement that has been at work for a while, to show the game to others. It can be played on.
## Each trade has a place of its own along the big river: a camp of woodcutters, a sawmill, a farm
## and two mills. A hamlet lives from a channel that runs dry behind it.

const HUT: Building.Kind = Building.Kind.WOODCUTTER_HUT
const SAWMILL: Building.Kind = Building.Kind.SAWMILL
const FIELD: Building.Kind = Building.Kind.GRAIN_FIELD
const GRAIN_MILL: Building.Kind = Building.Kind.GRAIN_MILL
const STORE: Building.Kind = Building.Kind.STOREHOUSE

## Each from its first cell to its last one.
const CHANNELS: Array[Array] = [
	[Vector2i(-18, -7), Vector2i(-18, -2)],
	[Vector2i(-17, -2), Vector2i(-4, -2)],
	[Vector2i(-4, -3), Vector2i(-4, -5)],
	[Vector2i(-4, -1), Vector2i(-4, 3)],
]
## The kind of each building, the cell in front of it, and the side of the water.
const BUILDINGS: Array[Array] = [
	[HUT, Vector2i(-15, -9), Vector2i.DOWN],
	[HUT, Vector2i(-11, -9), Vector2i.DOWN],
	[SAWMILL, Vector2i(-2, -9), Vector2i.DOWN],
	[STORE, Vector2i(1, -6), Vector2i.LEFT],
	[FIELD, Vector2i(-1, 6), Vector2i.RIGHT],
	[FIELD, Vector2i(1, 5), Vector2i.LEFT],
	[GRAIN_MILL, Vector2i(12, -3), Vector2i.DOWN],
	[STORE, Vector2i(16, -1), Vector2i.UP],
	[GRAIN_MILL, Vector2i(22, -3), Vector2i.DOWN],
	[STORE, Vector2i(27, -1), Vector2i.UP],
	[HUT, Vector2i(-13, -1), Vector2i.UP],
	[SAWMILL, Vector2i(-10, -3), Vector2i.DOWN],
	[STORE, Vector2i(-6, -1), Vector2i.UP],
]

@export var planks: int = 120
## How long they have been at work.
@export var seconds_before: float = 170.0

@onready var _world: World = $Main/World


func _ready() -> void:
	_world.settlement.supplies[FloatingItems.Kind.PLANK] = planks
	for channel: Array in CHANNELS:
		var from: Vector2i = channel[0]
		var to: Vector2i = channel[1]
		_world.dig(GridLine.between(from, to))
	for entry: Array in BUILDINGS:
		var kind: Building.Kind = entry[0]
		var front: Vector2i = entry[1]
		var side: Vector2i = entry[2]
		_world.settlement.build(_world.settlement.plan(kind, front, side))
	_world.let_pass(seconds_before)
