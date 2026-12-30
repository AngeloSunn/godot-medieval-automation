class_name Ground
extends TileMapLayer
## The meadow. Light and dark diamonds show the grid.

## Half a tile: 1 m x 1 m is 48 x 32 px.
const HALF_TILE: Vector2 = Vector2(24, 16)
const TILES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0)]


## Turns a place in cells into pixels. The cell (0, 0) has its middle at (0.5, 0.5).
static func to_pixels(place: Vector2) -> Vector2:
	return Vector2(place.x - place.y + 1.0, place.x + place.y) * HALF_TILE


## Turns pixels into a place in cells.
static func to_place(pixels: Vector2) -> Vector2:
	var across: float = pixels.x / HALF_TILE.x - 1.0
	var down: float = pixels.y / HALF_TILE.y
	return Vector2(down + across, down - across) / 2.0


func cover(area: Rect2i) -> void:
	clear()
	for x: int in range(area.position.x, area.end.x):
		for y: int in range(area.position.y, area.end.y):
			set_cell(Vector2i(x, y), 0, TILES[posmod(x + y, 2)])
