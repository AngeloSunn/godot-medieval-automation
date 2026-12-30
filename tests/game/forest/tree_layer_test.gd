extends TestCase

const BEATS_PER_PICTURE: int = 2


func test_the_pictures_follow_the_life_of_a_tree() -> void:
	var tree: Forest.Plant = Forest.Plant.new()
	assert_eq(_column(tree), TreeLayer.GROWN)
	tree.enter(Forest.Stage.FALLING)
	tree.cut_from = Vector2i.LEFT
	assert_eq(_column(tree), TreeLayer.FALLING_RIGHT)
	tree.seconds = 5.0
	assert_eq(_column(tree), TreeLayer.FALLING_RIGHT + TreeLayer.FALL_LENGTH - 1)
	tree.cut_from = Vector2i.RIGHT
	assert_eq(_column(tree), TreeLayer.FALLING_LEFT + TreeLayer.FALL_LENGTH - 1)
	tree.enter(Forest.Stage.STUMP)
	assert_eq(_column(tree), TreeLayer.STUMP)
	tree.enter(Forest.Stage.YOUNG)
	assert_eq(_column(tree), TreeLayer.YOUNG)


func _column(tree: Forest.Plant) -> int:
	return TreeLayer.column_for(tree, BEATS_PER_PICTURE)
