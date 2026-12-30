class_name LandMap
extends RefCounted
## A picture of what is near each place on the map, for meadow.gdshader. Red is for water, green for
## woods and blue for worn ground.

const POINTS: int = Trails.POINTS_PER_CELL
## How far water and trees reach, in cells.
const WATER_REACH: float = 1.7
const TREE_REACH: float = 2.6
## How much each tree adds. A single one makes no wood yet.
const TREE_SHARE: float = 0.3

var texture: ImageTexture

var _area: Rect2i
var _image: Image
var _worn: Array[Vector2i] = []
## What the picture shows already.
var _wet_cells: Dictionary[Vector2i, bool] = {}
var _trees: int = -1


func _init(area: Rect2i) -> void:
	_area = area
	var size: Vector2i = area.size * POINTS
	_image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
	texture = ImageTexture.create_from_image(_image)


## Digging mostly makes more cells wet. Then only these are added.
func show_water_and_woods(water: WaterMap, forest: Forest) -> void:
	var trees: int = forest.cells().size()
	var wet: Dictionary[Vector2i, bool] = {}
	for cell: Vector2i in water.beds():
		if water.is_wet(cell):
			wet[cell] = true
	if trees != _trees or not wet.has_all(_wet_cells.keys()):
		_wet_cells.clear()
		_image.fill(Color.BLACK)
		for cell: Vector2i in forest.cells():
			_spread(Forest.place_of(cell), TREE_REACH, _shade)
	for cell: Vector2i in wet:
		if not _wet_cells.has(cell):
			_spread(Vector2(cell) + Vector2(0.5, 0.5), WATER_REACH, _wet)
	_wet_cells = wet
	_trees = trees


func show_trails(trails: Trails) -> void:
	for point: Vector2i in _worn:
		_set_wear(point, 0.0)
	_worn = trails.worn_points()
	for point: Vector2i in _worn:
		_set_wear(point, trails.wear_at(point))
	texture.update(_image)


func _spread(middle: Vector2, reach: float, change: Callable) -> void:
	var from: Vector2i = Vector2i(((middle - Vector2(reach, reach)) * POINTS).floor())
	var to: Vector2i = Vector2i(((middle + Vector2(reach, reach)) * POINTS).ceil())
	for x: int in range(from.x, to.x):
		for y: int in range(from.y, to.y):
			var pixel: Vector2i = Vector2i(x, y) - _area.position * POINTS
			if not Rect2i(Vector2i.ZERO, _image.get_size()).has_point(pixel):
				continue
			var distance: float = ((Vector2(x, y) + Vector2(0.5, 0.5)) / POINTS).distance_to(middle)
			if distance < reach:
				var colour: Color = change.call(_image.get_pixelv(pixel), 1.0 - distance / reach)
				_image.set_pixelv(pixel, colour)


func _set_wear(point: Vector2i, wear: float) -> void:
	var pixel: Vector2i = point - _area.position * POINTS
	if Rect2i(Vector2i.ZERO, _image.get_size()).has_point(pixel):
		var colour: Color = _image.get_pixelv(pixel)
		_image.set_pixelv(pixel, Color(colour.r, colour.g, wear))


static func _wet(colour: Color, nearness: float) -> Color:
	return Color(maxf(colour.r, nearness), colour.g, colour.b)


static func _shade(colour: Color, nearness: float) -> Color:
	return Color(colour.r, minf(colour.g + nearness * TREE_SHARE, 1.0), colour.b)
