extends TestCase


func test_a_splash_plays_once_and_is_gone() -> void:
	var water: WaterMap = WaterMap.new(WaterSettings.new())
	water.add_river(Waters.river(Vector2i(0, 0), Vector2i(5, 0), 100))
	var layer: SplashLayer = SplashLayer.new()
	layer.sheet = preload("res://assets/sprites/splash.png")
	layer.show_beat(7)
	layer.splash(water, Vector2i(2, 0), false)
	var sprite: Sprite2D = layer.get_child(0) as Sprite2D
	var frames: Array[int] = []
	for beat: int in range(7, 7 + SplashLayer.FRAMES):
		layer.show_beat(beat)
		frames.append(sprite.frame)
	assert_eq(frames, [6, 7, 8, 9, 10, 11] as Array[int])
	layer.show_beat(7 + SplashLayer.FRAMES)
	assert_true(sprite.is_queued_for_deletion(), "it has faded")
	layer.free()
