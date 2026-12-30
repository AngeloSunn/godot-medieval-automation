class_name Main
extends Node2D
## The whole game. Connects the map with the HUD.

@onready var _world: World = $World
@onready var _camera: MapCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_camera.area = _world.area
	_hud.building_chosen.connect(_world.take_in_hand)


func _process(_delta: float) -> void:
	_hud.show_settlement(_world.settlement, _world.kind_in_hand())
