extends TestCase

const SECONDS: float = 8.0
const FIRST: Vector2i = Vector2i(0, 0)
const LAST: Vector2i = Vector2i(1, 0)


func test_it_ripens_in_stages_and_waits_to_be_reaped() -> void:
	var crops: Crops = Crops.new([FIRST, LAST], SECONDS)
	var seen: Array[Crops.Stage] = []
	for step: int in 10:
		if crops.stage(FIRST) not in seen:
			seen.append(crops.stage(FIRST))
		assert_eq(crops.is_ripe(FIRST), step >= 8)
		crops.grow(1.0)
	assert_eq(seen.size(), Crops.Stage.size())
	crops.reap(FIRST)
	assert_eq(crops.stage(FIRST), Crops.Stage.STUBBLE)
	assert_true(crops.is_ripe(LAST), "the others stay")


func test_the_cells_do_not_ripen_at_once() -> void:
	var crops: Crops = Crops.new([FIRST, LAST], SECONDS)
	crops.grow(6.0)
	assert_true(crops.is_ripe(LAST) and not crops.is_ripe(FIRST), "one after the other")
	assert_true(not crops.is_ripe(Vector2i(5, 5)), "nothing grows elsewhere")
