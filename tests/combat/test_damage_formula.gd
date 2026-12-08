extends GutTest


func _attack(scale: float) -> AttackData:
	var a := AttackData.new()
	a.damage_scale = scale
	return a


func _stats(attack: float, defense: float, crit: float) -> DamageFormula.CombatStats:
	var s := DamageFormula.CombatStats.new()
	s.attack = attack
	s.defense = defense
	s.crit_chance = crit
	return s


func test_scale_multiplies_damage() -> void:
	var r := DamageFormula.compute(_stats(10, 0, 0), _stats(0, 0, 0), _attack(1.5), SeededRng.new(1))
	assert_eq(r.amount, 15)
	assert_false(r.is_crit)


func test_defense_equal_to_k_halves_damage() -> void:
	var r := DamageFormula.compute(_stats(100, 0, 0), _stats(0, DamageFormula.DEFENSE_K, 0), _attack(1.0), SeededRng.new(1))
	assert_eq(r.amount, 50)


func test_crit_multiplies() -> void:
	var r := DamageFormula.compute(_stats(10, 0, 1.0), _stats(0, 0, 0), _attack(1.0), SeededRng.new(1))
	assert_true(r.is_crit)
	assert_eq(r.amount, 15)


func test_minimum_damage_is_one() -> void:
	var r := DamageFormula.compute(_stats(0.1, 0, 0), _stats(0, 9999, 0), _attack(1.0), SeededRng.new(1))
	assert_eq(r.amount, 1)
