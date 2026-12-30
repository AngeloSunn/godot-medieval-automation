class_name Mill
extends Building
## A machine with a water wheel, and a mill hand who brings it work from the river.

var works: Works

var _kind: Kind
var _water: WaterMap
var _settings: MillSettings


func _init(
	building_kind: Kind,
	at: Vector2i,
	water_side: Vector2i,
	water: WaterMap,
	items: FloatingItems,
	settings: MillSettings
) -> void:
	super(at, water_side)
	_kind = building_kind
	_water = water
	_settings = settings
	works = Works.new(settings.seconds_per_item, settings.yield_per_item)
	# why: beside the wheel there is more room for the hook, but only the wheel surely has water
	var reach: Dictionary[Vector2i, Vector2i] = {
		water_cell() + near_way(): side,
		water_cell(): side - near_way(),
	}
	worker = MillHand.new(
		works,
		water,
		items,
		settings,
		reach,
		_place_of(settings.bank_spot),
		_place_of(settings.machine_spot),
		-near_way()
	)


func kind() -> Kind:
	return _kind


## Cells per second of the water at the wheel. It is negative when it flows the other way.
func wheel_speed() -> float:
	if not _has_enough_water():
		return 0.0
	var speed: float = _water.speed(water_cell())
	return -speed if water_cell() - _along() in _water.outflows(water_cell()) else speed


func advance(seconds: float) -> void:
	works.is_turning = _has_enough_water()
	works.advance(seconds)
	super(seconds)


func _has_enough_water() -> bool:
	return _water.level(water_cell()) >= _settings.needed_level


func _place_of(spot: Vector2) -> Vector2:
	return middle() + Vector2(near_way()) * spot.x + Vector2(side) * spot.y
