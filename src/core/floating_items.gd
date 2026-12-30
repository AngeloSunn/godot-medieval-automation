class_name FloatingItems
extends RefCounted
## Things that drift on the water. Where it ends they pile up, and the pile blocks those behind.
## At the mouth of a river they leave the map.

## Something fell into the water of a cell, or was pulled out of it.
signal splashed(cell: Vector2i, has_fallen: bool)

enum Kind { LOG, PLANK, GRAIN, FLOUR }

## The room that an item needs, in parts of a cell.
const GAP: float = 0.5
const MIDDLE: float = 0.5
## How far from the middle of a cell a hook reaches an item.
const HOOK_REACH: float = 0.3
## Behind this place an item no longer blocks those that go another way.
const PAST_THE_FORK: float = 0.75

var _water: WaterMap
var _items: Dictionary[Vector2i, Array] = {}
var _turns: Dictionary[Vector2i, int] = {}
## Where the last item came from, so that two streams that meet take turns.
var _last_sources: Dictionary[Vector2i, Vector2i] = {}


func _init(water: WaterMap) -> void:
	_water = water


## Puts an item into the middle of a river or channel. Returns false on land or when it is full.
func drop(cell: Vector2i, kind: Kind) -> bool:
	if not _water.has_bed(cell):
		return false
	for other: Item in _in_cell(cell):
		if absf(other.way - MIDDLE) < GAP:
			return false
	var item: Item = Item.new()
	item.kind = kind
	item.cell = cell
	item.to = _pick_way(cell, Vector2i.RIGHT)
	item.from = -item.to
	for side: Vector2i in WaterMap.SIDES:
		if side != item.to and cell in _water.outflows(cell + side):
			item.from = side
	item.way = MIDDLE
	_add(item)
	splashed.emit(cell, true)
	return true


## Takes an item of this kind out of the water. Returns false when there is none.
func take(cell: Vector2i, kind: Kind) -> bool:
	for item: Item in _in_cell(cell):
		if item.kind == kind and not item.is_held:
			return lift(item)
	return false


## Stops an item of this kind near the middle of a cell, so that it can be lifted. Returns null when
## there is none.
func hold(cell: Vector2i, kind: Kind) -> Item:
	for item: Item in _in_cell(cell):
		if item.kind == kind and not item.is_held and absf(item.way - MIDDLE) <= HOOK_REACH:
			item.is_held = true
			return item
	return null


func release(item: Item) -> void:
	item.is_held = false


## Takes this item out of the water. Returns false when it is not there any more.
func lift(item: Item) -> bool:
	if item not in _in_cell(item.cell):
		return false
	_remove(item)
	splashed.emit(item.cell, false)
	return true


func all() -> Array[Item]:
	var found: Array[Item] = []
	for cell: Vector2i in _items:
		found.append_array(_in_cell(cell))
	return found


func count_in(cell: Vector2i) -> int:
	return _in_cell(cell).size()


## Lets everything drift for a moment.
func advance(seconds: float) -> void:
	var arrivals: Dictionary[Vector2i, Array] = {}
	for cell: Vector2i in _items.keys():
		var step: float = _water.speed(cell) * seconds
		for item: Item in _in_cell(cell):
			if item.is_held:
				continue
			_look_for_a_free_way(item)
			item.way = maxf(item.way, minf(item.way + step, _limit(item)))
			if item.way < 1.0:
				continue
			if _water.mouth_way(cell) == item.to:
				_remove(item)
			else:
				var waiting: Array = arrivals.get_or_add(cell + item.to, [])
				waiting.append(item)
	for cell: Vector2i in arrivals:
		_let_one_in(cell, arrivals[cell])


## Call this after the water has changed. What lies in a closed channel is buried.
func follow_water() -> void:
	for cell: Vector2i in _items.keys():
		if not _water.has_bed(cell):
			_items.erase(cell)
			continue
		var ways: Array[Vector2i] = _ways(cell)
		for item: Item in _in_cell(cell):
			if item.to in ways or ways.is_empty():
				continue
			if item.from in ways:
				var ahead: Vector2i = item.from
				item.from = item.to
				item.to = ahead
				item.way = 1.0 - item.way
			else:
				item.to = _pick_way(cell, item.to)


