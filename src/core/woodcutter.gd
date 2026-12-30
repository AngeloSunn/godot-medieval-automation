class_name Woodcutter
extends Worker
## Fells trees, brings home a log from each, and lets it slide down into the water.

var _chute: Chute


func _init(
	land: Land,
	items: FloatingItems,
	settings: WorkerSettings,
	chute: Chute,
	home: Vector2i,
	water_side: Vector2i
) -> void:
	super(land, items, settings, FloatingItems.Kind.LOG, home, water_side)
	_chute = chute


func _is_free(cell: Vector2i) -> bool:
	return _land.forest.is_free(cell)


func _is_there(cell: Vector2i) -> bool:
	return _land.forest.is_grown(cell)


func _claim(cell: Vector2i) -> void:
	_land.forest.claim(cell)


func _release(cell: Vector2i) -> void:
	_land.forest.release(cell)


func _spot_of(cell: Vector2i) -> Vector2:
	return Forest.place_of(cell)


func _finish(cell: Vector2i) -> void:
	_land.forest.fell(cell, _cell - cell)


func _is_settled(cell: Vector2i) -> bool:
	var tree: Forest.Plant = _land.forest.tree_at(cell)
	return tree == null or tree.stage != Forest.Stage.FALLING


func _give() -> bool:
	return _chute.put(_gives)
