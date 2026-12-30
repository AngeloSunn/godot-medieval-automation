class_name WaterLayer
extends TileMapLayer
## Shows rivers and channels. How high the water stands in its bed tells how much there is.
## The surface slopes from cell to cell, see water_layer.gdshader. The sheet comes from
## tools/blender/build_river_tiles.py: ten columns from high to dry, four rows per shape.

## How far the water has sunk in its bed. Each step is a column of the sheet, and nearly a pixel.
const STEPS: Dictionary[WaterSettings.Level, int] = {
	WaterSettings.Level.HIGH: 0,
	WaterSettings.Level.MIDDLE: 3,
	WaterSettings.Level.LOW: 6,
	WaterSettings.Level.DRY: 9,
}
const PIXELS_PER_STEP: float = 0.83
## The shader gets the steps in tenths.
const TENTHS: int = 10
const VIEWS: int = 4
## The open sides of each shape in the sheet, as quarter turns.
const SHAPES: Array[Array] = [[], [0], [0, 2], [0, 2], [0, 1], [0, 1, 2], [0, 1, 2, 3]]
## The side that a quarter turn points to in the first view. Each further view turns it back by one.
const TURNS: Array[Vector2i] = [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]
const RIVER_ROW: int = 28

var _rows_of: Dictionary[int, Array] = {}


func _init() -> void:
	for shape: int in SHAPES.size():
		for view: int in VIEWS:
			var sides: Array[Vector2i] = []
			for turn: int in SHAPES[shape]:
				sides.append(TURNS[posmod(turn - view, VIEWS)])
			var key: int = _key(sides)
			if not _rows_of.has(key):
				_rows_of[key] = []
			_rows_of[key].append(shape * VIEWS + view)


## How far the water has sunk at the border of a cell: half way between both sides.
static func step_at_border(water: WaterMap, cell: Vector2i, side: Vector2i) -> float:
	var here: int = STEPS[water.level(cell)]
	if not water.has_bed(cell + side):
		return here
	return (here + STEPS[water.level(cell + side)]) / 2.0


## How many pixels the surface lies below the ground on the way through a cell, see FlowPath.
static func depth_on_way(
	water: WaterMap, cell: Vector2i, from: Vector2i, to: Vector2i, way: float
) -> float:
	var step: float = STEPS[water.level(cell)]
	if way < 0.5:
		step = lerpf(step_at_border(water, cell, from), step, way * 2.0)
	else:
		step = lerpf(step, step_at_border(water, cell, to), way * 2.0 - 1.0)
	return 1.0 + step * PIXELS_PER_STEP


func show_water(water: WaterMap) -> void:
	clear()
	for cell: Vector2i in water.beds():
		set_cell(cell, 0, tile_for(water, cell))
	_show_slopes(water)


func tile_for(water: WaterMap, cell: Vector2i) -> Vector2i:
	var sides: Array[Vector2i] = []
	for side: Vector2i in WaterMap.SIDES:
		if water.has_bed(cell + side):
			sides.append(side)
	# why: some shapes have several pictures, and the same place must always show the same one
	var rows: Array = _rows_of[_key(sides)]
	var row: int = rows[posmod(cell.x * 7 + cell.y * 3, rows.size())]
	return Vector2i(STEPS[water.level(cell)], row if water.is_carved(cell) else row + RIVER_ROW)


func _show_slopes(water: WaterMap) -> void:
	var area: Rect2i = get_used_rect()
	if not area.has_area():
		return
	var borders: Image = Image.create_empty(area.size.x, area.size.y, false, Image.FORMAT_RGBA8)
	for cell: Vector2i in water.beds():
		var steps: Array[int] = []
		for side: Vector2i in WaterMap.SIDES:
			steps.append(roundi(step_at_border(water, cell, side) * TENTHS))
		var colour: Color = Color8(steps[0], steps[1], steps[2], steps[3])
		borders.set_pixelv(cell - area.position, colour)
	var shader: ShaderMaterial = material
	shader.set_shader_parameter(&"borders", ImageTexture.create_from_image(borders))
	shader.set_shader_parameter(&"first_cell", Vector2(area.position))


func _key(sides: Array[Vector2i]) -> int:
	var key: int = 0
	for side: Vector2i in sides:
		key |= 1 << WaterMap.SIDES.find(side)
	return key
