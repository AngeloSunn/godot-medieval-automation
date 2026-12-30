class_name Chute
extends RefCounted
## A slide that takes one item at a time down into the water. When there is no room, the item waits
## at its lower end.

var _items: FloatingItems
var _cell: Vector2i
var _slide_seconds: float
var _kind: FloatingItems.Kind
var _is_free: bool = true
var _seconds: float = 0.0


func _init(items: FloatingItems, into: Vector2i, slide_seconds: float) -> void:
	_items = items
	_cell = into
	_slide_seconds = slide_seconds


func is_free() -> bool:
	return _is_free


## Lays an item on its upper end. Returns false while another one is on it.
func put(kind: FloatingItems.Kind) -> bool:
	if not _is_free:
		return false
	_kind = kind
	_is_free = false
	_seconds = 0.0
	return true


## How much of the time to slide down has passed, from 0 to 1.
func progress() -> float:
	return minf(_seconds / _slide_seconds, 1.0)


func advance(seconds: float) -> void:
	if _is_free:
		return
	_seconds += seconds
	if progress() >= 1.0 and _items.drop(_cell, _kind):
		_is_free = true
