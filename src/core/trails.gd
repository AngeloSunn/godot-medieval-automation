class_name Trails
extends RefCounted
## How worn the ground is. It wears out where people walk and around buildings, and recovers when
## nobody comes any more.

## Points beside each other in a cell, because a trail is narrower than a cell.
const POINTS_PER_CELL: int = 2
## Points that are less worn than this are forgotten.
const LEAST: float = 0.01

var _settings: TrailSettings
var _wear: Dictionary[Vector2i, float] = {}
var _seconds: float = 0.0


func _init(settings: TrailSettings) -> void:
	_settings = settings


## How worn a point is, from 0 to 1.
func wear_at(point: Vector2i) -> float:
	return _wear.get(point, 0.0)


func worn_points() -> Array[Vector2i]:
	return _wear.keys()


func advance(settlement: Settlement, seconds: float) -> void:
	for building: Building in settlement.buildings:
		var worker: Worker = building.worker as Worker
		if worker != null and worker.is_walking():
			_tread(worker.place, _settings.wear_per_second * seconds)
	_seconds += seconds
	if _seconds >= 1.0:
		_recover(_settings.recovery_per_second * _seconds)
		_wear_out_around(settlement.buildings, _settings.building_wear_per_second * _seconds)
		_seconds = 0.0


## Spreads over the four points around the place.
func _tread(place: Vector2, amount: float) -> void:
	var exact: Vector2 = place * POINTS_PER_CELL - Vector2(0.5, 0.5)
	var corner: Vector2i = Vector2i(exact.floor())
	var part: Vector2 = exact - Vector2(corner)
	_add(corner, amount * (1.0 - part.x) * (1.0 - part.y))
	_add(corner + Vector2i(1, 0), amount * part.x * (1.0 - part.y))
	_add(corner + Vector2i(0, 1), amount * (1.0 - part.x) * part.y)
	_add(corner + Vector2i(1, 1), amount * part.x * part.y)


func _wear_out_around(buildings: Array[Building], amount: float) -> void:
	for building: Building in buildings:
		for cell: Vector2i in building.cells():
			for x: int in POINTS_PER_CELL:
				for y: int in POINTS_PER_CELL:
					_add(cell * POINTS_PER_CELL + Vector2i(x, y), amount)


func _add(point: Vector2i, amount: float) -> void:
	_wear[point] = minf(wear_at(point) + amount, 1.0)


func _recover(amount: float) -> void:
	for point: Vector2i in _wear.keys():
		_wear[point] -= amount
		if _wear[point] < LEAST:
			_wear.erase(point)
