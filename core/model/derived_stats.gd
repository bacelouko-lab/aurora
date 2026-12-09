## Atributos derivados usados em combate, calculados por StatFormula a partir
## dos atributos primarios, do equipamento e das passivas.
class_name DerivedStats
extends RefCounted

## Chaves que afixos e passivas podem modificar diretamente.
const KEYS: Array[StringName] = [
	&"max_hp", &"max_mp", &"attack", &"ranged_attack", &"magic_attack", &"defense",
	&"magic_defense", &"crit_chance", &"crit_multiplier", &"attack_speed", &"move_speed",
	&"hp_regen", &"mp_regen", &"flee", &"drop_bonus", &"energy_gain", &"cooldown_reduction",
]

var max_hp: float = 100.0
var max_mp: float = 30.0
var attack: float = 10.0
var ranged_attack: float = 10.0
var magic_attack: float = 10.0
var defense: float = 0.0
var magic_defense: float = 0.0
var crit_chance: float = 0.05
var crit_multiplier: float = 1.5
## Multiplicador da velocidade das animacoes de ataque (1.0 = normal).
var attack_speed: float = 1.0
## Multiplicador da velocidade de movimento (1.0 = normal).
var move_speed: float = 1.0
var hp_regen: float = 0.0
var mp_regen: float = 1.0
## Chance de evitar dano por completo (esquiva passiva).
var flee: float = 0.0
## Bonus na chance de raridade dos drops.
var drop_bonus: float = 0.0
## Multiplicador de ganho de energia.
var energy_gain: float = 1.0
## Reducao de recarga (0.1 = 10%).
var cooldown_reduction: float = 0.0


func add_key(key: StringName, amount: float) -> void:
	if key in KEYS:
		set(key, float(get(key)) + amount)


func to_dict() -> Dictionary:
	var d := {}
	for k in KEYS:
		d[String(k)] = get(k)
	return d
