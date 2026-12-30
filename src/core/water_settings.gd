class_name WaterSettings
extends Resource
## How far water reaches. The amounts are units of water per river, see RiverCourse.strength.

enum Level { DRY, LOW, MIDDLE, HIGH }

## The part of a river that each channel takes away from it.
@export_range(0.05, 1.0, 0.05) var channel_share: float = 0.3
## What a channel loses with each cell. Rivers lose nothing on their way.
@export var loss_per_cell: int = 1
## With less water than this a cell is dry.
@export var low_from: int = 4
@export var middle_from: int = 12
@export var high_from: int = 24
## How fast the water and everything on it drifts, in cells per second.
@export var low_speed: float = 0.35
@export var middle_speed: float = 0.6
@export var high_speed: float = 0.9


func level(amount: int) -> Level:
	if amount >= high_from:
		return Level.HIGH
	if amount >= middle_from:
		return Level.MIDDLE
	return Level.LOW if amount >= low_from else Level.DRY


func speed(at: Level) -> float:
	match at:
		Level.HIGH:
			return high_speed
		Level.MIDDLE:
			return middle_speed
		Level.LOW:
			return low_speed
		_:
			return 0.0
