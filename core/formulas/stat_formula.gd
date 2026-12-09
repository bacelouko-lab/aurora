## Calcula os atributos derivados de um personagem (GDD, secao 5).
## Entrada: personagem + definicoes; saida: DerivedStats. Funcao pura.
class_name StatFormula
extends RefCounted


## Atributos primarios totais: inicial + distribuidos + equipamento (base e afixos).
static func total_primary(c: CharacterData, bal: BalanceData, lookup: Callable) -> Stats:
	var s := Stats.new(bal.starting_attribute, bal.starting_attribute, bal.starting_attribute,
		bal.starting_attribute, bal.starting_attribute, bal.starting_attribute)
	s = s.plus(c.allocated)
	for item in c.equipment.all():
		var mods := item_modifiers(item, lookup)
		for i in Stats.KEYS.size():
			s.values[i] += roundi(float(mods.get(Stats.KEYS[i], 0.0)))
	return s


## Soma de todos os modificadores de um item (base do ItemData + afixos), por chave.
static func item_modifiers(item: ItemInstance, lookup: Callable) -> Dictionary:
	var out := {}
	var def: ItemData = lookup.call(item.base_id) as ItemData
	if def:
		for k: Variant in def.base_stats:
			var key := StringName(str(k))
			out[key] = float(out.get(key, 0.0)) + float(def.base_stats[k])
	for a in item.affixes:
		var affix: AffixData = lookup.call(a["id"]) as AffixData
		if affix:
			out[affix.stat] = float(out.get(affix.stat, 0.0)) + float(a["value"])
	return out


static func compute(c: CharacterData, bal: BalanceData, lookup: Callable) -> DerivedStats:
	var p := total_primary(c, bal, lookup)
	var cls: ClassData = lookup.call(c.class_id) as ClassData
	var d := _from_primary(p, c.level, bal, cls)
	_apply_derived_mods(d, c, lookup)
	_apply_passives(d, c, lookup)
	_clamp(d, bal)
	return d


static func _from_primary(p: Stats, level: int, bal: BalanceData, cls: ClassData) -> DerivedStats:
	var d := DerivedStats.new()
	var str_v := float(p.get_attr(Stats.Attr.STR))
	var agi := float(p.get_attr(Stats.Attr.AGI))
	var int_v := float(p.get_attr(Stats.Attr.INT))
	var vit := float(p.get_attr(Stats.Attr.VIT))
	var dex := float(p.get_attr(Stats.Attr.DEX))
	var luk := float(p.get_attr(Stats.Attr.LUK))
	var hp_mul := cls.hp_multiplier if cls else 1.0
	var mp_mul := cls.mp_multiplier if cls else 1.0
	var lv := float(level - 1)
	d.max_hp = (bal.base_hp + bal.hp_per_level * lv + bal.hp_per_vit * vit) * hp_mul
	d.max_mp = (bal.base_mp + bal.mp_per_level * lv + bal.mp_per_int * int_v) * mp_mul
	var base_atk := bal.base_attack + bal.attack_per_level * lv
	d.attack = base_atk + bal.attack_per_str * str_v
	d.ranged_attack = base_atk + bal.ranged_per_dex * dex
	d.magic_attack = base_atk + bal.magic_per_int * int_v
	d.defense = bal.defense_per_vit * vit + bal.defense_per_str * str_v
	d.magic_defense = bal.magic_defense_per_int * int_v
	d.crit_chance = bal.base_crit + bal.crit_per_luk * luk
	d.attack_speed = 1.0 + bal.attack_speed_per_agi * agi
	d.move_speed = 1.0 + bal.move_speed_per_agi * agi
	d.flee = bal.flee_per_agi * agi + bal.flee_per_luk * luk
	d.hp_regen = bal.hp_regen_per_vit * vit
	d.mp_regen = bal.mp_regen_base + bal.mp_regen_per_int * int_v
	d.drop_bonus = bal.drop_bonus_per_luk * luk
	return d


static func _apply_derived_mods(d: DerivedStats, c: CharacterData, lookup: Callable) -> void:
	for item in c.equipment.all():
		var mods := item_modifiers(item, lookup)
		for key: StringName in mods:
			d.add_key(key, float(mods[key]))


static func _apply_passives(d: DerivedStats, c: CharacterData, lookup: Callable) -> void:
	for skill_id: StringName in c.skill_levels:
		var lv := c.skill_level(skill_id)
		var skill: SkillData = lookup.call(skill_id) as SkillData
		if skill == null or skill.kind != SkillData.Kind.PASSIVE or lv <= 0:
			continue
		for k: Variant in skill.passive_per_level:
			d.add_key(StringName(str(k)), float(skill.passive_per_level[k]) * lv)


static func _clamp(d: DerivedStats, bal: BalanceData) -> void:
	d.flee = clampf(d.flee, 0.0, bal.max_flee)
	d.attack_speed = clampf(d.attack_speed, 0.5, bal.max_attack_speed)
	d.crit_chance = clampf(d.crit_chance, 0.0, 1.0)
	d.cooldown_reduction = clampf(d.cooldown_reduction, 0.0, 0.5)
	d.max_hp = maxf(1.0, d.max_hp)
