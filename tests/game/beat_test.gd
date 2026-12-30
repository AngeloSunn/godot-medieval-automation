extends TestCase


func test_a_movement_shows_each_picture_once_and_for_equally_long() -> void:
	var seen: Dictionary[int, int] = {}
	for beat: int in 12:
		var picture: int = Beat.picture(beat / 12.0, 6)
		seen[picture] = seen.get(picture, 0) + 1
	assert_eq(seen.size(), 6)
	assert_true(seen.values().all(func(times: int) -> bool: return times == 2), str(seen))
	assert_eq(Beat.picture(1.0, 6), 5)


func test_it_counts_the_beats_in_a_time() -> void:
	assert_eq(Beat.count(0.0), 0)
	assert_eq(Beat.count(1.0), Beat.PER_SECOND)