func _look_for_a_free_way(item: Item) -> void:
	if item.way > MIDDLE or _has_room(item.cell, item.to):
		return
	var way: Vector2i = _pick_way(item.cell, item.to)
	if _has_room(item.cell, way):
		item.to = way


## How far an item can drift before it touches the next one, or the end of the water.
func _limit(item: Item) -> float:
	var limit: float = 1.0
	if item.to not in _ways(item.cell):
		limit = MIDDLE
	elif _water.mouth_way(item.cell) != item.to:
		limit = minf(1.0 + _last_way(item.cell + item.to) - GAP, 1.0)
	for other: Item in _in_cell(item.cell):
		if other.way > item.way and (other.to == item.to or other.way < PAST_THE_FORK):
			limit = minf(limit, other.way - GAP)
	return limit


func _let_one_in(cell: Vector2i, waiting: Array) -> void:
	if _last_way(cell) < GAP:
		return
	var next: Item = waiting[0]
	for item: Item in waiting:
		if item.cell != _last_sources.get(cell, cell):
			next = item
			break
	if next.cell == _last_sources.get(cell, cell) and _is_another_stream_near(cell, next.cell):
		return
	_remove(next)
	_last_sources[cell] = next.cell
	next.from = next.cell - cell
	next.cell = cell
	next.way = 0.0
	next.to = _pick_way(cell, -next.from)
	_add(next)


# why: the faster stream always arrives first, so without this the slower one would never get in
func _is_another_stream_near(cell: Vector2i, source: Vector2i) -> bool:
	for side: Vector2i in WaterMap.SIDES:
		if cell + side == source or _water.speed(cell + side) == 0.0:
			continue
		for item: Item in _in_cell(cell + side):
			if item.to == -side and item.way > MIDDLE and -side in _ways(cell + side):
				return true
	return false


## Takes turns between the ways that have room. Without any water going on, the given one stays.
func _pick_way(cell: Vector2i, otherwise: Vector2i) -> Vector2i:
	var ways: Array[Vector2i] = _ways(cell)
	if ways.is_empty():
		return otherwise
	var turn: int = _turns.get(cell, 0)
	for offset: int in ways.size():
		var way: Vector2i = ways[(turn + offset) % ways.size()]
		if _has_room(cell, way):
			_turns[cell] = turn + offset + 1
			return way
	return otherwise if otherwise in ways else ways[0]


func _ways(cell: Vector2i) -> Array[Vector2i]:
	var ways: Array[Vector2i] = []
	for next: Vector2i in _water.outflows(cell):
		ways.append(next - cell)
	var mouth: Vector2i = _water.mouth_way(cell)
	if mouth != Vector2i.ZERO:
		ways.append(mouth)
	return ways


func _has_room(cell: Vector2i, way: Vector2i) -> bool:
	return way in _ways(cell) and _last_way(cell + way) >= GAP


## How far the last item in a cell has come.
func _last_way(cell: Vector2i) -> float:
	var last: float = INF
	for item: Item in _in_cell(cell):
		last = minf(last, item.way)
	return last


func _in_cell(cell: Vector2i) -> Array[Item]:
	var items: Array[Item] = []
	if _items.has(cell):
		items.assign(_items[cell])
	return items


func _add(item: Item) -> void:
	var items: Array = _items.get_or_add(item.cell, [])
	items.append(item)


func _remove(item: Item) -> void:
	_items[item.cell].erase(item)
	if _items[item.cell].is_empty():
		_items.erase(item.cell)


class Item:
	extends RefCounted
	var kind: Kind
	var cell: Vector2i
	## The sides that it came in from and goes out to.
	var from: Vector2i
	var to: Vector2i
	## See FlowPath.
	var way: float
	## True while it hangs on a hook.
	var is_held: bool = false
