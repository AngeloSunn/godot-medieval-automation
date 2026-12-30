class_name Worker
extends Person
## Goes to the nearest place with work, carries what they get there home, and puts it into the
## water, again and again. Each trade says where its work is, and what comes of it.

enum Task { REST, GO, WORK, WATCH, CARRY, RETURN, THROW }

const RETRY_SECONDS: float = 1.0

var task: Task = Task.REST

var _land: Land
var _items: FloatingItems
var _settings: WorkerSettings
## What they throw into the water.
var _gives: FloatingItems.Kind
var _home: Vector2i
var _water_side: Vector2i
## Until they look for a way again.
var _patience: float = 0.0
var _cell: Vector2i
## The cell that they work on. They stand beside it.
var _target: Vector2i
var _has_target: bool = false
var _way: Array[Vector2i] = []
var _has_let_go: bool = false


func _init(
	land: Land,
	items: FloatingItems,
	settings: WorkerSettings,
	gives: FloatingItems.Kind,
	home: Vector2i,
	water_side: Vector2i
) -> void:
	_land = land
	_items = items
	_settings = settings
	_gives = gives
	_home = home
	_water_side = water_side
	_cell = home
	place = _middle_of(home)
	heading = water_side


func is_walking() -> bool:
	return task == Task.GO or not _way.is_empty()


func has_load() -> bool:
	return task == Task.CARRY or (task == Task.THROW and not _has_let_go)


## How much of the task is done, from 0 to 1. Only for tasks that take a fixed time.
func progress() -> float:
	return minf(task_seconds / _duration(), 1.0)


func advance(seconds: float) -> void:
	task_seconds += seconds
	_patience -= seconds
	match task:
		Task.REST when progress() >= 1.0:
			_look_for_work()
		Task.GO:
			_go(seconds)
		Task.WORK when progress() >= 1.0:
			_finish(_target)
			_has_target = false
			_begin(Task.WATCH)
			_pick_up()
		Task.WATCH:
			_pick_up()
		Task.CARRY:
			_go_home(seconds, Task.THROW)
		Task.RETURN:
			_go_home(seconds, Task.REST)
		Task.THROW when not _has_let_go and progress() >= LET_GO_AT:
			_has_let_go = _give()
			if not _has_let_go:
				# why: they stop in the middle of the movement until there is room
				task_seconds -= seconds
		Task.THROW when progress() >= 1.0:
			_begin(Task.REST)


func leave() -> void:
	if _has_target:
		_release(_target)


## True when there is work on this cell that nobody else is on the way to.
func _is_free(_place: Vector2i) -> bool:
	return false


## True while the work that they are on the way to is still there.
func _is_there(_place: Vector2i) -> bool:
	return _is_free(_place)


func _claim(_place: Vector2i) -> void:
	pass


func _release(_place: Vector2i) -> void:
	pass


## Where on the cell the work is.
func _spot_of(cell: Vector2i) -> Vector2:
	return _middle_of(cell)


## Called when the work on this cell is done.
func _finish(_place: Vector2i) -> void:
	pass


## True when nothing moves any more on the cell that they have worked on.
func _is_settled(_place: Vector2i) -> bool:
	return true


## Puts the load into the water. Returns false while there is no room for it.
func _give() -> bool:
	return _items.drop(_home + _water_side, _gives)


func _pick_up() -> void:
	if _is_settled(_target):
		_begin(Task.CARRY)
		_look_for_home()


func _go(seconds: float) -> void:
	if not _is_there(_target):
		_has_target = false
		_look_for_work()
	elif _way.is_empty() and _target - _cell in WaterMap.SIDES:
		_step_up(seconds)
	elif not _walk(seconds) and _way.is_empty():
		_look_for_work()


## The last bit, until the work is right in front of them.
func _step_up(seconds: float) -> void:
	heading = _target - _cell
	var stand: Vector2 = _spot_of(_target) - Vector2(heading)
	place = place.move_toward(stand, _settings.cells_per_second * seconds)
	if place == stand:
		_begin(Task.WORK)


func _go_home(seconds: float, then: Task) -> void:
	if _walk(seconds) and _cell == _home:
		heading = _water_side
		_begin(then)
	elif _way.is_empty():
		_look_for_home()


## Goes home when there is no work, and waits there for some.
func _look_for_work() -> void:
	if _patience > 0.0:
		return
	leave()
	_has_target = false
	_way = _land.way_to_nearest(_cell, _is_beside_work, _home, _settings.reach)
	if _way.is_empty():
		if _cell != _home:
			_begin(Task.RETURN)
			_look_for_home()
		_patience = RETRY_SECONDS
		return
	for side: Vector2i in WaterMap.SIDES:
		if _is_free(_way[-1] + side):
			_target = _way[-1] + side
	_claim(_target)
	_has_target = true
	_begin(Task.GO)


func _look_for_home() -> void:
	if _patience > 0.0:
		return
	_way = _land.way_to_nearest(
		_cell, func(cell: Vector2i) -> bool: return cell == _home, _home, _settings.reach
	)
	if _way.is_empty():
		_patience = RETRY_SECONDS


## Returns true at the end of the way. Stops before a cell that has been closed in the meantime.
func _walk(seconds: float) -> bool:
	var left: float = _settings.cells_per_second * seconds
	while not _way.is_empty():
		var next: Vector2i = _way[0]
		if next != _cell and place == _middle_of(_cell) and not _land.can_walk(next):
			_way.clear()
			return false
		if next != _cell:
			heading = next - _cell
		var before: Vector2 = place
		place = place.move_toward(_middle_of(next), left)
		left -= before.distance_to(place)
		if place != _middle_of(next):
			return false
		_cell = next
		_way.pop_front()
		if _way.is_empty():
			return true
	return false


func _begin(next: Task) -> void:
	task = next
	task_seconds = 0.0
	_has_let_go = false
	_patience = 0.0


func _duration() -> float:
	match task:
		Task.WORK:
			return _settings.work_seconds
		Task.THROW:
			return _settings.throw_seconds
		_:
			return _settings.rest_seconds


func _is_beside_work(cell: Vector2i) -> bool:
	return WaterMap.SIDES.any(func(side: Vector2i) -> bool: return _is_free(cell + side))


static func _middle_of(cell: Vector2i) -> Vector2:
	return Vector2(cell) + Vector2(0.5, 0.5)
