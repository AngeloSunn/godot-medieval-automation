class_name ItemLayer
extends Node2D
## Shows everything that drifts on the water, on whole pixels.

## The views of the sheets go clockwise and start at the right of the screen.
const VIEWS: int = 8
## The view for something that drifts along the x axis of the grid.
const FIRST_VIEW: int = 1

@export var sheets: Dictionary[FloatingItems.Kind, Texture2D] = {}
## From the middle of the picture to where it floats. tools/render_sprite.py prints this.
@export var picture_offset: Vector2 = Vector2(0, -2)

var _sprites: Array[Sprite2D] = []


static func view_for(heading: Vector2) -> int:
	return posmod(FIRST_VIEW + roundi(heading.angle() / TAU * VIEWS), VIEWS)


func show_items(items: FloatingItems, water: WaterMap) -> void:
	var shown: Array[FloatingItems.Item] = items.all()
	while _sprites.size() < shown.size():
		_sprites.append(_new_sprite())
	for index: int in _sprites.size():
		_sprites[index].visible = index < shown.size()
		if index < shown.size():
			_place(_sprites[index], shown[index], water)


func _place(sprite: Sprite2D, item: FloatingItems.Item, water: WaterMap) -> void:
	var place: Vector2 = Vector2(item.cell) + Vector2(0.5, 0.5)
	place += FlowPath.point(item.from, item.to, item.way)
	var depth: float = WaterLayer.depth_on_way(water, item.cell, item.from, item.to, item.way)
	sprite.position = (Ground.to_pixels(place) + Vector2(0, depth)).floor()
	sprite.texture = sheets.get(item.kind)
	sprite.frame = view_for(FlowPath.heading(item.from, item.to, item.way))


func _new_sprite() -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.vframes = VIEWS
	sprite.offset = picture_offset
	add_child(sprite)
	return sprite
