## Definicao de uma skill: quando libera, ate que nivel vai e o que faz.
## Ativas e especial apontam para um AttackData; passivas aplicam
## modificadores de atributos derivados por nivel.
class_name SkillData
extends GameData

enum Kind { ACTIVE, SPECIAL, PASSIVE }

@export var kind: Kind = Kind.ACTIVE
@export var unlock_level: int = 1
@export var max_level: int = 5
@export var attack_id: StringName = &""
## Bonus de dano por nivel acima do 1 (0.1 = +10% por nivel).
@export var damage_per_level: float = 0.1
## Reducao de recarga por nivel acima do 1, em segundos.
@export var cooldown_per_level: float = 0.0
## Passivas: atributo derivado -> valor por nivel (ex.: {"max_hp": 12}).
@export var passive_per_level: Dictionary = {}
@export var description_key: String = ""
## Icone do slot (arte do HUD).
@export var icon: Texture2D


func damage_multiplier(level: int) -> float:
	return 1.0 + damage_per_level * maxi(0, level - 1)


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("skill."):
		errors.append("id de skill deve comecar com 'skill.'")
	if kind != Kind.PASSIVE and attack_id == &"":
		errors.append("skill ativa/especial sem attack_id")
	for key: Variant in passive_per_level:
		if not StringName(str(key)) in DerivedStats.KEYS:
			errors.append("passiva com atributo desconhecido: %s" % key)
	return errors
