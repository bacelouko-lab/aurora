## Salva e carrega personagens em JSON (Arquitetura, secao 6).
## Um arquivo por slot, com versao do esquema, hash de integridade e backup .bak.
class_name SaveService
extends RefCounted

const SCHEMA_VERSION := 1
const SLOT_COUNT := 3

enum LoadStatus { OK, EMPTY, CORRUPT, RESTORED_BACKUP }

var root: String


func _init(p_root: String = "user://saves") -> void:
	root = p_root
	DirAccess.make_dir_recursive_absolute(root)


func slot_path(slot: int) -> String:
	return root.path_join("slot_%d.json" % slot)


func has_save(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))


func save(slot: int, c: CharacterData) -> Error:
	var payload := c.to_dict()
	# O hash usa a ida e volta pelo JSON, para ver os mesmos tipos que o carregamento ve.
	var round_trip: Dictionary = JSON.parse_string(JSON.stringify(payload))
	var doc := {
		"schema_version": SCHEMA_VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"hash": _hash(round_trip),
		"character": payload,
	}
	var path := slot_path(slot)
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path + ".bak")
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(doc, "\t"))
	f.close()
	return DirAccess.rename_absolute(tmp, path)


## Carrega o slot. Se o arquivo estiver corrompido, tenta o backup.
func load_slot(slot: int) -> Dictionary:
	var path := slot_path(slot)
	if not FileAccess.file_exists(path):
		return {"status": LoadStatus.EMPTY, "character": null}
	var c := _read(path)
	if c:
		return {"status": LoadStatus.OK, "character": c}
	var bak := _read(path + ".bak")
	if bak:
		push_warning("[SaveService] slot %d corrompido, usando backup" % slot)
		return {"status": LoadStatus.RESTORED_BACKUP, "character": bak}
	return {"status": LoadStatus.CORRUPT, "character": null}


func delete_slot(slot: int) -> void:
	for suffix: String in ["", ".bak"]:
		var p := slot_path(slot) + suffix
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


## Resumo para a tela de selecao: nome, nivel, classe (sem carregar tudo).
func summary(slot: int) -> Dictionary:
	var res := load_slot(slot)
	var c: CharacterData = res["character"]
	if c == null:
		return {}
	return {"name": c.name, "level": c.level, "class_id": c.class_id}


func _read(path: String) -> CharacterData:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return null
	var json := JSON.new()
	if json.parse(text) != OK:
		return null
	var parsed: Variant = json.data
	if not parsed is Dictionary:
		return null
	var doc: Dictionary = migrate(parsed)
	var payload: Variant = doc.get("character")
	if not payload is Dictionary:
		return null
	if str(doc.get("hash", "")) != _hash(payload):
		return null
	return CharacterData.from_dict(payload)


## Atualiza saves antigos para o esquema atual, uma versao por vez.
static func migrate(doc: Dictionary) -> Dictionary:
	var v := int(doc.get("schema_version", 1))
	# Exemplo para o futuro:
	# if v == 1: doc = _v1_to_v2(doc); v = 2
	doc["schema_version"] = v
	return doc


## Hash do conteudo; detecta arquivo truncado ou editado a mao.
static func _hash(payload: Dictionary) -> String:
	return JSON.stringify(payload, "", true).sha256_text()
