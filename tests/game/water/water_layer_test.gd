extends TestCase

const TILES: TileSet = preload("res://src/game/water/river_tiles.tres")
## The column with the highest water.
const FULL: int = 0
const MIDDLE: Vector2i = Vector2i(24, 16)
## From the middle of a tile to its border, for each side of the grid.
const BORDERS: Dictionary[Vector2i, Vector2i] = {
	Vector2i.RIGHT: Vector2i(10, 7),
	Vector2i.DOWN: Vector2i(-11, 7),
	Vector2i.LEFT: Vector2i(-11, -8),
	Vector2i.UP: Vector2i(10, -8),
}


func test_water_reaches_the_border_exactly_where_the_bed_goes_on() -> void:
	var sheet: Image = (TILES.get_source(0) as TileSetAtlasSource).texture.get_image()
	var layer: WaterLayer = WaterLayer.new()
	for sides: int in 16:
		var water: WaterMap = WaterMap.new(WaterSettings.new())
		water.carve(Vector2i.ZERO)
		for index: int in 4:
			if sides & (1 << index):
				water.carve(WaterMap.SIDES[index])
		var channel_row: int = layer.tile_for(water, Vector2i.ZERO).y
		for row: int in [channel_row, channel_row + WaterLayer.RIVER_ROW]:
			for side: Vector2i in WaterMap.SIDES:
				var pixel: Color = sheet.get_pixelv(
					Vector2i(FULL, row) * TILES.tile_size + MIDDLE + BORDERS[side]
				)
				assert_eq(pixel.a > 0.5 and pixel.b > pixel.r, water.has_bed(side))
	layer.free()


func test_the_columns_stay_where_the_shader_looks_for_them() -> void:
	assert_true(not (TILES.get_source(0) as TileSetAtlasSource).use_texture_padding, "no padding")


func test_the_column_shows_the_level() -> void:
	var layer: WaterLayer = WaterLayer.new()
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(5, 0), 100))
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -60))
	assert_eq(layer.tile_for(water, Vector2i(3, 0)).x, 0)
	assert_eq(layer.tile_for(water, Vector2i(3, -60)).x, 9)
	layer.free()


func test_both_sides_of_a_border_agree_on_the_height() -> void:
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(5, 0), 100))
	Waters.carve_line(water, Vector2i(3, -1), Vector2i(3, -60))
	var heights: Dictionary[float, bool] = {}
	for y: int in range(0, -60, -1):
		var cell: Vector2i = Vector2i(3, y)
		var height: float = WaterLayer.step_at_border(water, cell, Vector2i.UP)
		var beyond: Vector2i = cell + Vector2i.UP
		assert_eq(height, WaterLayer.step_at_border(water, beyond, Vector2i.DOWN))
		heights[height] = true
	assert_true(heights.size() > 4, "the water sinks in small steps")
