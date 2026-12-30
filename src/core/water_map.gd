class_name WaterMap
extends RefCounted
## Which cells hold how much water, and where it flows. Channels get their water from the greatest
## river they are connected to. They run dry when they are too long, or when too many branches
## share the water. Each channel also takes water from its river, so a river can run dry too.

const SIDES: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var _settings: WaterSettings
var _rivers: Array[River] = []
var _river_of: Dictionary[Vector2i, River] = {}
var _carved: Dictionary[Vector2i, bool] = {}
var _amounts: Dictionary[Vector2i, int] = {}
var _outflows: Dictionary[Vector2i, Array] = {}
## Water that channels bring to river cells.
var _gains: Dictionary[Vector2i, int] = {}


func _init(settings: WaterSettings) -> void:
	_settings = settings


func add_river(course: RiverCourse) -> void:
	var river: River = River.new(course)
	_rivers.append(river)
	_rivers.sort_custom(func(a: River, b: River) -> bool: return a.strength > b.strength)
	for cell: Vector2i in river.cells:
		_river_of[cell] = river
		_carved.erase(cell)
	_update()


## Digs a channel cell. Returns false when there is a river or a channel already.
func carve(cell: Vector2i) -> bool:
	if has_bed(cell):
		return false
	_carved[cell] = true
	_update()
	return true


## Closes a channel cell again. Returns false when there is no channel. Rivers cannot be closed.
func fill_in(cell: Vector2i) -> bool:
	if not _carved.erase(cell):
		return false
	_update()
	return true


func is_carved(cell: Vector2i) -> bool:
	return _carved.has(cell)


## True for rivers and channels, with or without water.
func has_bed(cell: Vector2i) -> bool:
	return _carved.has(cell) or _river_of.has(cell)


func beds() -> Array[Vector2i]:
	var cells: Array[Vector2i] = _river_of.keys()
	cells.append_array(_carved.keys())
	return cells


## The water that flows through a cell, or 0 when it is dry.
func amount(cell: Vector2i) -> int:
	return _amounts.get(cell, 0)


func level(cell: Vector2i) -> WaterSettings.Level:
	return _settings.level(amount(cell))


## In cells per second, 0 where it is dry.
func speed(cell: Vector2i) -> float:
	return _settings.speed(level(cell))


## The side where a river leaves the map, or zero everywhere else.
func mouth_way(cell: Vector2i) -> Vector2i:
	var river: River = _river_of.get(cell)
	if river == null or river.cells[-1] != cell or not is_wet(cell) or river.cells.size() < 2:
		return Vector2i.ZERO
	return cell - river.cells[-2]


func is_wet(cell: Vector2i) -> bool:
	return _amounts.has(cell)


## The neighbours that the water flows on to: several at a fork, none at a dead end or the mouth.
func outflows(cell: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if _outflows.has(cell):
		cells.assign(_outflows[cell])
	return cells


func _update() -> void:
	_amounts.clear()
	_outflows.clear()
	_gains.clear()
	# why: the greatest river first, and each from its spring down. So a channel that touches several
	# places is fed by the greatest river, and one that leaves and rejoins a river flows downstream.
	for river: River in _rivers:
		_run(river)


func _run(river: River) -> void:
	var water: int = river.strength
	for index: int in river.cells.size():
		var cell: Vector2i = river.cells[index]
		water += _gains.get(cell, 0)
		if water < _settings.low_from:
			water = 0
			continue
		_set_water(cell, water)
		var channels: Array[Vector2i] = _dry_channels_beside(cell)
		var fed: Array[Vector2i] = []
		for channel: Vector2i in channels:
			var share: int = ceili(water * _settings.channel_share)
			if share >= _settings.low_from:
				water -= share
				_set_water(channel, share)
				fed.append(channel)
		if index + 1 < river.cells.size() and water >= _settings.low_from:
			_outflows[cell].append(river.cells[index + 1])
		_outflows[cell].append_array(fed)
		_flood(fed, river, index)


## Fills the channels behind these cells until the water is used up, and lets them run into rivers.
func _flood(open: Array[Vector2i], river: River, index: int) -> void:
	while not open.is_empty():
		var cell: Vector2i = open.pop_front()
		var channels: Array[Vector2i] = _dry_channels_beside(cell)
		var mouths: Array[Vector2i] = _mouths_beside(cell, river, index)
		var ways: int = channels.size() + mouths.size()
		if ways == 0:
			continue
		var share: int = floori(float(_amounts[cell] - _settings.loss_per_cell) / ways)
		if share < _settings.low_from:
			continue
		for channel: Vector2i in channels:
			_set_water(channel, share)
		for mouth: Vector2i in mouths:
			_gains[mouth] = _gains.get(mouth, 0) + share
		_outflows[cell].append_array(channels + mouths)
		open.append_array(channels)


func _set_water(cell: Vector2i, water: int) -> void:
	_amounts[cell] = water
	_outflows[cell] = []


func _dry_channels_beside(cell: Vector2i) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for side: Vector2i in SIDES:
		if _carved.has(cell + side) and not _amounts.has(cell + side):
			found.append(cell + side)
	return found


## River cells that a channel can run into: further down its own river, or in a lesser one.
func _mouths_beside(cell: Vector2i, from: River, index: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for side: Vector2i in SIDES:
		var river: River = _river_of.get(cell + side)
		if river == null:
			continue
		if river == from and river.cells.find(cell + side) > index:
			found.append(cell + side)
		elif _rivers.find(river) > _rivers.find(from):
			found.append(cell + side)
	return found


class River:
	extends RefCounted
	var cells: Array[Vector2i]
	var strength: int

	func _init(course: RiverCourse) -> void:
		cells = course.cells()
		strength = course.strength
