extends GutTest
## Cadeia de golpes do ataque basico (prova 3D).


func _atk(startup: int, active: int, recovery: int, cancel_from: int) -> AttackData:
	var a := AttackData.new()
	a.startup = startup
	a.active = active
	a.recovery = recovery
	a.cancel_from = cancel_from
	return a


func _chain() -> ComboChain:
	var arr: Array[AttackData] = [_atk(3, 2, 4, 5), _atk(3, 2, 4, 5), _atk(4, 2, 6, 8)]
	return ComboChain.new(arr)


func _run(c: ComboChain, frames: int) -> Array[ComboChain.Event]:
	var all: Array[ComboChain.Event] = []
	for i: int in frames:
		all.append_array(c.tick())
	return all


func test_single_press_plays_one_attack_and_ends() -> void:
	var c := _chain()
	assert_true(c.press())
	var ev := _run(c, 9)
	assert_eq(ev, [ComboChain.Event.ACTIVE, ComboChain.Event.ENDED] as Array[ComboChain.Event])
	assert_false(c.is_busy())


func test_buffered_press_chains_at_cancel_window() -> void:
	var c := _chain()
	c.press()
	_run(c, 1)
	assert_false(c.press(), "aperto durante o golpe fica no buffer")
	_run(c, 3)
	assert_eq(c.step, 0)
	var ev := _run(c, 1)
	assert_eq(c.step, 1)
	assert_true(ComboChain.Event.STARTED in ev)


func test_last_step_does_not_buffer() -> void:
	var c := _chain()
	c.press()
	_run(c, 5)
	c.press()
	_run(c, 5)
	c.press()
	_run(c, 2)
	assert_eq(c.step, 2)
	c.press()
	_run(c, 13)
	assert_false(c.is_busy(), "no ultimo golpe o aperto nao inicia outro")


func test_active_window_follows_frame_data() -> void:
	var c := _chain()
	c.press()
	var active: Array[bool] = []
	for i: int in 6:
		c.tick()
		active.append(c.is_active())
	assert_eq(active, [false, false, true, true, false, false] as Array[bool])
