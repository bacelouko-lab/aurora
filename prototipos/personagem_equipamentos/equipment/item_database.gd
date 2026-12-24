## Carrega todos os itens da pasta de dados. Colocar um .tres novo na pasta ja
## basta para ele aparecer no inventario.
class_name ItemDatabase
extends RefCounted

const FOLDER := "res://equipment/items"

static var _items: Dictionary[StringName, EquipmentItem] = {}


static func all() -> Array[EquipmentItem]:
	if _items.is_empty():
		_load_folder()
	return _items.values()


static func get_item(id: StringName) -> EquipmentItem:
	all()
	return _items.get(id)


static func by_slot(slot: EquipmentItem.Slot) -> Array[EquipmentItem]:
	return all().filter(func(item: EquipmentItem) -> bool: return item.slot == slot)


static func _load_folder() -> void:
	var files := Array(DirAccess.get_files_at(FOLDER))
	files.sort()
	for file: String in files:
		var clean := file.trim_suffix(".remap")
		if clean.get_extension() != "tres":
			continue
		var item := load(FOLDER.path_join(clean)) as EquipmentItem
		if item == null or item.id.is_empty():
			push_error("Item invalido: %s" % clean)
			continue
		if _items.has(item.id):
			push_error("ID repetido: %s" % item.id)
		_items[item.id] = item
