class_name SettlementSettings
extends Resource
## What a settlement starts with, what its buildings cost, and how they work.

@export var starting_planks: int = 20
## In planks.
@export var costs: Dictionary[Building.Kind, int] = {
	Building.Kind.SAWMILL: 8,
	Building.Kind.WOODCUTTER_HUT: 4,
	Building.Kind.STOREHOUSE: 6,
	Building.Kind.GRAIN_FIELD: 3,
	Building.Kind.GRAIN_MILL: 10,
}
@export var sawmill: MillSettings = MillSettings.new()
@export var woodcutter: WorkerSettings = WorkerSettings.new()
## How long a log takes down the slide of a woodcutter's hut.
@export var slide_seconds: float = 0.8333
@export var storehouse: StorehouseSettings = StorehouseSettings.new()
@export var grain_field: GrainFieldSettings = GrainFieldSettings.new()
@export var grain_mill: MillSettings = preload("res://src/core/grain_mill_settings.tres")
