class_name GrainField
extends Building
## Grain around a landing, and the farmer who reaps it. It grows while there is water beside it.

var crops: Crops

var _water: WaterMap


func _init(
	at: Vector2i,
	water_side: Vector2i,
	land: Land,
	water: WaterMap,
	items: FloatingItems,
	settings: GrainFieldSettings
) -> void:
	super(at, water_side)
	_water = water
	var sown: Array[Vector2i] = cells()
	sown.erase(front)
	crops = Crops.new(sown, settings.seconds_to_ripen)
	worker = Farmer.new(land, items, settings.farmer, crops, at, water_side)


func kind() -> Kind:
	return Kind.GRAIN_FIELD


func is_walkable(_cell: Vector2i) -> bool:
	return true


func is_watered() -> bool:
	return _water.is_wet(water_cell())


func advance(seconds: float) -> void:
	if is_watered():
		crops.grow(seconds)
	super(seconds)


func _depth() -> int:
	return 3
