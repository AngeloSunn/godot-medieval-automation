class_name World
extends Node2D
## The map: the meadow, its rivers, its woods, and everything that the player digs and builds.

enum Drag { NONE, DIG, FILL_IN }

const BUILD_ACTIONS: Dictionary[StringName, Building.Kind] = {
	&"build_woodcutter_hut": Building.Kind.WOODCUTTER_HUT,
	&"build_sawmill": Building.Kind.SAWMILL,
	&"build_storehouse": Building.Kind.STOREHOUSE,
	&"build_grain_field": Building.Kind.GRAIN_FIELD,
	&"build_grain_mill": Building.Kind.GRAIN_MILL,
}

@export var area: Rect2i = Rect2i(-30, -30, 61, 61)
@export var rivers: Array[RiverCourse] = []
@export var settings: WaterSettings
@export var settlement_settings: SettlementSettings
@export var forest_settings: ForestSettings
@export var trail_settings: TrailSettings
@export var trees: Array[Vector2i] = []

var water: WaterMap
var items: FloatingItems
var forest: Forest
var settlement: Settlement
var trails: Trails

var _last_cell: Vector2i
var _drag: Drag = Drag.NONE
## Where the mouse is on the screen. Only known after it has moved.
var _pointer: Vector2
var _has_pointer: bool = false
var _ticks: int = 0
var _beat: int = 0

@onready var _ground: Ground = $Ground
@onready var _grid: BuildGrid = $Grid
@onready var _water_layer: WaterLayer = $Water
@onready var _flow_lines: FlowLines = $FlowLines
@onready var _item_layer: ItemLayer = $Items
@onready var _splash_layer: SplashLayer = $Splashes
@onready var _building_layer: BuildingLayer = $Standing/Buildings
@onready var _tree_layer: TreeLayer = $Standing/Trees
@onready var _people_layer: PeopleLayer = $Standing/People
@onready var _build_tool: BuildTool = $BuildTool
@onready var _cursor: Sprite2D = $Cursor


func _ready() -> void:
	water = WaterMap.new(settings)
	for river: RiverCourse in rivers:
		water.add_river(river)
	items = FloatingItems.new(water)
	items.splashed.connect(_splash)
	forest = Forest.new(forest_settings)
	trees.map(forest.plant)
	var land: Land = Land.new(area, water, forest)
	settlement = Settlement.new(land, water, items, settlement_settings)
	_build_tool.use_for(settlement)
	trails = Trails.new(trail_settings)
	_ground.cover(area, forest)
	_show_water()


func _physics_process(delta: float) -> void:
	_advance(delta)
	_ticks += 1
	if _ticks * Beat.PER_SECOND >= Engine.physics_ticks_per_second:
		_ticks = 0
		_beat += 1
		_show_beat()


func _process(_delta: float) -> void:
	if _has_pointer:
		_point_at(_cell_under_pointer())


func _unhandled_input(event: InputEvent) -> void:
	for action: StringName in BUILD_ACTIONS:
		if event.is_action_pressed(action):
			take_in_hand(BUILD_ACTIONS[action])
	if event.is_action_pressed(&"turn_building"):
		_build_tool.turn()
	var mouse: InputEventMouse = event as InputEventMouse
	if mouse == null:
		return
	_pointer = mouse.position
	_has_pointer = true
	var cell: Vector2i = _cell_under_pointer()
	if event.is_action_pressed(&"dig"):
		_press(Drag.DIG, cell)
	elif event.is_action_pressed(&"fill_in"):
		_press(Drag.FILL_IN, cell)
	_point_at(cell)
	if event.is_action_released(&"dig") or event.is_action_released(&"fill_in"):
		_drag = Drag.NONE


## Takes this building in the hand, or puts it away when it is there already.
func take_in_hand(kind: Building.Kind) -> void:
	_drag = Drag.NONE
	_build_tool.toggle(kind)


## The building in the hand, or -1 when there is none.
func kind_in_hand() -> int:
	return _build_tool.kind_in_hand()


func dig(cells: Array[Vector2i]) -> void:
	var has_changed: bool = false
	for cell: Vector2i in cells:
		if settlement.land.can_dig(cell) and settlement.land.dig(cell):
			has_changed = true
	if has_changed:
		_change_water()


## Closes channels, and tears down buildings.
func fill_in(cells: Array[Vector2i]) -> void:
	var has_changed: bool = false
	for cell: Vector2i in cells:
		settlement.remove_at(cell)
		if water.fill_in(cell):
			has_changed = true
	if has_changed:
		_change_water()


## Lets this much time pass at once, before anything is shown.
func let_pass(seconds: float) -> void:
	for tick: int in roundi(seconds * Engine.physics_ticks_per_second):
		_advance(1.0 / Engine.physics_ticks_per_second)
	_splash_layer.clear()


## The place of a cell's middle on the map, in pixels.
func place_of(cell: Vector2i) -> Vector2:
	return Ground.middle_of(cell)


func _advance(seconds: float) -> void:
	items.advance(seconds)
	settlement.advance(seconds)
	trails.advance(settlement, seconds)


func _press(drag: Drag, cell: Vector2i) -> void:
	_last_cell = cell
	if not _build_tool.is_active:
		_drag = drag
	elif drag == Drag.DIG:
		_build_tool.point_at(cell)
		_build_tool.build()
	else:
		_build_tool.put_away()


## Also called when the map moves below a mouse that stands still.
func _point_at(cell: Vector2i) -> void:
	_cursor.show()
	_cursor.position = Ground.middle_of(cell)
	_build_tool.point_at(cell)
	if _drag == Drag.DIG:
		dig(GridLine.between(_last_cell, cell))
	elif _drag == Drag.FILL_IN:
		fill_in(GridLine.between(_last_cell, cell))
	_last_cell = cell
	if _drag != Drag.NONE or _build_tool.is_active:
		_grid.show_around(cell)
	else:
		_grid.hide()


func _cell_under_pointer() -> Vector2i:
	return Ground.cell_at(get_global_transform_with_canvas().affine_inverse() * _pointer)


## The only place where things on the map move, so that they all do it at once.
func _show_beat() -> void:
	_flow_lines.show_beat(_beat)
	_item_layer.show_items(items, water)
	_splash_layer.show_beat(_beat)
	_building_layer.show_settlement(settlement, _beat)
	_people_layer.show_settlement(settlement)
	_tree_layer.show_forest(forest)
	if _beat % Beat.PER_SECOND == 1:
		_ground.show_trails(settlement.land, trails)


func _splash(cell: Vector2i, has_fallen: bool) -> void:
	_splash_layer.splash(water, cell, has_fallen)


func _change_water() -> void:
	items.follow_water()
	_show_water()


func _show_water() -> void:
	_water_layer.show_water(water)
	_flow_lines.show_water(water)
	_ground.show_water_and_woods(water, forest)
	_ground.show_trails(settlement.land, trails)
