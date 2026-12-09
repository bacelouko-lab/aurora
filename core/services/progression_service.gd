## Regras de progressao: EXP, subida de nivel, pontos, penalidade de morte e
## reset de atributos (GDD, secoes 5 e 8). Unico lugar que muda nivel e EXP.
class_name ProgressionService
extends RefCounted

signal exp_changed(amount: int, source: StringName)
signal leveled_up(new_level: int)

var balance: BalanceData
var _exp_table: Array[int] = []   # indice = nivel; valor = EXP para o proximo


func _init(p_balance: BalanceData) -> void:
	balance = p_balance
	_exp_table.resize(balance.max_level + 1)
	for row in CsvTable.read(balance.exp_curve_path):
		var lv := int(row.get("level", "0"))
		if lv > 0 and lv <= balance.max_level:
			_exp_table[lv] = int(row.get("exp_to_next", "0"))


## EXP necessario para sair do nivel. 0 no nivel maximo.
func exp_to_next(level: int) -> int:
	if level <= 0 or level >= balance.max_level:
		return 0
	return _exp_table[level]


## EXP efetivo de um monstro, reduzido se ele for muito mais fraco.
func scaled_exp(base_exp: int, monster_level: int, player_level: int) -> int:
	if player_level - monster_level >= balance.low_level_gap:
		return maxi(1, roundi(base_exp * balance.low_level_exp_scale))
	return base_exp


## Concede EXP e sobe quantos niveis couberem. Retorna os niveis ganhos.
func grant_exp(c: CharacterData, amount: int, source: StringName) -> int:
	if amount <= 0 or c.level >= balance.max_level:
		return 0
	c.exp += amount
	exp_changed.emit(amount, source)
	var gained := 0
	while c.level < balance.max_level and c.exp >= exp_to_next(c.level):
		c.exp -= exp_to_next(c.level)
		c.level += 1
		c.unspent_stat_points += balance.stat_points_per_level
		c.unspent_skill_points += balance.skill_points_per_level
		gained += 1
		leveled_up.emit(c.level)
	if c.level >= balance.max_level:
		c.exp = 0
	return gained


## Perde uma porcentagem do EXP do nivel atual; nunca perde nivel.
## Retorna o EXP perdido.
func apply_death_penalty(c: CharacterData) -> int:
	if c.level <= balance.death_penalty_free_until:
		return 0
	var lost := mini(c.exp, roundi(exp_to_next(c.level) * balance.death_exp_penalty))
	c.exp -= lost
	if lost > 0:
		exp_changed.emit(-lost, &"death")
	return lost


func allocate_stat(c: CharacterData, attr: Stats.Attr, amount: int = 1) -> bool:
	if amount <= 0 or c.unspent_stat_points < amount:
		return false
	c.allocated.add_attr(attr, amount)
	c.unspent_stat_points -= amount
	return true


## Devolve todos os pontos distribuidos. So permitido fora de instancia (na cidade).
func reset_stats(c: CharacterData, in_town: bool) -> bool:
	if not in_town:
		return false
	c.unspent_stat_points += c.allocated.total()
	c.allocated = Stats.new()
	return true


## Pontos de skill gastos ate agora (nivel 1 de skills liberadas por nivel e gratis).
func spent_skill_points(c: CharacterData, lookup: Callable) -> int:
	var spent := 0
	for id: StringName in c.skill_levels:
		var skill: SkillData = lookup.call(id) as SkillData
		var free_level := 1 if skill and skill.kind != SkillData.Kind.PASSIVE else 0
		spent += maxi(0, c.skill_level(id) - free_level)
	return spent


## Libera no nivel 1 as skills ativas/especial cujo nivel minimo foi atingido.
## Passivas comecam no nivel 0 e precisam de pontos.
func unlock_skills(c: CharacterData, cls: ClassData, lookup: Callable) -> Array[StringName]:
	var unlocked: Array[StringName] = []
	if cls == null:
		return unlocked
	for id in cls.skills:
		var skill: SkillData = lookup.call(id) as SkillData
		if skill == null or c.skill_levels.has(id) or c.level < skill.unlock_level:
			continue
		c.skill_levels[id] = 0 if skill.kind == SkillData.Kind.PASSIVE else 1
		unlocked.append(id)
	return unlocked


func can_upgrade_skill(c: CharacterData, skill: SkillData) -> bool:
	return skill != null and c.unspent_skill_points > 0 and c.skill_levels.has(skill.id) \
		and c.level >= skill.unlock_level and c.skill_level(skill.id) < skill.max_level


func upgrade_skill(c: CharacterData, skill: SkillData) -> bool:
	if not can_upgrade_skill(c, skill):
		return false
	c.skill_levels[skill.id] = c.skill_level(skill.id) + 1
	c.unspent_skill_points -= 1
	return true


## Devolve os pontos de skill (mesma regra do reset de atributos).
func reset_skills(c: CharacterData, in_town: bool, lookup: Callable) -> bool:
	if not in_town:
		return false
	c.unspent_skill_points += spent_skill_points(c, lookup)
	for id: StringName in c.skill_levels:
		var skill: SkillData = lookup.call(id) as SkillData
		c.skill_levels[id] = 1 if skill and skill.kind != SkillData.Kind.PASSIVE else 0
	return true
