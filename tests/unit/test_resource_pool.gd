extends GutTest


func test_spend_only_when_enough() -> void:
	var mp := ResourcePool.new(20.0)
	assert_true(mp.spend(15.0))
	assert_false(mp.spend(10.0))
	assert_almost_eq(mp.current, 5.0, 0.001)


func test_clamps_between_zero_and_max() -> void:
	var hp := ResourcePool.new(100.0, 50.0)
	hp.add(500.0)
	assert_almost_eq(hp.current, 100.0, 0.001)
	hp.damage(999.0)
	assert_almost_eq(hp.current, 0.0, 0.001)


func test_depleted_signal() -> void:
	var hp := ResourcePool.new(10.0)
	watch_signals(hp)
	hp.damage(10.0)
	assert_signal_emitted(hp, "depleted")


func test_regen_tick() -> void:
	var mp := ResourcePool.new(50.0, 0.0, 2.0)
	mp.tick(1.5)
	assert_almost_eq(mp.current, 3.0, 0.001)


func test_energy_starts_empty_when_asked() -> void:
	var energy := ResourcePool.new(100.0, 0.0)
	assert_true(energy.is_empty())
	energy.add(100.0)
	assert_true(energy.is_full())
