class_name BuildTool
extends Node2D
## The building in the player's hand. It turns to the water by itself when there is only one way.

@export var scenes: Dictionary[Building.Kind, PackedScene] = {}
@export var tree_mark: Texture2D
@export var free_colour: Color = Color(1, 1, 1, 0.75)
@export var blocked_colour: Color = Color(1, 0.45, 0.4, 0.55)

var is_active: bool = false

var _kind: Building.Kind
var _front: Vector2i
var _side: Vector2i = Vector2i.DOWN
var _settlement: Settlement
var _preview: BuildingView
## The middles of the trees that a woodcutter would fell from here.
var _marks: Array[Vector2] = []


func _draw() -> void:
	for mark: Vector2 in _marks:
		draw_texture(tree_mark, mark - tree_mark.get_size() / 2.0)


func use_for(settlement: Settlement) -> void:
	_settlement = settlement


## Takes this building in the hand, or puts it away when it is there already.
func toggle(kind: Building.Kind) -> void:
	if is_active and kind == _kind:
		put_away()
		return
	put_away()
	_kind = kind
	is_active = true
	_preview = scenes[kind].instantiate()
	add_child(_preview)
	point_at(_front)


func put_away() -> void:
	if is_active:
		_preview.queue_free()
	is_active = false
	_marks.clear()
	queue_redraw()


func point_at(cell: Vector2i) -> void:
	_front = cell
	if is_active:
		if not _fits(_side):
			_turn_to_a_free_side()
		_update()


## The building in the hand, or -1 when there is none.
func kind_in_hand() -> int:
	return _kind if is_active else -1


## Turns to the next side, or to the next one where it can stand if there is any.
func turn() -> void:
	if is_active:
		_side = _next(_side)
		point_at(_front)


## Builds here and puts the tool away. Keeps it in the hand when this is not possible.
func build() -> void:
	if _settlement.build(_settlement.plan(_kind, _front, _side)):
		put_away()


func _fits(side: Vector2i) -> bool:
	return _settlement.fits(_settlement.plan(_kind, _front, side))


func _turn_to_a_free_side() -> void:
	var side: Vector2i = _side
	for turns: int in 3:
		side = _next(side)
		if _fits(side):
			_side = side
			return


func _next(side: Vector2i) -> Vector2i:
	return Vector2i(-side.y, side.x)


func _update() -> void:
	var building: Building = _settlement.plan(_kind, _front, _side)
	_preview.show_building(building, 0)
	_preview.modulate = free_colour if _settlement.can_build(building) else blocked_colour
	_marks.clear()
	var hut: WoodcutterHut = building as WoodcutterHut
	if hut != null:
		for tree: Vector2i in hut.trees_in_reach():
			_marks.append(Ground.to_pixels(Vector2(tree) + Vector2(0.5, 0.5)))
	queue_redraw()
