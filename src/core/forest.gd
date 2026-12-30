class_name Forest
extends RefCounted
## The trees on the map. A felled one leaves a stump, and a new tree grows from it.

enum Stage { GROWN, FALLING, STUMP, YOUNG }

## How far a tree may stand from the middle of its cell, in cells. It still belongs to that cell.
const STRAY: float = 0.26

var _settings: ForestSettings
var _trees: Dictionary[Vector2i, Plant] = {}


func _init(settings: ForestSettings) -> void:
	_settings = settings


## Where the tree of a cell stands. Always the same, so that a new tree grows from its stump.
static func place_of(cell: Vector2i) -> Vector2:
	var chance: int = absi(hash(cell))
	var angle: float = (chance % 360) / 360.0 * TAU
	# why: the root spreads the trees evenly, or most of them would stand close to the middle
	var distance: float = sqrt((floori(chance / 360.0) % 100) / 100.0) * STRAY
	return Vector2(cell) + Vector2(0.5, 0.5) + Vector2.from_angle(angle) * distance


func plant(cell: Vector2i) -> void:
	_trees[cell] = Plant.new()


## Takes a tree out with its roots, so that nothing grows back.
func uproot(cell: Vector2i) -> void:
	_trees.erase(cell)


func cells() -> Array[Vector2i]:
	return _trees.keys()


## The tree on this cell, or null.
func tree_at(cell: Vector2i) -> Plant:
	return _trees.get(cell)


func is_grown(cell: Vector2i) -> bool:
	return _trees.has(cell) and _trees[cell].stage == Stage.GROWN


## A grown tree that no woodcutter is on the way to.
func is_free(cell: Vector2i) -> bool:
	return is_grown(cell) and not _trees[cell].is_claimed


func claim(cell: Vector2i) -> void:
	_trees[cell].is_claimed = true


func release(cell: Vector2i) -> void:
	if _trees.has(cell):
		_trees[cell].is_claimed = false


## Lets a grown tree fall, away from the side that it was cut from.
func fell(cell: Vector2i, cut_from: Vector2i) -> void:
	var tree: Plant = _trees[cell]
	tree.cut_from = cut_from
	tree.enter(Stage.FALLING)


func advance(seconds: float) -> void:
	for tree: Plant in _trees.values():
		tree.seconds += seconds
		match tree.stage:
			Stage.FALLING when tree.seconds >= _settings.fall_seconds:
				tree.enter(Stage.STUMP)
			Stage.STUMP when tree.seconds >= _settings.stump_seconds:
				tree.enter(Stage.YOUNG)
			Stage.YOUNG when tree.seconds >= _settings.young_seconds:
				tree.enter(Stage.GROWN)


class Plant:
	extends RefCounted
	var stage: Stage = Stage.GROWN
	## Since this stage began.
	var seconds: float = 0.0
	var cut_from: Vector2i
	var is_claimed: bool = false

	func enter(next: Stage) -> void:
		stage = next
		seconds = 0.0
		is_claimed = false
