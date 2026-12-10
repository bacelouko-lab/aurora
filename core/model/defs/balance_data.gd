## Constantes de balanceamento do jogo. Tudo que e numero de regra fica aqui
## (ou em tabelas CSV), nunca no codigo.
class_name BalanceData
extends GameData

@export_group("Mundo 3D")
## Conversao das medidas dos dados de combate (em pixels do 2D) para metros.
@export var pixels_per_meter: float = 100.0

@export_group("Progressao")
@export var max_level: int = 20
@export var stat_points_per_level: int = 5
@export var skill_points_per_level: int = 1
@export var starting_attribute: int = 1
## Arquivo CSV com a curva de EXP (colunas: level, exp_to_next).
@export_file("*.csv") var exp_curve_path: String = "res://data/balance/exp_curve.csv"
## Monstros com 5+ niveis abaixo do jogador dao EXP reduzido.
@export var low_level_gap: int = 5
@export var low_level_exp_scale: float = 0.2

@export_group("Morte")
@export var death_exp_penalty: float = 0.05
## Ate este nivel (inclusive) nao ha penalidade.
@export var death_penalty_free_until: int = 10

@export_group("Atributos derivados")
@export var base_hp: float = 120.0
@export var hp_per_level: float = 12.0
@export var hp_per_vit: float = 10.0
@export var base_mp: float = 30.0
@export var mp_per_level: float = 3.0
@export var mp_per_int: float = 4.0
@export var base_attack: float = 8.0
@export var attack_per_level: float = 1.0
@export var attack_per_str: float = 2.0
@export var ranged_per_dex: float = 2.0
@export var magic_per_int: float = 2.2
@export var defense_per_vit: float = 1.0
@export var defense_per_str: float = 0.3
@export var magic_defense_per_int: float = 1.0
@export var crit_per_luk: float = 0.004
@export var base_crit: float = 0.05
@export var attack_speed_per_agi: float = 0.008
@export var move_speed_per_agi: float = 0.003
@export var flee_per_agi: float = 0.002
@export var flee_per_luk: float = 0.001
@export var hp_regen_per_vit: float = 0.1
@export var mp_regen_base: float = 1.0
@export var mp_regen_per_int: float = 0.08
@export var drop_bonus_per_luk: float = 0.002
@export var max_flee: float = 0.3
@export var max_attack_speed: float = 1.6

@export_group("Loot")
## Chance base de cada raridade (Comum, Incomum, Raro). A soma deve ser 1.
@export var rarity_chances: PackedFloat32Array = PackedFloat32Array([0.80, 0.17, 0.03])
@export var uncommon_affixes := Vector2i(1, 2)
@export var rare_affixes := Vector2i(3, 4)
## Multiplicador dos valores dos afixos em itens raros.
@export var rare_affix_value_scale: float = 1.25


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("balance."):
		errors.append("id deve comecar com 'balance.'")
	var sum := 0.0
	for c in rarity_chances:
		sum += c
	if absf(sum - 1.0) > 0.001:
		errors.append("rarity_chances deve somar 1 (soma %.3f)" % sum)
	return errors
