class_name Storehouse
extends Building
## Lifts goods out of the water with a crane and keeps them.
## Those that it has no room for drift past.

## How many lie here of each kind that it takes.
var stock: Dictionary[FloatingItems.Kind, int] = {}

var _items: FloatingItems
var _settings: StorehouseSettings
var _is_lifting: bool = false
var _lifted: FloatingItems.Kind
var _seconds: float = 0.0


func _init(
	at: Vector2i, water_side: Vector2i, items: FloatingItems, settings: StorehouseSettings
) -> void:
	super(at, water_side)
	_items = items
	_settings = settings
	for goods: FloatingItems.Kind in settings.kinds:
		stock[goods] = 0


func kind() -> Kind:
	return Kind.STOREHOUSE


## From 0 when it has none of this kind to 1 when it has no more room for it.
func fullness(goods: FloatingItems.Kind) -> float:
	return float(stock[goods]) / _settings.capacity


## How far the crane has come with its load, from 0 to 1. It is 0 while it waits.
func lift() -> float:
	return minf(_seconds / _settings.seconds_per_item, 1.0) if _is_lifting else 0.0


## What hangs on the crane. Only means something while it lifts.
func lifted() -> FloatingItems.Kind:
	return _lifted


func advance(seconds: float) -> void:
	if _is_lifting:
		_seconds += seconds
		if _seconds < _settings.seconds_per_item:
			return
		stock[_lifted] += 1
	_seconds = 0.0
	_is_lifting = _take_next()


## Hands out up to this many, and returns how many there were.
func hand_out(goods: FloatingItems.Kind, wanted: int) -> int:
	var given: int = mini(wanted, stock[goods])
	stock[goods] -= given
	return given


func _take_next() -> bool:
	for goods: FloatingItems.Kind in stock:
		if stock[goods] < _settings.capacity and _items.take(water_cell(), goods):
			_lifted = goods
			return true
	return false
