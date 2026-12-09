## Os 6 atributos primarios (GDD, secao 5): FOR, AGI, INT, VIT, DES, SOR.
## Dado puro, serializavel.
class_name Stats
extends RefCounted

enum Attr { STR, AGI, INT, VIT, DEX, LUK }

const KEYS: Array[StringName] = [&"str", &"agi", &"int", &"vit", &"dex", &"luk"]

var values: Array[int] = [0, 0, 0, 0, 0, 0]


func _init(str_v: int = 0, agi: int = 0, int_v: int = 0, vit: int = 0, dex: int = 0, luk: int = 0) -> void:
	values = [str_v, agi, int_v, vit, dex, luk]


func get_attr(attr: Attr) -> int:
	return values[attr]


func set_attr(attr: Attr, value: int) -> void:
	values[attr] = value


func add_attr(attr: Attr, amount: int) -> void:
	values[attr] += amount


func total() -> int:
	var sum := 0
	for v in values:
		sum += v
	return sum


func plus(other: Stats) -> Stats:
	var out := Stats.new()
	for i in values.size():
		out.values[i] = values[i] + other.values[i]
	return out


func duplicate_stats() -> Stats:
	var out := Stats.new()
	out.values = values.duplicate()
	return out


func to_dict() -> Dictionary:
	var d := {}
	for i in KEYS.size():
		d[String(KEYS[i])] = values[i]
	return d


static func from_dict(d: Dictionary) -> Stats:
	var s := Stats.new()
	for i in KEYS.size():
		s.values[i] = int(d.get(String(KEYS[i]), 0))
	return s


static func key_to_attr(key: StringName) -> int:
	return KEYS.find(key)
