## Gerador de numeros aleatorios com semente. Usado no combate e no loot para
## que um resultado possa ser reproduzido (bugs, testes e, no futuro, servidor).
class_name SeededRng
extends RefCounted

var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	if seed_value == 0:
		_rng.randomize()
	else:
		_rng.seed = seed_value


func chance(probability: float) -> bool:
	return _rng.randf() < probability


func range_int(from: int, to: int) -> int:
	return _rng.randi_range(from, to)


func range_float(from: float, to: float) -> float:
	return _rng.randf_range(from, to)
