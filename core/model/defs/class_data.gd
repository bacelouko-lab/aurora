## Definicao de uma classe (Aprendiz, Espadachim...).
class_name ClassData
extends GameData

@export var previous_class: StringName = &""
## Nivel minimo para evoluir para esta classe (0 = classe inicial).
@export var evolve_level: int = 0
@export var max_level: int = 10
## Skills da classe (ativas, especial e passivas), por ID.
@export var skills: Array[StringName] = []
## Tipo de arma que a classe usa (para requisitos de item).
@export var weapon_type: StringName = &""
@export var hp_multiplier: float = 1.0
@export var mp_multiplier: float = 1.0


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("class."):
		errors.append("id de classe deve comecar com 'class.'")
	return errors
