class_name Crops
extends RefCounted
## Grain on a few cells. It grows from stubble until it is ripe, and stays so until it is reaped.

enum Stage { STUBBLE, SPROUTS, GREEN, RIPE }

## The stage lasts from this part of the time on.
const STARTS: Dictionary[Stage, float] = {
	Stage.SPROUTS: 0.15,
	Stage.GREEN: 0.5,
	Stage.RIPE: 1.0,
}

## From 0 after the harvest to 1 when it is ripe.
var _growth: Dictionary[Vector2i, float] = {}
var _seconds_to_ripen: float


## The cells do not start alike, so that they do not all become ripe at once.
func _init(sown: Array[Vector2i], seconds_to_ripen: float) -> void:
	_seconds_to_ripen = seconds_to_ripen
	for index: int in sown.size():
		_growth[sown[index]] = 0.5 * index / sown.size()


func cells() -> Array[Vector2i]:
	return _growth.keys()


func stage(cell: Vector2i) -> Stage:
	var reached: Stage = Stage.STUBBLE
	for next: Stage in STARTS:
		if _growth[cell] >= STARTS[next]:
			reached = next
	return reached


func is_ripe(cell: Vector2i) -> bool:
	return _growth.has(cell) and stage(cell) == Stage.RIPE


func reap(cell: Vector2i) -> void:
	_growth[cell] = 0.0


func grow(seconds: float) -> void:
	for cell: Vector2i in _growth:
		_growth[cell] = minf(_growth[cell] + seconds / _seconds_to_ripen, 1.0)
