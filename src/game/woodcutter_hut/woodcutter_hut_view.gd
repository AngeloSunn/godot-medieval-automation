class_name WoodcutterHutView
extends BuildingView
## A woodcutter's hut on the map. Its slide stands apart, because the woodcutter works behind it.

## The sheet has the empty slide first, and then a log on its way down.
const SLIDE_FRAMES: int = 10

@onready var _slide: Sprite2D = $Slide
@onready var _slide_shadow: Sprite2D = $SlideShadow


func show_building(building: Building, _beat: int) -> void:
	_show_picture(building, 0)
	var hut: WoodcutterHut = building as WoodcutterHut
	var picture: int = 0
	if not hut.chute.is_free():
		picture = 1 + Beat.picture(hut.chute.progress(), SLIDE_FRAMES)
	# why: the picture has its origin in the middle of the hut, but the slide stands further in front
	var foot: Vector2 = Ground.to_pixels(Vector2(hut.front) + Vector2(0.5, 0.5)) - position
	_slide.position = foot
	_slide.offset = _body.offset - foot
	_slide.frame = ROWS[building.side] * _slide.hframes + picture
	_slide_shadow.frame = _slide.frame
