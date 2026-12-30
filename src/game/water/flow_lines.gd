class_name FlowLines
extends Node2D
## Short strokes that drift with the water, pixel by pixel. More and faster ones mean more water.

@export var stroke_colour: Color = Color8(92, 142, 156)
@export var shallow_stroke_colour: Color = Color8(150, 178, 190)
## The part of a cell that a stroke covers.
@export var stroke_length: float = 0.24

## The strokes beside each other, in parts of a cell from the middle.
var _lanes: Dictionary[WaterSettings.Level, Array] = {
	WaterSettings.Level.HIGH: [-0.13, 0.02, 0.15],
	WaterSettings.Level.MIDDLE: [-0.08, 0.1],
	WaterSettings.Level.LOW: [0.0],
}
var _streams: Array[Stream] = []
var _beat: int = 0


## Lets the strokes drift on.
func show_beat(beat: int) -> void:
	_beat = beat
	queue_redraw()


func show_water(water: WaterMap) -> void:
	_streams.clear()
	var sources: Dictionary[Vector2i, Vector2i] = {}
	for cell: Vector2i in water.beds():
		for next: Vector2i in water.outflows(cell):
			if not sources.has(next):
				sources[next] = cell
	for cell: Vector2i in water.beds():
		for next: Vector2i in water.outflows(cell):
			var stream: Stream = Stream.new()
			stream.cell = cell
			stream.to = next - cell
			stream.from = sources[cell] - cell if sources.has(cell) else cell - next
			stream.level = water.level(cell)
			for part: int in Stream.PARTS + 1:
				var way: float = float(part) / Stream.PARTS
				var depth: float = WaterLayer.depth_on_way(water, cell, stream.from, stream.to, way)
				stream.depths.append(depth)
			stream.speed = water.speed(cell)
			_streams.append(stream)
	queue_redraw()


func _draw() -> void:
	var now: float = float(_beat) / Beat.PER_SECOND
	for stream: Stream in _streams:
		var is_shallow: bool = stream.level == WaterSettings.Level.LOW
		var colour: Color = shallow_stroke_colour if is_shallow else stroke_colour
		var lanes: Array = _lanes[stream.level]
		for index: int in lanes.size():
			var lane: float = lanes[index]
			var start: float = posmod(hash(stream.cell) + index * 37, 100) / 100.0
			var head: float = fposmod(start + now * stream.speed, 1.0 + stroke_length)
			_draw_stroke(stream, lane, head, colour)


func _draw_stroke(stream: Stream, lane: float, head: float, colour: Color) -> void:
	var last: Vector2 = Vector2.INF
	for part: int in 16:
		var way: float = head - stroke_length * part / 16.0
		if way < 0.0 or way > 1.0:
			continue
		var ahead: Vector2 = FlowPath.heading(stream.from, stream.to, way)
		var place: Vector2 = FlowPath.point(stream.from, stream.to, way) + ahead.orthogonal() * lane
		place += Vector2(stream.cell) + Vector2(0.5, 0.5)
		var pixel: Vector2 = (
			Ground.to_pixels(place) + Vector2(0, stream.depths[roundi(way * Stream.PARTS)])
		)
		pixel = pixel.floor()
		if pixel != last:
			draw_rect(Rect2(pixel, Vector2.ONE), colour)
			last = pixel


class Stream:
	extends RefCounted
	const PARTS: int = 8
	var cell: Vector2i
	var from: Vector2i
	var to: Vector2i
	var level: WaterSettings.Level
	var speed: float
	## In pixels, from the border where the water comes in to the one where it leaves.
	var depths: Array[float] = []
