extends GutTest


func _attack(scale: float) -> AttackData:
	var a := AttackData.new()
	a.damage_scale = scale
	return a


func _stats(attack: float, defense: float, crit: float) -> DerivedStats:
	var s := DerivedStats.new()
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


func test_magic_uses_magic_attack_and_magic_defense() -> void:
	var atk := _stats(10, 0, 0)
	atk.magic_attack = 40
	var def := _stats(0, 9999, 0)
	def.magic_defense = DamageFormula.DEFENSE_K
	var a := _attack(1.0)
	a.damage_type = AttackData.DamageType.MAGIC
	assert_eq(DamageFormula.compute(atk, def, a, SeededRng.new(1)).amount, 20)


func test_skill_multiplier_applies() -> void:
	var r := DamageFormula.compute(_stats(10, 0, 0), _stats(0, 0, 0), _attack(1.0), SeededRng.new(1), 1.3)
	assert_eq(r.amount, 13)


func test_full_flee_always_misses() -> void:
	var def := _stats(0, 0, 0)
	def.flee = 1.0
	var r := DamageFormula.compute(_stats(10, 0, 0), def, _attack(1.0), SeededRng.new(1))
	assert_true(r.is_miss)
	assert_eq(r.amount, 0)
