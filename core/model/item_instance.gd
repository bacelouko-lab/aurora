## Um item que existe no jogo (caiu, esta no inventario ou equipado).
## Aponta para a definicao (ItemData) pelo ID e guarda o que foi rolado.
class_name ItemInstance
extends RefCounted

enum Rarity { COMMON, UNCOMMON, RARE, EPIC }

const RARITY_COLORS := [Color(0.92, 0.92, 0.92), Color(0.35, 0.9, 0.35), Color(0.35, 0.6, 1.0), Color(0.75, 0.4, 1.0)]

static var _counter: int = 0

var uid: String
var base_id: StringName
var level: int = 1
var rarity: Rarity = Rarity.COMMON
var quantity: int = 1
## Lista de {"id": StringName, "value": float}.
var affixes: Array[Dictionary] = []


static func create(p_base_id: StringName, p_level: int = 1, p_rarity: Rarity = Rarity.COMMON) -> ItemInstance:
	var item := ItemInstance.new()
	item.uid = new_uid()
	item.base_id = p_base_id
	item.level = p_level
	item.rarity = p_rarity
	return item


static func new_uid() -> String:
	_counter += 1
	return "i_%x_%x" % [Time.get_unix_time_from_system() as int, _counter + randi() % 4096 * 65536]


func add_affix(affix_id: StringName, value: float) -> void:
	affixes.append({"id": affix_id, "value": value})


## Soma de um atributo vindo dos afixos (o atributo base vem do ItemData).
func affix_total(stat: StringName, lookup: Callable) -> float:
	var sum := 0.0
	for a in affixes:
		var def: AffixData = lookup.call(a["id"])
		if def and def.stat == stat:
			sum += float(a["value"])
	return sum


func to_dict() -> Dictionary:
	var aff: Array = []
	for a in affixes:
		aff.append({"id": String(a["id"]), "value": a["value"]})
	return {"uid": uid, "base": String(base_id), "lvl": level, "rar": int(rarity), "qty": quantity, "aff": aff}


static func from_dict(d: Dictionary) -> ItemInstance:
	var item := ItemInstance.new()
	item.uid = str(d.get("uid", new_uid()))
	item.base_id = StringName(str(d.get("base", "")))
	item.level = int(d.get("lvl", 1))
	item.rarity = int(d.get("rar", 0)) as Rarity
	item.quantity = int(d.get("qty", 1))
	for a: Dictionary in d.get("aff", []):
		item.add_affix(StringName(str(a["id"])), float(a["value"]))
	return item
