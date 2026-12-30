class_name MillHand
extends Person
## Pulls an item out of the water with a boat hook, brings it to the machine, waits until it is
## done, and puts what came of it back into the water.

enum Task { WAIT, HOOK, CARRY_IN, LOAD, WATCH, TAKE, CARRY_OUT, THROW }

## The part of the pull after which the item leaves the water.
const LIFT_FROM: float = 0.4

var task: Task = Task.WAIT

var _works: Works
var _water: WaterMap
var _items: FloatingItems
var _settings: MillSettings
## The water cells in reach of the hook, the best one first, and the way to look for each.
var _reach: Dictionary[Vector2i, Vector2i]
var _bank: Vector2
var _machine: Vector2
var _machine_side: Vector2i
## What hangs on the hook while it is still in the water.
var _hooked: FloatingItems.Item
## How many they still have to throw.
var _carried: int = 0
var _has_let_go: bool = false


func _init(
	works: Works,
	water: WaterMap,
	items: FloatingItems,
	settings: MillSettings,
	reach: Dictionary[Vector2i, Vector2i],
	bank: Vector2,
	machine: Vector2,
	machine_side: Vector2i
) -> void:
	_works = works
	_water = water
	_items = items
	_settings = settings
	_reach = reach
	_bank = bank
	_machine = machine
	_machine_side = machine_side
	place = bank
	heading = reach.values()[0]


## How much of the task is done, from 0 to 1. Only for tasks that take a fixed time.
func progress() -> float:
	return minf(task_seconds / _duration(), 1.0)


func advance(seconds: float) -> void:
	task_seconds += seconds
	match task:
		Task.WAIT when _works.is_turning and _works.is_empty():
			_look_for_an_item()
		Task.HOOK:
			_pull()
		Task.CARRY_IN when _walk(_machine, seconds):
			heading = _machine_side
			_begin(Task.LOAD)
		Task.LOAD when progress() >= 1.0:
			_works.load_item()
			_begin(Task.WATCH)
		Task.WATCH when _works.finished > 0:
			_begin(Task.TAKE)
		Task.TAKE when progress() >= 1.0:
			_carried = _works.empty()
			_begin(Task.CARRY_OUT)
		Task.CARRY_OUT when _walk(_bank, seconds):
			heading = _reach[_dropping_cell()]
			_begin(Task.THROW)
		Task.THROW when not _has_let_go and progress() >= LET_GO_AT:
			_has_let_go = _items.drop(_dropping_cell(), _settings.gives)
			if not _has_let_go:
				# why: they stop in the middle of the movement until there is room
				task_seconds -= seconds
		Task.THROW when progress() >= 1.0:
			_carried -= 1
			_begin(Task.THROW if _carried > 0 else Task.WAIT)


func leave() -> void:
	if _hooked != null:
		_items.release(_hooked)


func _look_for_an_item() -> void:
	for cell: Vector2i in _reach:
		_hooked = _items.hold(cell, _settings.takes)
		if _hooked != null:
			heading = _reach[cell]
			_begin(Task.HOOK)
			return


func _pull() -> void:
	if _hooked != null and progress() >= LIFT_FROM:
		var is_out: bool = _items.lift(_hooked)
		_hooked = null
		if not is_out:
			_begin(Task.WAIT)
	elif progress() >= 1.0:
		_begin(Task.CARRY_IN)


func _dropping_cell() -> Vector2i:
	for cell: Vector2i in _reach:
		if _water.is_wet(cell):
			return cell
	return _reach.keys()[-1]


## Returns true when they are there.
func _walk(to: Vector2, seconds: float) -> bool:
	var way: Vector2 = to - place
	if absf(way.x) > absf(way.y):
		heading = Vector2i(roundi(signf(way.x)), 0)
	elif way != Vector2.ZERO:
		heading = Vector2i(0, roundi(signf(way.y)))
	place = place.move_toward(to, _settings.cells_per_second * seconds)
	return place == to


func _begin(next: Task) -> void:
	task = next
	task_seconds = 0.0
	_has_let_go = false


func _duration() -> float:
	return _settings.hook_seconds if task == Task.HOOK else _settings.handle_seconds
