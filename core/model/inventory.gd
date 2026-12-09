## Inventario: lista de espacos com itens. Consumiveis empilham.
## Dado puro; quem decide regras de uso sao os servicos.
class_name Inventory
extends RefCounted

signal changed

var capacity: int
var slots: Array[ItemInstance] = []


func _init(p_capacity: int = 40) -> void:
	capacity = p_capacity
	slots.resize(capacity)


func free_slots() -> int:
	var n := 0
	for s in slots:
		if s == null:
			n += 1
	return n


## Adiciona o item, empilhando se possivel. [param max_stack] vem do ItemData.
## Retorna false se nao coube (nada muda).
func add(item: ItemInstance, max_stack: int = 1) -> bool:
	if max_stack > 1:
		var remaining := item.quantity
		var plan: Array[Vector2i] = []   # (indice, quantidade a somar)
		for i in capacity:
			var s := slots[i]
			if s and s.base_id == item.base_id and s.quantity < max_stack and remaining > 0:
				var take := mini(max_stack - s.quantity, remaining)
				plan.append(Vector2i(i, take))
				remaining -= take
		var empties_needed := ceili(float(remaining) / max_stack)
		if empties_needed > free_slots():
			return false
		for p in plan:
			slots[p.x].quantity += p.y
		while remaining > 0:
			var part := ItemInstance.create(item.base_id, item.level, item.rarity)
			part.quantity = mini(max_stack, remaining)
			remaining -= part.quantity
			slots[_first_empty()] = part
		changed.emit()
		return true
	var idx := _first_empty()
	if idx < 0:
		return false
	slots[idx] = item
	changed.emit()
	return true


func remove_at(index: int) -> ItemInstance:
	var item := slots[index]
	slots[index] = null
	if item:
		changed.emit()
	return item


## Consome [param amount] unidades do primeiro item com esse ID. Retorna se conseguiu.
func consume(base_id: StringName, amount: int = 1) -> bool:
	for i in capacity:
		var s := slots[i]
		if s and s.base_id == base_id and s.quantity >= amount:
			s.quantity -= amount
			if s.quantity <= 0:
				slots[i] = null
			changed.emit()
			return true
	return false


func count(base_id: StringName) -> int:
	var n := 0
	for s in slots:
		if s and s.base_id == base_id:
			n += s.quantity
	return n


func index_of(uid: String) -> int:
	for i in capacity:
		if slots[i] and slots[i].uid == uid:
			return i
	return -1


func _first_empty() -> int:
	for i in capacity:
		if slots[i] == null:
			return i
	return -1


func to_array() -> Array:
	var out: Array = []
	for s in slots:
		out.append(s.to_dict() if s else null)
	return out


static func from_array(data: Array, p_capacity: int = 40) -> Inventory:
	var inv := Inventory.new(maxi(p_capacity, data.size()))
	for i in data.size():
		if data[i] is Dictionary:
			inv.slots[i] = ItemInstance.from_dict(data[i])
	return inv
