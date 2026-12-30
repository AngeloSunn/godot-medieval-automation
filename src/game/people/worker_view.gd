class_name WorkerView
extends PersonView
## Someone who walks to their work, brings a load home and puts it into the water.

const WALK: Vector2i = Vector2i(0, 12)
const CARRY: Vector2i = Vector2i(12, 12)
const WORK: Vector2i = Vector2i(24, 12)
const THROW: Vector2i = Vector2i(36, 6)
const STAND: int = 42


func _column_for(person: Person) -> int:
	var worker: Worker = person as Worker
	if worker.task == Worker.Task.WORK:
		return _loop(WORK, worker)
	if worker.task == Worker.Task.THROW:
		return _once(THROW, worker.progress())
	if worker.is_walking():
		return _loop(CARRY if worker.has_load() else WALK, worker)
	return CARRY.x if worker.has_load() else STAND
