class_name Works
extends RefCounted
## The machine inside a mill. It works on one item at a time while the wheel turns.

## Set by the mill, which knows the water.
var is_turning: bool = false
## Those that are done and lie ready.
var finished: int = 0

var _is_loaded: bool = false
var _seconds: float = 0.0
var _seconds_per_item: float
var _yield_per_item: int


func _init(seconds_per_item: float, yield_per_item: int) -> void:
	_seconds_per_item = seconds_per_item
	_yield_per_item = yield_per_item


func is_working() -> bool:
	return _is_loaded


func is_empty() -> bool:
	return not _is_loaded and finished == 0


func load_item() -> void:
	_is_loaded = true
	_seconds = 0.0


func advance(seconds: float) -> void:
	if not is_turning or not _is_loaded:
		return
	_seconds += seconds
	if _seconds >= _seconds_per_item:
		_is_loaded = false
		finished = _yield_per_item


## Hands out everything that lies ready.
func empty() -> int:
	var count: int = finished
	finished = 0
	return count
