class_name MeadowDetails
extends Node2D
## Grass, flowers and stones on the meadow. They stand in loose groups, and make way for water,
## buildings and trails.

const GRASS: Array[int] = [0, 1, 2, 3, 4, 5]
const FLOWERS: Array[int] = [6, 7, 8, 9]
const STONES: Array[int] = [10, 11, 12, 13]
const WOOD: Array[int] = [14, 15, 15, 2, 4, 12]
const COLUMNS: int = 16

@export var sheet: Texture2D
@export var shadow_sheet: Texture2D
## The origin of a detail in its picture. tools/render_sprite.py takes this as the pivot.
@export var pivot: Vector2 = Vector2(24, 28)
## The part of the cells with something on it, where the most and where the least grows.
@export var most: float = 0.75
@export var least: float = 0.06
## Nothing grows on ground that is worn more than this.
@export var worn_from: float = 0.3

var _groups: FastNoiseLite = FastNoiseLite.new()
## What could grow, and what of it does.
var _all: Array[Detail] = []
var _shown: Array[Detail] = []


func _init() -> void:
	_groups.seed = 7
	_groups.frequency = 0.16


## Decides what grows on each cell. Later only some of it has to make way.
func grow(area: Rect2i, forest: Forest) -> void:
	for x: int in range(area.position.x, area.end.x):
		for y: int in range(area.position.y, area.end.y):
			_grow(Vector2i(x, y), _is_in_wood(Vector2i(x, y), forest))
	_all.sort_custom(func(a: Detail, b: Detail) -> bool: return a.pixels.y < b.pixels.y)


func show_land(land: Land, trails: Trails) -> void:
	var before: int = _shown.size()
	_shown = _all.filter(
		func(detail: Detail) -> bool:
			return (
				land.can_build(detail.cell)
				and land.forest.tree_at(detail.cell) == null
				and trails.wear_at(detail.point) <= worn_from
			)
	)
	if _shown.size() != before:
		queue_redraw()


func _draw() -> void:
	var size: Vector2 = Vector2(sheet.get_width() / float(COLUMNS), sheet.get_height())
	for picture: Texture2D in [shadow_sheet, sheet]:
		for detail: Detail in _shown:
			var source: Rect2 = Rect2(Vector2(detail.column * size.x, 0), size)
			draw_texture_rect_region(picture, Rect2(detail.pixels - pivot, size), source)


func _grow(cell: Vector2i, is_in_wood: bool) -> void:
	var chance: RandomNumberGenerator = RandomNumberGenerator.new()
	chance.seed = hash(cell)
	var density: float = clampf(_groups.get_noise_2dv(cell) * 1.8 + 0.3, 0.0, 1.0)
	if chance.randf() > lerpf(least, most, density):
		return
	var place: Vector2 = Vector2(cell) + Vector2(chance.randf(), chance.randf())
	var kinds: Array[int] = GRASS
	var what: float = chance.randf()
	if is_in_wood:
		kinds = WOOD if what < 0.5 else GRASS
	elif what < 0.16:
		kinds = FLOWERS
	elif what < 0.25:
		kinds = STONES
	var detail: Detail = Detail.new()
	detail.cell = cell
	detail.point = Vector2i((place * Trails.POINTS_PER_CELL).floor())
	detail.pixels = Ground.to_pixels(place).round()
	detail.column = kinds[chance.randi() % kinds.size()]
	_all.append(detail)


func _is_in_wood(cell: Vector2i, forest: Forest) -> bool:
	return WaterMap.SIDES.any(
		func(side: Vector2i) -> bool: return forest.tree_at(cell + side) != null
	)


class Detail:
	extends RefCounted
	var cell: Vector2i
	## The point of the trails that it stands on.
	var point: Vector2i
	var pixels: Vector2
	var column: int
