## Equipa e desequipa. Liga cada item as camadas do corpo e ao ponto de
## encaixe do slot. Nunca toca no animador: por isso a troca pode acontecer em
## qualquer quadro sem reiniciar o movimento.
class_name EquipmentManager
extends Node

signal equipment_changed(slot: EquipmentItem.Slot, item: EquipmentItem)

var _rig: CharacterRig
var _equipped: Dictionary[int, EquipmentItem] = {}
var _visuals: Dictionary[int, EquipmentVisual] = {}
var _nodes: Dictionary[int, Array] = {}


func bind(rig: CharacterRig) -> void:
	_rig = rig


func equip(item: EquipmentItem) -> void:
	if item == null or _equipped.get(item.slot) == item:
		return
	_detach(item.slot)
	_equipped[item.slot] = item
	_attach(item)
	_after_change(item.slot)


func unequip(slot: EquipmentItem.Slot) -> void:
	if not _equipped.has(slot):
		return
	_detach(slot)
	_equipped.erase(slot)
	_after_change(slot)


func get_equipped(slot: EquipmentItem.Slot) -> EquipmentItem:
	return _equipped.get(slot)


## Proximo item do slot; depois do ultimo volta para "sem item".
func cycle(slot: EquipmentItem.Slot, allow_empty: bool = true) -> void:
	var options := ItemDatabase.by_slot(slot)
	var index := options.find(get_equipped(slot)) + 1
	if index < options.size():
		equip(options[index])
	elif allow_empty:
		unequip(slot)
	elif not options.is_empty():
		equip(options[0])


func copy_from(other: EquipmentManager) -> void:
	for slot: int in EquipmentItem.Slot.values():
		var item := other.get_equipped(slot)
		if item == null:
			unequip(slot)
		else:
			equip(item)


func total(stat: StringName) -> float:
	var sum := 0.0
	for item: EquipmentItem in _equipped.values():
		sum += float(item.get(stat))
	return sum


func tick(delta: float, motion: RigMotion) -> void:
	for visual: EquipmentVisual in _visuals.values():
		visual.tick(delta, motion, _rig.joints)
	refresh()


## Encaixa as pecas nos sockets do quadro atual.
func refresh() -> void:
	for slot: int in _nodes:
		var xf := socket_transform(slot) * _equipped[slot].attachment()
		if _visuals[slot].uses_rig_space():
			xf = Transform2D.IDENTITY
		for node: RigLayer in _nodes[slot]:
			node.transform = xf
			node.queue_redraw()


func socket_transform(slot: EquipmentItem.Slot) -> Transform2D:
	match slot:
		EquipmentItem.Slot.WEAPON:
			return _rig.socket_hand.transform
		EquipmentItem.Slot.HEAD:
			return _rig.socket_head.transform
	return _rig.socket_back.transform


func _attach(item: EquipmentItem) -> void:
	var visual := item.create_visual()
	var nodes: Array[RigLayer] = []
	for layer_name: StringName in visual.layers():
		var node := RigLayer.new().setup(String(item.id).validate_node_name(),
				func(ci: CanvasItem) -> void: visual.paint(ci, layer_name))
		_rig.layer(layer_name).add_child(node)
		nodes.append(node)
	_visuals[item.slot] = visual
	_nodes[item.slot] = nodes
	visual.tick(0.0, RigMotion.new(), _rig.joints)


func _detach(slot: EquipmentItem.Slot) -> void:
	for node: RigLayer in _nodes.get(slot, []):
		node.get_parent().remove_child(node)
		node.queue_free()
	_nodes.erase(slot)
	_visuals.erase(slot)


func _after_change(slot: EquipmentItem.Slot) -> void:
	if slot == EquipmentItem.Slot.HEAD:
		var item := get_equipped(slot)
		_rig.hair_style = item.hair_style if item else HairPart.Style.FULL
		_rig.layer(&"HairFront").queue_redraw()
		_rig.layer(&"HairBack").queue_redraw()
	refresh()
	equipment_changed.emit(slot, get_equipped(slot))
