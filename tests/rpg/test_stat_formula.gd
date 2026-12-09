extends GutTest

var fx: RpgFixtures


func before_each() -> void:
	fx = RpgFixtures.new()


func _char() -> CharacterData:
	return CharacterData.new()


func test_base_values_from_starting_attributes() -> void:
	var d := StatFormula.compute(_char(), fx.balance, fx.lookup)
	var b := fx.balance
	assert_almost_eq(d.max_hp, b.base_hp + b.hp_per_vit * b.starting_attribute, 0.01)
	assert_almost_eq(d.attack, b.base_attack + b.attack_per_str * b.starting_attribute, 0.01)


func test_allocated_str_raises_attack() -> void:
	var c := _char()
	var before := StatFormula.compute(c, fx.balance, fx.lookup).attack
	c.allocated.add_attr(Stats.Attr.STR, 5)
	var after := StatFormula.compute(c, fx.balance, fx.lookup).attack
	assert_almost_eq(after - before, 5 * fx.balance.attack_per_str, 0.01)


func test_level_raises_hp() -> void:
	var c := _char()
	c.level = 5
	var d := StatFormula.compute(c, fx.balance, fx.lookup)
	assert_almost_eq(d.max_hp, fx.balance.base_hp + 4 * fx.balance.hp_per_level + fx.balance.hp_per_vit, 0.01)


func test_equipment_base_and_affixes_apply() -> void:
	var c := _char()
	var base := StatFormula.compute(c, fx.balance, fx.lookup)
	var sword := ItemInstance.create(&"item.sword")
	sword.add_affix(&"affix.str", 3.0)
	sword.add_affix(&"affix.attack", 4.0)
	c.equipment.put(Equipment.Slot.WEAPON, sword)
	var d := StatFormula.compute(c, fx.balance, fx.lookup)
	assert_almost_eq(d.attack - base.attack, 10.0 + 4.0 + 3 * fx.balance.attack_per_str, 0.01)
	assert_eq(StatFormula.total_primary(c, fx.balance, fx.lookup).get_attr(Stats.Attr.STR), 1 + 3)


func test_passive_adds_per_level() -> void:
	var c := _char()
	var base := StatFormula.compute(c, fx.balance, fx.lookup)
	c.skill_levels[&"skill.vigor"] = 2
	var d := StatFormula.compute(c, fx.balance, fx.lookup)
	assert_almost_eq(d.max_hp - base.max_hp, 30.0, 0.01)


func test_flee_is_capped() -> void:
	var c := _char()
	c.allocated.add_attr(Stats.Attr.AGI, 9999)
	assert_almost_eq(StatFormula.compute(c, fx.balance, fx.lookup).flee, fx.balance.max_flee, 0.0001)
