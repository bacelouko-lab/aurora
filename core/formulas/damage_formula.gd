## Calculo de dano (GDD, secao 3). Usa os atributos derivados do atacante e do
## alvo: ataque fisico contra defesa, ou ataque magico contra defesa magica.
class_name DamageFormula
extends RefCounted


class Result:
	extends RefCounted
	var amount: int
	var is_crit: bool
	var is_miss: bool

	func _init(p_amount: int, p_crit: bool, p_miss: bool = false) -> void:
		amount = p_amount
		is_crit = p_crit
		is_miss = p_miss


## Constante da reducao por defesa: com defesa = DEFENSE_K, o dano cai pela metade.
const DEFENSE_K := 100.0


## [param multiplier] vem do nivel da skill (1.0 = sem bonus).
## Quando o alvo esquiva (flee), o resultado vem com is_miss e dano 0.
static func compute(atk: DerivedStats, def: DerivedStats, attack: AttackData, rng: SeededRng, multiplier: float = 1.0) -> Result:
	if def.flee > 0.0 and rng.chance(def.flee):
		return Result.new(0, false, true)
	var magic := attack.damage_type == AttackData.DamageType.MAGIC
	var power := atk.magic_attack if magic else atk.attack
	var defense := def.magic_defense if magic else def.defense
	var raw := power * attack.damage_scale * multiplier
	var is_crit := rng.chance(atk.crit_chance)
	if is_crit:
		raw *= atk.crit_multiplier
	var reduction := maxf(0.0, defense) / (maxf(0.0, defense) + DEFENSE_K)
	return Result.new(maxi(1, roundi(raw * (1.0 - reduction))), is_crit)
