extends GutTest

var fx: RpgFixtures
var svc: ProgressionService


func before_each() -> void:
	fx = RpgFixtures.new()
	svc = ProgressionService.new(fx.balance)


func test_curve_loaded_from_csv() -> void:
	assert_eq(svc.exp_to_next(1), 100)
	assert_eq(svc.exp_to_next(2), 300)
	assert_eq(svc.exp_to_next(fx.balance.max_level), 0)


func test_level_up_grants_points_and_carries_exp() -> void:
	var c := CharacterData.new()
	assert_eq(svc.grant_exp(c, 150, &"test"), 1)
	assert_eq(c.level, 2)
	assert_eq(c.exp, 50)
	assert_eq(c.unspent_stat_points, 5)
	assert_eq(c.unspent_skill_points, 1)


func test_multiple_levels_at_once() -> void:
	var c := CharacterData.new()
	assert_eq(svc.grant_exp(c, 100 + 300 + 580, &"test"), 3)
	assert_eq(c.level, 4)
	assert_eq(c.exp, 0)


func test_max_level_stops() -> void:
	var c := CharacterData.new()
	c.level = fx.balance.max_level
	assert_eq(svc.grant_exp(c, 99999, &"test"), 0)
	assert_eq(c.exp, 0)


func test_low_level_monsters_give_less() -> void:
	assert_eq(svc.scaled_exp(100, 1, 6), 20)
	assert_eq(svc.scaled_exp(100, 2, 6), 100)


func test_no_death_penalty_until_level_10() -> void:
	var c := CharacterData.new()
	c.level = 10
	c.exp = 500
	assert_eq(svc.apply_death_penalty(c), 0)
	assert_eq(c.exp, 500)


func test_death_penalty_never_loses_level() -> void:
	var c := CharacterData.new()
	c.level = 11
	c.exp = 10
	var lost := svc.apply_death_penalty(c)
	assert_eq(lost, 10)
	assert_eq(c.level, 11)
	assert_eq(c.exp, 0)
	c.exp = 5000
	assert_eq(svc.apply_death_penalty(c), roundi(svc.exp_to_next(11) * 0.05))


func test_allocate_and_reset_only_in_town() -> void:
	var c := CharacterData.new()
	c.unspent_stat_points = 3
	assert_true(svc.allocate_stat(c, Stats.Attr.STR, 2))
	assert_false(svc.allocate_stat(c, Stats.Attr.STR, 2))
	assert_eq(c.allocated.get_attr(Stats.Attr.STR), 2)
	assert_false(svc.reset_stats(c, false))
	assert_true(svc.reset_stats(c, true))
	assert_eq(c.unspent_stat_points, 3)
	assert_eq(c.allocated.total(), 0)


func test_skills_unlock_by_level_and_upgrade_with_points() -> void:
	var c := CharacterData.new()
	var cls: ClassData = fx.lookup(&"class.novice")
	var unlocked := svc.unlock_skills(c, cls, fx.lookup)
	assert_eq(unlocked, [&"skill.slash"] as Array[StringName])
	assert_eq(c.skill_level(&"skill.slash"), 1)
	svc.grant_exp(c, 400, &"test")   # nivel 3
	svc.unlock_skills(c, cls, fx.lookup)
	assert_eq(c.skill_level(&"skill.late"), 1)
	assert_eq(c.skill_level(&"skill.vigor"), 0)
	assert_true(svc.upgrade_skill(c, fx.lookup(&"skill.vigor")))
	assert_true(svc.upgrade_skill(c, fx.lookup(&"skill.slash")))
	assert_false(svc.upgrade_skill(c, fx.lookup(&"skill.slash")), "sem pontos")
	assert_true(svc.reset_skills(c, true, fx.lookup))
	assert_eq(c.unspent_skill_points, 2)
	assert_eq(c.skill_level(&"skill.slash"), 1)
	assert_eq(c.skill_level(&"skill.vigor"), 0)


func test_skill_damage_multiplier() -> void:
	var s := SkillData.new()
	s.damage_per_level = 0.1
	assert_almost_eq(s.damage_multiplier(1), 1.0, 0.0001)
	assert_almost_eq(s.damage_multiplier(3), 1.2, 0.0001)
