class_name Land
extends RefCounted
## What each cell of the map has room for: walking, digging and building.

const STRAIGHT: float = 1.0
const DIAGONAL: float = 1.42

var forest: Forest

var _area: Rect2i
var _water: WaterMap
## The cells below buildings. True where people can still walk.
var _built: Dictionary[Vector2i, bool] = {}


func _init(area: Rect2i, water: WaterMap, trees: Forest) -> void:
	_area = area
	_water = water
	forest = trees


## Grown trees are in the way. Stumps and young trees are not, but they do not grow back.
func can_dig(cell: Vector2i) -> bool:
	return _area.has_point(cell) and not _built.has(cell) and not forest.is_grown(cell)


func can_build(cell: Vector2i) -> bool:
	return can_dig(cell) and not _water.has_bed(cell)


func can_walk(cell: Vector2i) -> bool:
	if not _area.has_point(cell) or _water.has_bed(cell) or not _built.get(cell, true):
		return false
	var tree: Forest.Plant = forest.tree_at(cell)
	return tree == null or tree.stage == Forest.Stage.STUMP


## Returns false when there is a river or a channel already.
func dig(cell: Vector2i) -> bool:
	forest.uproot(cell)
	return _water.carve(cell)


func occupy(cell: Vector2i, is_walkable: bool) -> void:
	forest.uproot(cell)
	_built[cell] = is_walkable


func vacate(cell: Vector2i) -> void:
	_built.erase(cell)


## The shortest way on foot to a cell that fits, with both ends. It is empty when there is none.
## Nobody goes further from the middle than the reach, or cuts the corner of an obstacle.
func way_to_nearest(
	from: Vector2i, fits: Callable, middle: Vector2i, reach: float
) -> Array[Vector2i]:
	var lengths: Dictionary[Vector2i, float] = {from: 0.0}
	var sources: Dictionary[Vector2i, Vector2i] = {}
	var open: Array[Vector2i] = [from]
	while not open.is_empty():
		var cell: Vector2i = _take_nearest(open, lengths)
		if fits.call(cell):
			return _way_back(cell, sources)
		for next: Vector2i in _steps_from(cell):
			if Vector2(next - middle).length() > reach:
				continue
			var step: float = STRAIGHT if next.x == cell.x or next.y == cell.y else DIAGONAL
			var length: float = lengths[cell] + step
			if length < lengths.get(next, INF):
				if not lengths.has(next):
					open.append(next)
				lengths[next] = length
				sources[next] = cell
	return []


func _take_nearest(open: Array[Vector2i], lengths: Dictionary[Vector2i, float]) -> Vector2i:
	var best: int = 0
	for index: int in open.size():
		if lengths[open[index]] < lengths[open[best]]:
			best = index
	return open.pop_at(best)


func _steps_from(cell: Vector2i) -> Array[Vector2i]:
	var steps: Array[Vector2i] = []
	for side: Vector2i in WaterMap.SIDES:
		if can_walk(cell + side):
			steps.append(cell + side)
	for corner: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]:
		var is_open: bool = can_walk(cell + Vector2i(corner.x, 0))
		is_open = is_open and can_walk(cell + Vector2i(0, corner.y))
		if is_open and can_walk(cell + corner):
			steps.append(cell + corner)
	return steps


func _way_back(end: Vector2i, sources: Dictionary[Vector2i, Vector2i]) -> Array[Vector2i]:
	var way: Array[Vector2i] = [end]
	while sources.has(way[0]):
		way.push_front(sources[way[0]])
	return way
