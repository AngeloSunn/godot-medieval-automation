class_name BuildButton
extends Button
## Takes one kind of building in the hand. Shows its key, its picture and what it costs.

@export var kind: Building.Kind
@export var picture: Texture2D
@export var key: String
@export var short_colour: Color
@export var dimmed: Color = Color(1, 1, 1, 0.45)

@onready var _picture: TextureRect = %Picture
@onready var _key: Label = %Key
@onready var _cost: Label = %Cost


func _ready() -> void:
	_picture.texture = picture
	_key.text = key


func show_offer(settlement: Settlement, is_in_hand: bool) -> void:
	var can_pay: bool = settlement.can_pay(kind)
	_cost.text = str(settlement.cost(kind))
	_cost.self_modulate = Color.WHITE if can_pay else short_colour
	_picture.self_modulate = Color.WHITE if can_pay else dimmed
	set_pressed_no_signal(is_in_hand)
