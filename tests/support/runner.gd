extends Node
## Loads every script and scene, then runs every *_test.gd. Exits with 1 on any failure.

const SOURCE_DIRS: PackedStringArray = ["res://src", "res://tests", "res://tools"]

var _failed: int = 0
var _passed: int = 0


func _ready() -> void:
	var paths: PackedStringArray = []
	for dir: String in SOURCE_DIRS:
		paths.append_array(_find_files(dir))
	for path: String in paths:
		_check_loads(path)
	if _failed == 0:
		for path: String in paths:
			if path.ends_with("_test.gd"):
				await _run_file(path)
	print("%d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 and _passed > 0 else 1)


func _find_files(dir: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() in ["gd", "tscn", "tres"]:
			found.append(dir.path_join(file))
	for child: String in DirAccess.get_directories_at(dir):
		found.append_array(_find_files(dir.path_join(child)))
	return found


func _check_loads(path: String) -> void:
	var resource: Resource = load(path)
	var script: GDScript = resource as GDScript
	if resource == null or (script != null and not script.can_instantiate()):
		_fail("%s does not compile or load" % path)


func _run_file(path: String) -> void:
	var script: GDScript = load(path)
	var ran: int = 0
	for method: Dictionary in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_"):
			ran += 1
			await _run_test(script, path, method_name)
	if ran == 0:
		_fail("%s has no test_ methods" % path)


func _run_test(script: GDScript, path: String, method_name: String) -> void:
	var test: TestCase = script.new()
	add_child(test)
	print("RUN  %s %s" % [path, method_name])
	await test.call(method_name)
	if test.assertion_count == 0:
		test.failures.append("made no assertions")
	if test.failures.is_empty():
		_passed += 1
	for failure: String in test.failures:
		_fail("%s %s: %s" % [path, method_name, failure])
	test.free()


func _fail(message: String) -> void:
	_failed += 1
	print("FAIL %s" % message)
