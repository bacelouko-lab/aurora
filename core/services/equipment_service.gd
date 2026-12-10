## Equipar, desequipar e usar consumiveis. Valida nivel, classe e espaco.
class_name EquipmentService
extends RefCounted

enum Result { OK, NO_ITEM, NOT_EQUIPPABLE, LEVEL_TOO_LOW, WRONG_CLASS, INVENTORY_FULL }

var lookup: Callable


func _init(p_lookup: Callable) -> void:
	lookup = p_lookup


func check(c: CharacterData, item: ItemInstance) -> Result:
	if item == null:
		return Result.NO_ITEM
	var def: ItemData = lookup.call(item.base_id) as ItemData
	if def == null or def.is_consumable():
		return Result.NOT_EQUIPPABLE
	if c.level < def.level:
		return Result.LEVEL_TOO_LOW
	if not def.allowed_classes.is_empty() and not _class_allowed(c.class_id, def.allowed_classes):
		return Result.WRONG_CLASS
	return Result.OK


## Equipa o item do espaco [param inv_index] do inventario. O item que estava
## equipado volta para o mesmo espaco. Aneis vao para o primeiro slot livre.
func equip_from_inventory(c: CharacterData, inv_index: int) -> Result:
	var item := c.inventory.slots[inv_index]
	var res := check(c, item)
	if res != Result.OK:
		return res
	var def: ItemData = lookup.call(item.base_id) as ItemData
	var target := _target_slot(c, def.slot)
	c.inventory.slots[inv_index] = null
	var old := c.equipment.put(target, item)
	c.inventory.slots[inv_index] = old
	c.inventory.changed.emit()
	return Result.OK


func unequip(c: CharacterData, slot: Equipment.Slot) -> Result:
	var item := c.equipment.get_item(slot)
	if item == null:
		return Result.NO_ITEM
	if c.inventory.free_slots() == 0:
		return Result.INVENTORY_FULL
	c.equipment.take(slot)
	c.inventory.add(item)
	return Result.OK


## Liga ou desliga um item pelo ID base: se esta equipado, volta para o
## inventario; se esta no inventario, e equipado. Usado na sala de prova.
func toggle_by_base_id(c: CharacterData, base_id: StringName) -> Result:
	for slot: int in Equipment.Slot.size():
		var it := c.equipment.get_item(slot as Equipment.Slot)
		if it != null and it.base_id == base_id:
			return unequip(c, slot as Equipment.Slot)
	for i: int in c.inventory.slots.size():
		var it := c.inventory.slots[i]
		if it != null and it.base_id == base_id:
			return equip_from_inventory(c, i)
	return Result.NO_ITEM


func _target_slot(c: CharacterData, item_slot: ItemData.Slot) -> Equipment.Slot:
	var options := Equipment.slots_for(item_slot)
	for s in options:
		if c.equipment.get_item(s) == null:
			return s
	return options[0]


## A classe vale se ela ou alguma anterior estiver na lista.
func _class_allowed(class_id: StringName, allowed: Array[StringName]) -> bool:
	var current := class_id
	var guard := 0
	while current != &"" and guard < 8:
		if current in allowed:
			return true
		var cls: ClassData = lookup.call(current) as ClassData
		current = cls.previous_class if cls else &""
		guard += 1
	return false


## Consome a primeira pocao de HP (ou MP) do inventario e devolve a definicao,
## ou null se nao houver. Quem cura e o jogador, com os ratios do ItemData.
func take_potion(c: CharacterData, hp: bool) -> ItemData:
	for s in c.inventory.slots:
		if s == null:
			continue
		var def: ItemData = lookup.call(s.base_id) as ItemData
		if def == null or not def.is_consumable():
			continue
		if (hp and def.heal_hp_ratio > 0.0) or (not hp and def.heal_mp_ratio > 0.0):
			c.inventory.consume(s.base_id)
			return def
	return null
