extends TestCase


func test_it_works_on_one_item_while_the_wheel_turns() -> void:
	var works: Works = Works.new(2.0, 3)
	assert_true(works.is_empty(), "nothing yet")
	works.load_item()
	works.advance(5.0)
	assert_eq(works.finished, 0)
	works.is_turning = true
	works.advance(1.0)
	assert_true(works.is_working() and not works.is_empty(), "half way")
	works.advance(1.0)
	assert_true(not works.is_working() and not works.is_empty(), "done, but not taken out")
	assert_eq(works.empty(), 3)
	assert_true(works.is_empty(), "ready for the next one")
