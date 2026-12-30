class_name WoodcutterHut
extends Building
## The home of a woodcutter. The logs slide into the water beside the cabin.

var chute: Chute

var _land: Land
var _settings: WorkerSettings


func _init(
	at: Vector2i,
	water_side: Vector2i,
	land: Land,
	items: FloatingItems,
	settings: WorkerSettings,
	slide_seconds: float
) -> void:
	super(at, water_side)
	_land = land
	_settings = settings
	chute = Chute.new(items, water_cell(), slide_seconds)
	worker = Woodcutter.new(land, items, settings, chute, home(), water_side)


func kind() -> Kind:
	return Kind.WOODCUTTER_HUT


## Where the woodcutter lives, at the upper end of the slide.
func home() -> Vector2i:
	return front - side


func is_walkable(cell: Vector2i) -> bool:
	return cell == home()


## The grown trees that are near enough, whether or not a way leads there.
func trees_in_reach() -> Array[Vector2i]:
	return _land.forest.cells().filter(
		func(cell: Vector2i) -> bool:
			var is_near: bool = Vector2(cell - home()).length() <= _settings.reach
			return is_near and _land.forest.is_grown(cell)
	)


func advance(seconds: float) -> void:
	chute.advance(seconds)
	super(seconds)


## The slide is always at the end that is nearer to the viewer, so the cabin never hides it.
func _first_along() -> int:
	return 1 - LENGTH if near_way() == _along() else 0
