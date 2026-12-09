## Troca de cenas e areas. No M3 ganha transicao, spawn por portal e
## carregamento de areas por MapData.
extends Node

const SCENES := {
	&"boot": "res://scenes/boot/boot.tscn",
	&"training_room": "res://scenes/dev/training_room.tscn",
	&"map_01": "res://scenes/maps/map_01.tscn",
	&"map_01_boss": "res://scenes/maps/map_01_boss.tscn",
}

var current_scene_id: StringName = &""


func go_to(scene_id: StringName) -> Error:
	var path: String = SCENES.get(scene_id, "")
	if path.is_empty():
		push_error("[SceneRouter] cena desconhecida: %s" % scene_id)
		return ERR_DOES_NOT_EXIST
	current_scene_id = scene_id
	return get_tree().change_scene_to_file(path)
