extends TestCase

const HUD: PackedScene = preload("res://src/ui/hud/hud.tscn")

const PLANK: FloatingItems.Kind = FloatingItems.Kind.PLANK
const FLOUR: FloatingItems.Kind = FloatingItems.Kind.FLOUR


func test_it_shows_the_goods_and_what_they_pay_for() -> void:
	var lands: Lands = Lands.with_river()
	lands.settlement.supplies[PLANK] = 5
	lands.settlement.supplies[FLOUR] = 7
	var hud: Hud = add_scene(HUD) as Hud
	hud.show_settlement(lands.settlement, Building.Kind.SAWMILL)
	assert_eq((hud.get_node("%Planks") as Label).text, "5")
	assert_eq((hud.get_node("%Flour") as Label).text, "7")
	var mill: BuildButton = hud.get_node("%Sawmill") as BuildButton
	var hut: BuildButton = hud.get_node("%WoodcutterHut") as BuildButton
	assert_true(mill.button_pressed and not hut.button_pressed, "the sawmill is in the hand")
	assert_eq((mill.get_node("%Cost") as Label).text, "8")
	assert_eq((mill.get_node("%Cost") as Label).self_modulate, mill.short_colour)
	assert_eq((hut.get_node("%Cost") as Label).self_modulate, Color.WHITE)


func test_it_fills_the_window_at_its_own_scale() -> void:
	var hud: Hud = add_scene(HUD) as Hud
	var frame: Control = hud.get_node("%Frame") as Control
	assert_eq(frame.size * hud.scale, get_viewport().get_visible_rect().size)
