extends GutTest


func test_ground_hits_are_always_allowed() -> void:
	var j := JuggleState.new(2)
	for i in 5:
		assert_true(j.register_hit())


func test_air_hits_stop_at_limit() -> void:
	var j := JuggleState.new(3)
	j.start()
	assert_true(j.register_hit())
	assert_true(j.register_hit())
	assert_true(j.register_hit())
	assert_false(j.register_hit())
	assert_true(j.is_exhausted())


func test_gravity_grows_with_each_air_hit() -> void:
	var j := JuggleState.new(10, 0.1)
	j.start()
	assert_almost_eq(j.gravity_multiplier(), 1.0, 0.001)
	j.register_hit()
	j.register_hit()
	assert_almost_eq(j.gravity_multiplier(), 1.2, 0.001)


func test_landing_resets() -> void:
	var j := JuggleState.new(1)
	j.start()
	j.register_hit()
	j.land()
	assert_false(j.is_exhausted())
	assert_almost_eq(j.gravity_multiplier(), 1.0, 0.001)
