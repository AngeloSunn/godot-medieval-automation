class_name Hud
extends CanvasLayer
## The goods that there are, and the buildings that the planks pay for.

signal building_chosen(kind: Building.Kind)

@onready var _frame: Control = %Frame
@onready var _planks: Label = %Planks
@onready var _flour: Label = %Flour
@onready var _buttons: Array[Node] = %Buttons.get_children()


func _ready() -> void:
	for button: BuildButton in _buttons:
		button.pressed.connect(_choose.bind(button))
	get_viewport().size_changed.connect(_fill_window)
	_fill_window()


## The kind in the hand is -1 when there is none.
func show_settlement(settlement: Settlement, kind_in_hand: int) -> void:
	_planks.text = str(settlement.stock(FloatingItems.Kind.PLANK))
	_flour.text = str(settlement.stock(FloatingItems.Kind.FLOUR))
	for button: BuildButton in _buttons:
		button.show_offer(settlement, button.kind == kind_in_hand)


func _choose(button: BuildButton) -> void:
	building_chosen.emit(button.kind)


# why: the layer is enlarged, so the whole window is smaller in its own pixels
func _fill_window() -> void:
	_frame.size = get_viewport().get_visible_rect().size / scale
