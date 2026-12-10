## Validador de dados. Uso:
##   godot --headless --script res://tools/validate_data.gd
## Sai com codigo 1 se houver IDs vazios, duplicados, definicoes invalidas ou
## referencias para IDs que nao existem (loot, skills, classes, monstros).
extends SceneTree


func _initialize() -> void:
	var result := DataScanner.scan()
	var errors: PackedStringArray = result.errors.duplicate()
	errors.append_array(check_references(result.by_id))
	for err in errors:
		printerr("ERRO: " + err)
	print("Validador: %d definicoes, %d erros" % [result.by_id.size(), errors.size()])
	quit(1 if errors.size() > 0 else 0)


static func check_references(by_id: Dictionary) -> PackedStringArray:
	var errors: PackedStringArray = []
	for data: GameData in by_id.values():
		for ref in _refs_of(data):
			if ref != &"" and not by_id.has(ref):
				errors.append("%s aponta para '%s', que nao existe" % [data.id, ref])
	return errors


static func _refs_of(data: GameData) -> Array[StringName]:
	var refs: Array[StringName] = []
	if data is LootTableData:
		refs.append_array((data as LootTableData).item_ids)
	elif data is EnemyData:
		refs.append((data as EnemyData).attack_id)
		refs.append((data as EnemyData).loot_table_id)
		refs.append_array((data as EnemyData).skill_attack_ids)
		refs.append((data as EnemyData).summon_id)
	elif data is SkillData:
		refs.append((data as SkillData).attack_id)
	elif data is CharacterModelData:
		refs.append_array((data as CharacterModelData).attack_ids())
	elif data is ItemData:
		refs.append((data as ItemData).model_id)
	elif data is ClassData:
		refs.append_array((data as ClassData).skills)
		refs.append((data as ClassData).previous_class)
	return refs
