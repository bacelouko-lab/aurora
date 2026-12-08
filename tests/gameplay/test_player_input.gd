extends GutTest


func test_double_tap_same_direction_triggers_dash() -> void:
	var input := PlayerInput.new()
	assert_false(input.register_tap(1.0, 1000))
	assert_true(input.register_tap(1.0, 1200))


func test_slow_taps_do_not_dash() -> void:
	var input := PlayerInput.new()
	input.register_tap(-1.0, 1000)
	assert_false(input.register_tap(-1.0, 1000 + PlayerInput.DOUBLE_TAP_MS + 1))


func test_opposite_directions_do_not_dash() -> void:
	var input := PlayerInput.new()
	input.register_tap(-1.0, 1000)
	assert_false(input.register_tap(1.0, 1100))


func test_triple_tap_gives_only_one_dash() -> void:
	var input := PlayerInput.new()
	input.register_tap(1.0, 1000)
	assert_true(input.register_tap(1.0, 1100))
	assert_false(input.register_tap(1.0, 1200))
