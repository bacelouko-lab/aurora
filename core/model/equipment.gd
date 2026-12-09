## Equipamento do personagem: 9 posicoes (8 tipos de slot, anel em dobro).
## Dado puro; as regras de equipar ficam no EquipmentService.
class_name Equipment
extends RefCounted

signal changed(slot: Slot)

enum Slot { WEAPON, HEAD, BACK, ARMOR, BOOTS, GLOVES, RING_1, RING_2, NECKLACE }

const SLOT_KEYS: Array[StringName] = [&"weapon", &"head", &"back", &"armor", &"boots", &"gloves", &"ring_1", &"ring_2", &"necklace"]

var items: Array[ItemInstance] = []


func _init() -> void:
	items.resize(Slot.size())


func get_item(slot: Slot) -> ItemInstance:
	return items[slot]


## Coloca o item e devolve o que estava no slot (ou null).
func put(slot: Slot, item: ItemInstance) -> ItemInstance:
	var old := items[slot]
	items[slot] = item
	changed.emit(slot)
	return old


func take(slot: Slot) -> ItemInstance:
	return put(slot, null)


func all() -> Array[ItemInstance]:
	var out: Array[ItemInstance] = []
	for it in items:
		if it:
			out.append(it)
	return out


## Slots de equipamento aceitos por um tipo de item.
static func slots_for(item_slot: ItemData.Slot) -> Array[Slot]:
	match item_slot:
		ItemData.Slot.WEAPON: return [Slot.WEAPON]
		ItemData.Slot.HEAD: return [Slot.HEAD]
		ItemData.Slot.BACK: return [Slot.BACK]
		ItemData.Slot.ARMOR: return [Slot.ARMOR]
		ItemData.Slot.BOOTS: return [Slot.BOOTS]
		ItemData.Slot.GLOVES: return [Slot.GLOVES]
		ItemData.Slot.RING: return [Slot.RING_1, Slot.RING_2]
		ItemData.Slot.NECKLACE: return [Slot.NECKLACE]
	return []


func to_dict() -> Dictionary:
	var d := {}
	for i in items.size():
		d[String(SLOT_KEYS[i])] = items[i].to_dict() if items[i] else null
	return d


static func from_dict(d: Dictionary) -> Equipment:
	var e := Equipment.new()
	for i in SLOT_KEYS.size():
		var v: Variant = d.get(String(SLOT_KEYS[i]))
		if v is Dictionary:
			e.items[i] = ItemInstance.from_dict(v)
	return e
