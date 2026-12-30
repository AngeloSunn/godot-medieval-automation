class_name SplashLayer
extends Node2D
## Water that sprays up where something falls in, and a little where something is pulled out.

## The sheet has the great splash first, and then the small one.
const FRAMES: int = 6

@export var sheet: Texture2D
## From the middle of the picture to the surface. tools/render_sprite.py prints this.
@export var picture_offset: Vector2 = Vector2(0, -12)

var _beat: int = 0
## Each with the beat it began on.
var _splashes: Dictionary[Sprite2D, int] = {}


func splash(water: WaterMap, cell: Vector2i, is_great: bool) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = sheet
	sprite.offset = picture_offset
	sprite.hframes = FRAMES * 2
	sprite.frame = 0 if is_great else FRAMES
	var depth: float = 1.0 + WaterLayer.STEPS[water.level(cell)] * WaterLayer.PIXELS_PER_STEP
	sprite.position = (
		(Ground.to_pixels(Vector2(cell) + Vector2(0.5, 0.5)) + Vector2(0, depth)).floor()
	)
	add_child(sprite)
	_splashes[sprite] = _beat


func clear() -> void:
	for sprite: Sprite2D in _splashes:
		sprite.queue_free()
	_splashes.clear()


func show_beat(beat: int) -> void:
	for sprite: Sprite2D in _splashes.keys():
		var age: int = beat - _splashes[sprite]
		if age >= FRAMES:
			_splashes.erase(sprite)
			sprite.queue_free()
		else:
			sprite.frame = sprite.frame - sprite.frame % FRAMES + age
	_beat = beat
