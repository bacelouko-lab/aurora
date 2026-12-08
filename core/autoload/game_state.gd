## Estado da sessao atual: slot carregado, personagem ativo, mapas liberados.
## No M2 o personagem passa a ser um CharacterData serializavel.
extends Node

var current_slot: int = -1
var current_character: Dictionary = {}
var unlocked_maps: Array[StringName] = [&"map.01"]


func is_map_unlocked(map_id: StringName) -> bool:
	return map_id in unlocked_maps


func unlock_map(map_id: StringName) -> void:
	if map_id in unlocked_maps:
		return
	unlocked_maps.append(map_id)
	EventBus.map_unlocked.emit(map_id)


func reset() -> void:
	current_slot = -1
	current_character = {}
	unlocked_maps = [&"map.01"]
