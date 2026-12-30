class_name MillView
extends BuildingView
## A mill on the map. Its wheel and everything behind it move while the water drives them.

## The sheet has first the frames without an item in the works, and then the same ones with it.
const FRAMES: int = 6

## The speed of the water, in cells per second, at which the wheel shows a new picture on each beat.
@export var fastest: float = 0.9


func show_building(building: Building, beat: int) -> void:
	var mill: Mill = building as Mill
	var speed: float = mill.wheel_speed()
	var picture: int = 0
	if speed != 0.0:
		# why: in slower water each picture stays for two beats or more, but never for a part of one
		picture = floori(beat / maxf(roundf(fastest / absf(speed)), 1.0))
	# why: the sheet shows the building mirrored for two of the sides, and so its wheel too
	var is_mirrored: bool = mill.side in [Vector2i.RIGHT, Vector2i.UP]
	if (speed < 0.0) != is_mirrored:
		picture = -picture
	_show_picture(mill, posmod(picture, FRAMES) + (FRAMES if mill.works.is_working() else 0))
