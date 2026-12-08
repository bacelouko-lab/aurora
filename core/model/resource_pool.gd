## Um recurso com valor atual e maximo: HP, MP ou energia.
## Dado puro, sem no, serializavel.
class_name ResourcePool
extends RefCounted

signal changed(current: float, maximum: float)
signal depleted

var maximum: float
var current: float
## Quanto regenera por segundo.
var regen_per_second: float


func _init(p_maximum: float = 100.0, p_current: float = -1.0, p_regen: float = 0.0) -> void:
	maximum = p_maximum
	current = p_maximum if p_current < 0.0 else clampf(p_current, 0.0, p_maximum)
	regen_per_second = p_regen


func is_full() -> bool:
	return current >= maximum


func is_empty() -> bool:
	return current <= 0.0


func can_spend(amount: float) -> bool:
	return current >= amount


## Gasta [param amount] se houver o bastante. Retorna se gastou.
func spend(amount: float) -> bool:
	if not can_spend(amount):
		return false
	_set_value(current - amount)
	return true


func add(amount: float) -> void:
	_set_value(current + amount)


func damage(amount: float) -> void:
	_set_value(current - amount)
	if is_empty():
		depleted.emit()


func refill() -> void:
	_set_value(maximum)


func tick(delta: float) -> void:
	if regen_per_second != 0.0 and not is_full():
		_set_value(current + regen_per_second * delta)


func ratio() -> float:
	return 0.0 if maximum <= 0.0 else current / maximum


func _set_value(value: float) -> void:
	var v := clampf(value, 0.0, maximum)
	if is_equal_approx(v, current):
		current = v
		return
	current = v
	changed.emit(current, maximum)
