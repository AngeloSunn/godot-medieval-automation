class_name Settlement
extends RefCounted
## Everything that the player has built on the map.

const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK

var land: Land
var buildings: Array[Building] = []
## Goods that lie in no storehouse: those from the start, and those of torn down buildings.
var supplies: Dictionary[FloatingItems.Kind, int] = {}

var _water: WaterMap
var _items: FloatingItems
var _settings: SettlementSettings


func _init(
	ground: Land, water: WaterMap, items: FloatingItems, settings: SettlementSettings
) -> void:
	land = ground
	for goods: FloatingItems.Kind in FloatingItems.Kind.values():
		supplies[goods] = 0
	supplies[PLANK] = settings.starting_planks
	_water = water
	_items = items
	_settings = settings


## All goods of this kind that the settlement can use.
func stock(goods: FloatingItems.Kind) -> int:
	var sum: int = supplies[goods]
	for storehouse: Storehouse in _storehouses():
		sum += storehouse.stock.get(goods, 0)
	return sum


## In planks.
func cost(kind: Building.Kind) -> int:
	return _settings.costs[kind]


func can_pay(kind: Building.Kind) -> bool:
	return stock(PLANK) >= cost(kind)


## A building that is not on the map yet.
func plan(kind: Building.Kind, front: Vector2i, side: Vector2i) -> Building:
	match kind:
		Building.Kind.SAWMILL:
			return Mill.new(kind, front, side, _water, _items, _settings.sawmill)
		Building.Kind.GRAIN_MILL:
			return Mill.new(kind, front, side, _water, _items, _settings.grain_mill)
		Building.Kind.GRAIN_FIELD:
			return GrainField.new(front, side, land, _water, _items, _settings.grain_field)
		Building.Kind.WOODCUTTER_HUT:
			return WoodcutterHut.new(
				front, side, land, _items, _settings.woodcutter, _settings.slide_seconds
			)
		_:
			return Storehouse.new(front, side, _items, _settings.storehouse)


## A building needs free land, and a river or channel that no other building uses at that place.
func fits(building: Building) -> bool:
	var water: Vector2i = building.water_cell()
	if not _water.has_bed(water) or _is_in_use(water):
		return false
	return building.cells().all(land.can_build)


func can_build(building: Building) -> bool:
	return fits(building) and can_pay(building.kind())


func build(building: Building) -> bool:
	if not can_build(building):
		return false
	_pay(cost(building.kind()))
	buildings.append(building)
	for cell: Vector2i in building.cells():
		land.occupy(cell, building.is_walkable(cell))
	return true


## Tears down what stands on this cell. What a storehouse holds, and the planks that it is
## made of, are kept.
func remove_at(cell: Vector2i) -> bool:
	for building: Building in buildings:
		if cell in building.cells():
			building.leave()
			supplies[PLANK] += cost(building.kind())
			_keep_goods(building as Storehouse)
			building.cells().map(land.vacate)
			buildings.erase(building)
			return true
	return false


func advance(seconds: float) -> void:
	land.forest.advance(seconds)
	for building: Building in buildings:
		building.advance(seconds)


func _is_in_use(water: Vector2i) -> bool:
	return buildings.any(func(building: Building) -> bool: return building.water_cell() == water)


## The storehouse is null for another kind of building.
func _keep_goods(storehouse: Storehouse) -> void:
	if storehouse == null:
		return
	for goods: FloatingItems.Kind in storehouse.stock:
		supplies[goods] += storehouse.stock[goods]


## Uses up the loose planks first, and then those in the storehouses.
func _pay(price: int) -> void:
	var owed: int = price - mini(price, supplies[PLANK])
	supplies[PLANK] -= price - owed
	for storehouse: Storehouse in _storehouses():
		owed -= storehouse.hand_out(PLANK, owed)


func _storehouses() -> Array[Storehouse]:
	var found: Array[Storehouse] = []
	for building: Building in buildings:
		if building is Storehouse:
			found.append(building)
	return found
