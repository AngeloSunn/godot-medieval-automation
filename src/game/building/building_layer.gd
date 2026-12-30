class_name BuildingLayer
extends Node2D
## Shows everything that is built.

@export var scenes: Dictionary[Building.Kind, PackedScene] = {}

var _views: Dictionary[Building, BuildingView] = {}


func show_settlement(settlement: Settlement, beat: int) -> void:
	for building: Building in _views.keys():
		if building not in settlement.buildings:
			_views[building].queue_free()
			_views.erase(building)
	for building: Building in settlement.buildings:
		if not _views.has(building):
			_views[building] = scenes[building.kind()].instantiate()
			add_child(_views[building])
		_views[building].show_building(building, beat)
