## Calculo de dano (GDD, secao 3). No M1 usa atributos simples; no M2 recebe
## os atributos derivados de FOR/DES/INT/SOR.
class_name DamageFormula
extends RefCounted

## Atributos minimos para o calculo. Substituido por DerivedStats no M2.
class CombatStats:
	extends RefCounted
	var attack: float = 10.0
	var defense: float = 0.0
	var crit_chance: float = 0.05
	var crit_multiplier: float = 1.5


class Result:
	extends RefCounted
	var amount: int
	var is_crit: bool

	func _init(p_amount: int, p_crit: bool) -> void:
		amount = p_amount
		is_crit = p_crit


## Constante da reducao por defesa: com defesa = DEFENSE_K, o dano cai pela metade.
const DEFENSE_K := 100.0


static func compute(atk: CombatStats, def: CombatStats, attack: AttackData, rng: SeededRng) -> Result:
	var raw := atk.attack * attack.damage_scale
	var is_crit := rng.chance(atk.crit_chance)
	if is_crit:
		raw *= atk.crit_multiplier
	var reduction := def.defense / (def.defense + DEFENSE_K)
	return Result.new(maxi(1, roundi(raw * (1.0 - reduction))), is_crit)
