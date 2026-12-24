## Bolsa do heroi: 20 espacos fixos. Um item esta na bolsa OU no corpo, nunca
## nos dois; toda troca passa por aqui para nada se perder nem se duplicar.
class_name HeroBag
extends Node

signal changed

const CAPACITY := 20

var _cells: Array[EquipmentItem] = []
var _equipment: EquipmentManager


func _init() -> void:
	_cells.resize(CAPACITY)


func bind(equipment: EquipmentManager) -> void:
	_equipment = equipment
	equipment.equipment_changed.connect(func(_slot: EquipmentItem.Slot, _item: EquipmentItem) -> void: changed.emit())


func item_at(index: int) -> EquipmentItem:
	return _cells[index]


func count() -> int:
	return CAPACITY - _cells.count(null)


func is_full() -> bool:
	return _cells.find(null) < 0


func find(item: EquipmentItem) -> int:
	return _cells.find(item)


func owns(item: EquipmentItem) -> bool:
	return item != null and (find(item) >= 0 or _equipment.get_equipped(item.slot) == item)


## Guarda no primeiro espaco livre. Devolve falso com a bolsa cheia.
func add(item: EquipmentItem) -> bool:
	var free := _cells.find(null)
	if item == null or free < 0:
		return false
	_cells[free] = item
	changed.emit()
	return true


## Veste o item do espaco; o que estava no corpo volta para o mesmo espaco.
func equip_from(index: int) -> bool:
	var item := _cells[index]
	if item == null:
		return false
	_cells[index] = _equipment.get_equipped(item.slot)
	_equipment.equip(item)
	return true


func equip_item(item: EquipmentItem) -> bool:
	var index := find(item) if item else -1
	return index >= 0 and equip_from(index)


## Tira do corpo. [param to] escolhe o espaco; se estiver ocupado (ou for
## negativo) usa o primeiro livre. Com a bolsa cheia, nada muda.
func unequip(slot: EquipmentItem.Slot, to: int = -1) -> bool:
	var item := _equipment.get_equipped(slot)
	if item == null:
		return false
	if to < 0 or _cells[to] != null:
		to = _cells.find(null)
	if to < 0:
		return false
	_cells[to] = item
	_equipment.unequip(slot)
	return true


func move(from: int, to: int) -> void:
	var held := _cells[from]
	_cells[from] = _cells[to]
	_cells[to] = held
	changed.emit()


## Proximo item possuido do slot; depois do ultimo, fica sem nada.
func cycle(slot: EquipmentItem.Slot) -> void:
	var options := ItemDatabase.by_slot(slot).filter(owns)
	var next := options.find(_equipment.get_equipped(slot)) + 1
	if next < options.size():
		equip_item(options[next])
	else:
		unequip(slot)


## Agrupa por tipo, na ordem do banco de itens, e junta os espacos livres.
func sort() -> void:
	var order := ItemDatabase.all()
	var held := _cells.filter(func(item: EquipmentItem) -> bool: return item != null)
	held.sort_custom(func(a: EquipmentItem, b: EquipmentItem) -> bool: 
			return a.slot < b.slot or (a.slot == b.slot and order.find(a) < order.find(b)))
	held.resize(CAPACITY)
	_cells.assign(held)
	changed.emit()
