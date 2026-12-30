class_name PeopleLayer
extends Node2D
## Shows everyone who works for the settlement.

## Those who live in each kind of building.
@export var scenes: Dictionary[Building.Kind, PackedScene] = {}

var _views: Dictionary[Building, PersonView] = {}


func show_settlement(settlement: Settlement) -> void:
	for building: Building in _views.keys():
		if building not in settlement.buildings:
			_views[building].queue_free()
			_views.erase(building)
	for building: Building in settlement.buildings:
		if building.worker == null:
			continue
		if not _views.has(building):
			_views[building] = scenes[building.kind()].instantiate()
			add_child(_views[building])
		_views[building].show_person(building.worker)
