class_name MapCamera
extends Camera2D
## Moves over the map with the keys, with the middle mouse button held, or with two fingers on a
## trackpad. Its middle never leaves the map.

@export var pixels_per_second: float = 420.0
## How far one unit of a two-finger swipe moves the map.
@export var pixels_per_swipe: float = 12.0

## The cells of the map.
var area: Rect2i = Rect2i(-30, -30, 61, 61)

## Without rounding, so that slow movements add up.
var _place: Vector2


func _ready() -> void:
	_place = position


func _process(delta: float) -> void:
	var way: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if way != Vector2.ZERO:
		move_by(way * pixels_per_second * delta)


func _unhandled_input(event: InputEvent) -> void:
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if motion != null and Input.is_action_pressed(&"drag_map"):
		move_by(-motion.relative / zoom)
	var swipe: InputEventPanGesture = event as InputEventPanGesture
	if swipe != null:
		move_by(swipe.delta * pixels_per_swipe)


func move_by(offset_in_pixels: Vector2) -> void:
	var cell: Vector2 = Ground.to_place(_place + offset_in_pixels)
	_place = Ground.to_pixels(cell.clamp(Vector2(area.position), Vector2(area.end)))
	# why: only whole screen pixels, or the sprites would shimmer while the map moves
	position = (_place * zoom).round() / zoom
