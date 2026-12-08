## Carrega e indexa todas as definicoes de data/ por ID no boot.
## Outros sistemas pedem definicoes por ID, nunca por caminho de arquivo.
extends Node

var _by_id: Dictionary = {}
var load_errors: PackedStringArray = []


func _ready() -> void:
	reload()


func reload() -> void:
	var result := DataScanner.scan()
	_by_id = result.by_id
	load_errors = result.errors
	for err in load_errors:
		push_error("[DataRegistry] " + err)
	EventBus.data_loaded.emit(_by_id.size())


func has(id: StringName) -> bool:
	return _by_id.has(id)


func get_data(id: StringName) -> GameData:
	return _by_id.get(id) as GameData


func get_item(id: StringName) -> ItemData:
	return _by_id.get(id) as ItemData


func count() -> int:
	return _by_id.size()


## Todas as definicoes de um tipo, ex.: all_of(ItemData).
func all_of(type: Script) -> Array[GameData]:
	var out: Array[GameData] = []
	for data: GameData in _by_id.values():
		if is_instance_of(data, type):
			out.append(data)
	return out
