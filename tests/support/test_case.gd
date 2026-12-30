class_name TestCase
extends Node
## Base class for all tests. The runner makes a fresh instance in the tree for each test method.

var assertion_count: int = 0
var failures: PackedStringArray = []


func assert_true(condition: bool, message: String) -> void:
	assertion_count += 1
	if not condition:
		failures.append(message)


func assert_eq(actual: Variant, expected: Variant) -> void:
	var same: bool = typeof(actual) == typeof(expected) and actual == expected
	assert_true(same, "expected %s, got %s" % [var_to_str(expected), var_to_str(actual)])


## Instantiates a scene under this test, so it is freed together with the test.
func add_scene(scene: PackedScene) -> Node:
	var node: Node = scene.instantiate()
	add_child(node)
	return node
