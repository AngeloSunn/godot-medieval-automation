extends TestCase


func test_every_building_has_a_price() -> void:
	var settings: SettlementSettings = preload("res://src/core/settlement_settings.tres")
	for kind: Building.Kind in Building.Kind.values():
		assert_true(settings.costs.has(kind), "%s has no price" % Building.Kind.find_key(kind))
		assert_true(settings.costs[kind] > 0, "%s is free" % Building.Kind.find_key(kind))
