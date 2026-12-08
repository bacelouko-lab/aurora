## Controla o juggle de um alvo no ar: cada golpe no ar aumenta a gravidade
## e conta para o limite. Passado o limite, o alvo cai e nao recebe mais
## golpes ate levantar. Evita combos infinitos (GDD, secao 3).
class_name JuggleState
extends RefCounted

var max_air_hits: int
var gravity_step: float
var air_hits: int = 0
var airborne: bool = false


func _init(p_max_air_hits: int = 10, p_gravity_step: float = 0.12) -> void:
	max_air_hits = p_max_air_hits
	gravity_step = p_gravity_step


func start() -> void:
	airborne = true
	air_hits = 0


## Registra um golpe no ar. Retorna false se o alvo ja passou do limite.
func register_hit() -> bool:
	if not airborne:
		return true
	if air_hits >= max_air_hits:
		return false
	air_hits += 1
	return true


func gravity_multiplier() -> float:
	return 1.0 + gravity_step * air_hits


func is_exhausted() -> bool:
	return airborne and air_hits >= max_air_hits


func land() -> void:
	airborne = false
	air_hits = 0
