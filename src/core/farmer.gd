class_name Farmer
extends Worker
## Reaps the ripe grain of their own field, and brings a sheaf home from each cell.

var _crops: Crops


func _init(
	land: Land,
	items: FloatingItems,
	settings: WorkerSettings,
	crops: Crops,
	home: Vector2i,
	water_side: Vector2i
) -> void:
	super(land, items, settings, FloatingItems.Kind.GRAIN, home, water_side)
	_crops = crops


func _is_free(cell: Vector2i) -> bool:
	return _crops.is_ripe(cell)


func _finish(cell: Vector2i) -> void:
	_crops.reap(cell)
