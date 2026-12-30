class_name MillHandView
extends PersonView
## Someone who hooks items out of the water for a machine, and throws in what it has made.

## Movements that go on for the whole task: the first column of each, and its length.
const LOOPS: Dictionary[MillHand.Task, Vector2i] = {
	MillHand.Task.CARRY_IN: Vector2i(0, 12),
	MillHand.Task.CARRY_OUT: Vector2i(12, 12),
}
## Movements that are done once in each task.
const MOVEMENTS: Dictionary[MillHand.Task, Vector2i] = {
	MillHand.Task.HOOK: Vector2i(24, 12),
	MillHand.Task.LOAD: Vector2i(36, 6),
	MillHand.Task.TAKE: Vector2i(42, 6),
	MillHand.Task.THROW: Vector2i(48, 6),
}
## With the hook in the hands at the bank, and with empty hands at the machine.
const WAIT: int = 54
const WATCH: int = 55


func _column_for(person: Person) -> int:
	var hand: MillHand = person as MillHand
	if LOOPS.has(hand.task):
		return _loop(LOOPS[hand.task], hand)
	if MOVEMENTS.has(hand.task):
		return _once(MOVEMENTS[hand.task], hand.progress())
	return WATCH if hand.task == MillHand.Task.WATCH else WAIT
