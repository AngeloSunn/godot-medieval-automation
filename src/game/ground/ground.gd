class_name Ground
extends Node2D
## The meadow. It is one surface without tiles: meadow.gdshader colours it pixel by pixel.

## Half a cell: 1 m x 1 m is 48 x 32 px.
const HALF_TILE: Vector2 = Vector2(24, 16)

var _area: Rect2i
var _map: LandMap

@onready var _details: MeadowDetails = $Details


## Turns a place in cells into pixels. The cell (0, 0) has its middle at (0.5, 0.5).
static func to_pixels(place: Vector2) -> Vector2:
	return Vector2(place.x - place.y + 1.0, place.x + place.y) * HALF_TILE


## Turns pixels into a place in cells.
static func to_place(pixels: Vector2) -> Vector2:
	var across: float = pixels.x / HALF_TILE.x - 1.0
	var down: float = pixels.y / HALF_TILE.y
	return Vector2(down + across, down - across) / 2.0


## The middle of a cell in pixels.
static func middle_of(cell: Vector2i) -> Vector2:
	return to_pixels(Vector2(cell) + Vector2(0.5, 0.5))


static func cell_at(pixels: Vector2) -> Vector2i:
	return Vector2i(to_place(pixels).floor())


func _draw() -> void:
	var corners: PackedVector2Array = []
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
		corners.append(to_pixels(_area.position + _area.size * corner))
	draw_colored_polygon(corners, Color.WHITE)


func cover(area: Rect2i, forest: Forest) -> void:
	_area = area
	_map = LandMap.new(area)
	_details.grow(area, forest)
	var shader: ShaderMaterial = material
	shader.set_shader_parameter(&"land", _map.texture)
	shader.set_shader_parameter(&"first_cell", Vector2(area.position))
	shader.set_shader_parameter(&"size_in_cells", Vector2(area.size))
	queue_redraw()


func show_water_and_woods(water: WaterMap, forest: Forest) -> void:
	_map.show_water_and_woods(water, forest)


func show_trails(land: Land, trails: Trails) -> void:
	_map.show_trails(trails)
	_details.show_land(land, trails)
