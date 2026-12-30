extends TestCase


func test_a_straight_way_crosses_the_middle() -> void:
	assert_eq(FlowPath.point(Vector2i.LEFT, Vector2i.RIGHT, 0.0), Vector2(-0.5, 0.0))
	assert_eq(FlowPath.point(Vector2i.LEFT, Vector2i.RIGHT, 0.5), Vector2.ZERO)
	assert_eq(FlowPath.point(Vector2i.LEFT, Vector2i.RIGHT, 1.0), Vector2(0.5, 0.0))
	assert_eq(FlowPath.heading(Vector2i.LEFT, Vector2i.RIGHT, 0.3), Vector2.RIGHT)


func test_a_bend_turns_from_one_side_to_the_other() -> void:
	assert_eq(FlowPath.point(Vector2i.LEFT, Vector2i.DOWN, 1.0), Vector2(0.0, 0.5))
	assert_eq(FlowPath.heading(Vector2i.LEFT, Vector2i.DOWN, 0.0), Vector2.RIGHT)
	assert_eq(FlowPath.heading(Vector2i.LEFT, Vector2i.DOWN, 1.0), Vector2.DOWN)
