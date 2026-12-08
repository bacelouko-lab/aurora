extends GutTest

const P := CancelRules.Priority


func test_free_state_accepts_anything() -> void:
	assert_true(CancelRules.can_cancel(P.NONE, false, P.AUTO))


func test_nothing_cancels_outside_window_except_special() -> void:
	assert_false(CancelRules.can_cancel(P.AUTO, false, P.SKILL))
	assert_true(CancelRules.can_cancel(P.AUTO, false, P.SPECIAL))


func test_higher_or_equal_priority_cancels_in_window() -> void:
	assert_true(CancelRules.can_cancel(P.AUTO, true, P.AUTO))
	assert_true(CancelRules.can_cancel(P.AUTO, true, P.SKILL))
	assert_true(CancelRules.can_cancel(P.SKILL, true, P.DASH))
	assert_true(CancelRules.can_cancel(P.SKILL, true, P.DODGE))


func test_lower_priority_does_not_cancel() -> void:
	assert_false(CancelRules.can_cancel(P.SKILL, true, P.AUTO))


func test_dash_and_dodge_reset_the_chain() -> void:
	assert_true(CancelRules.can_cancel(P.DASH, true, P.AUTO))
	assert_true(CancelRules.can_cancel(P.DODGE, true, P.AUTO))
	assert_false(CancelRules.can_cancel(P.DASH, false, P.AUTO))


func test_gdd_example_chain() -> void:
	# ataque -> ataque -> skill -> dash -> ataque -> esquiva -> skill
	var chain := [P.AUTO, P.AUTO, P.SKILL, P.DASH, P.AUTO, P.DODGE, P.SKILL]
	for i in range(1, chain.size()):
		assert_true(CancelRules.can_cancel(chain[i - 1], true, chain[i]), "passo %d" % i)


func test_special_breaks_hitstun_only_with_full_energy() -> void:
	assert_true(CancelRules.can_break_hitstun(P.SPECIAL, true))
	assert_false(CancelRules.can_break_hitstun(P.SPECIAL, false))
	assert_false(CancelRules.can_break_hitstun(P.DODGE, true))
