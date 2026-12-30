extends SceneTree
## Runs a scene in a real window and saves screenshots. Start it through tools/screenshot.py.

const RESIZE_TIMEOUT_MS: int = 4000

var _options: Dictionary[String, String] = {}


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		_options[argument.get_slice("=", 0)] = argument.substr(argument.find("=") + 1)
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var size_parts: PackedStringArray = _options["size"].split("x")
	var size: Vector2i = Vector2i(size_parts[0].to_int(), size_parts[1].to_int())
	if not await _resize(size):
		_stop("The window is %s, not %s. Try a smaller --size." % [root.size, size])
		return
	var scene: String = _options["scene"]
	if scene.is_empty():
		scene = ProjectSettings.get_setting("application/run/main_scene")
	if change_scene_to_file(scene) != OK:
		_stop("Cannot open scene %s." % scene)
		return
	await scene_changed
	# why: game time and not real time, because the system slows down windows that are covered
	var start: int = Engine.get_physics_frames()
	for moment: String in _options["at"].split(","):
		var ticks: float = moment.to_float() * Engine.physics_ticks_per_second
		while Engine.get_physics_frames() - start < ticks:
			await process_frame
		await RenderingServer.frame_post_draw
		var path: String = "%s_%ss.png" % [_options["out"], moment]
		if root.get_texture().get_image().save_png(path) != OK:
			_stop("Cannot write %s." % path)
			return
		print("saved %s" % path)
	quit()


func _resize(size: Vector2i) -> bool:
	root.mode = Window.MODE_WINDOWED
	root.borderless = true
	root.size = size
	root.position = Vector2i.ZERO
	var start: int = Time.get_ticks_msec()
	while root.get_texture().get_image().get_size() != size:
		if Time.get_ticks_msec() - start > RESIZE_TIMEOUT_MS:
			return false
		await process_frame
	return true


func _stop(message: String) -> void:
	push_error(message)
	quit(1)
