class_name TreeLayer
extends Node2D
## Shows the trees: grown, falling, as a stump, and young. Each cell has its own kind of tree, in
## no order, so that a wood is mixed.

## The columns of the sheets.
const GROWN: int = 0
const FALLING_RIGHT: int = 1
const FALLING_LEFT: int = 5
const STUMP: int = 9
const YOUNG: int = 10
const COLUMNS: int = 11
## Pictures of the fall to one side.
const FALL_LENGTH: int = 4

@export var sheets: Array[Texture2D] = []
@export var shadow_sheets: Array[Texture2D] = []
## From the middle of the picture to the foot of the tree. tools/render_sprite.py prints this.
@export var picture_offset: Vector2 = Vector2(0, -32)
## How long each picture of the fall is shown. The last one stays.
@export var beats_per_picture: int = 2

var _bodies: Dictionary[Vector2i, Sprite2D] = {}


static func column_for(tree: Forest.Plant, beats_per_step: int) -> int:
	match tree.stage:
		Forest.Stage.FALLING:
			var falls_left: bool = tree.cut_from.x - tree.cut_from.y > 0
			var first: int = FALLING_LEFT if falls_left else FALLING_RIGHT
			return (
				first
				+ mini(floori(float(Beat.count(tree.seconds)) / beats_per_step), FALL_LENGTH - 1)
			)
		Forest.Stage.STUMP:
			return STUMP
		Forest.Stage.YOUNG:
			return YOUNG
		_:
			return GROWN


func show_forest(forest: Forest) -> void:
	for cell: Vector2i in _bodies.keys():
		if forest.tree_at(cell) == null:
			_bodies[cell].queue_free()
			_bodies.erase(cell)
	for cell: Vector2i in forest.cells():
		if not _bodies.has(cell):
			_bodies[cell] = _new_tree(cell)
		var tree: Forest.Plant = forest.tree_at(cell)
		var shadow: Sprite2D = _bodies[cell].get_child(0) as Sprite2D
		for sprite: Sprite2D in [_bodies[cell], shadow]:
			sprite.frame = column_for(tree, beats_per_picture)


func _new_tree(cell: Vector2i) -> Sprite2D:
	var kind: int = posmod(hash(cell * 7 + Vector2i(3, 1)), sheets.size())
	var body: Sprite2D = _new_sprite(sheets[kind])
	body.position = Ground.to_pixels(Forest.place_of(cell)).round()
	var shadow: Sprite2D = _new_sprite(shadow_sheets[kind])
	shadow.z_index = -1
	body.add_child(shadow)
	add_child(body)
	return body


func _new_sprite(sheet: Texture2D) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = sheet
	sprite.offset = picture_offset
	sprite.hframes = COLUMNS
	return sprite
