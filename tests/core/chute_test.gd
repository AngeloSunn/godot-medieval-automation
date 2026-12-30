extends TestCase

const LOG: FloatingItems.Kind = FloatingItems.Kind.LOG
const CELL: Vector2i = Vector2i(5, 0)

var _items: FloatingItems
var _chute: Chute


func _start() -> void:
	_items = Lands.with_river().items
	_chute = Chute.new(_items, CELL, 1.0)


func test_a_log_slides_down_and_then_falls_into_the_water() -> void:
	_start()
	var splashes: Array[Vector2i] = []
	_items.splashed.connect(
		func(cell: Vector2i, has_fallen: bool) -> void:
			assert_true(has_fallen, "it falls in")
			splashes.append(cell)
	)
	assert_true(_chute.put(LOG), "the slide is free")
	assert_true(not _chute.put(LOG), "one at a time")
	_chute.advance(0.5)
	assert_eq(_chute.progress(), 0.5)
	assert_eq(_items.all().size(), 0)
	_chute.advance(0.5)
	assert_eq(_items.count_in(CELL), 1)
	assert_eq(splashes, [CELL] as Array[Vector2i])
	assert_true(_chute.is_free(), "ready for the next one")


func test_a_log_waits_on_the_slide_while_the_water_is_full() -> void:
	_start()
	_items.drop(CELL, LOG)
	_chute.put(LOG)
	_chute.advance(3.0)
	assert_true(not _chute.is_free(), "no room")
	_items.take(CELL, LOG)
	_chute.advance(0.1)
	assert_true(_chute.is_free(), "now it is in")
