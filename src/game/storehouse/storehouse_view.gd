class_name StorehouseView
extends BuildingView
## A storehouse on the map. Its planks and barrels grow in number, and the crane
## swings goods ashore.

## The sheet has the movement of the crane once for each height of the stack.
const STACKS: int = 5
const CRANE_FRAMES: int = 6
## The frames of the crane with a load. They follow once more with a barrel instead of a plank.
const LOADED_FRAMES: int = 4
const COLUMNS_PER_STACK: int = CRANE_FRAMES + LOADED_FRAMES

@onready var _barrels: Sprite2D = $Barrels


func show_building(building: Building, _beat: int) -> void:
	var storehouse: Storehouse = building as Storehouse
	# why: the first frame is the crane at rest
	var crane: int = 0
	if storehouse.lift() > 0.0:
		crane = 1 + Beat.picture(storehouse.lift(), CRANE_FRAMES - 1)
	if storehouse.lifted() == FloatingItems.Kind.FLOUR and crane in range(1, LOADED_FRAMES + 1):
		crane += CRANE_FRAMES - 1
	var planks: int = _stack_of(storehouse, FloatingItems.Kind.PLANK)
	_show_picture(building, planks * COLUMNS_PER_STACK + crane)
	var barrels: int = _stack_of(storehouse, FloatingItems.Kind.FLOUR)
	_barrels.visible = barrels > 0
	if barrels > 0:
		_barrels.frame = ROWS[building.side] * _barrels.hframes + barrels - 1


func _stack_of(storehouse: Storehouse, goods: FloatingItems.Kind) -> int:
	# why: rounding up shows the first one at once, and the last step only when it is nearly full
	return ceili(storehouse.fullness(goods) * (STACKS - 1))
