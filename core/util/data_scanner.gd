## Varre pastas de dados e indexa definicoes (GameData) por ID.
## Usado pelo DataRegistry no jogo e pelo validador em tools/.
## Nao depende de nos nem de autoloads.
class_name DataScanner
extends RefCounted

const DATA_ROOT := "res://data"


## Resultado de uma varredura.
class ScanResult:
	extends RefCounted
	var by_id: Dictionary = {}          # StringName -> GameData
	var errors: PackedStringArray = []


## Lista recursivamente os caminhos de .tres em [param root].
## Em builds exportadas os arquivos aparecem como ".tres.remap"; o sufixo e removido.
static func list_resource_paths(root: String = DATA_ROOT) -> PackedStringArray:
	var out: PackedStringArray = []
	var dir := DirAccess.open(root)
	if dir == null:
		return out
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var path := root.path_join(entry)
		if dir.current_is_dir():
			if not entry.begins_with("."):
				out.append_array(list_resource_paths(path))
		else:
			var clean := path.trim_suffix(".remap")
			if clean.ends_with(".tres") or clean.ends_with(".res"):
				out.append(clean)
		entry = dir.get_next()
	dir.list_dir_end()
	out.sort()
	return out


## Carrega e indexa todas as definicoes. IDs vazios, duplicados e erros de
## validacao de cada definicao entram em [member ScanResult.errors].
static func scan(root: String = DATA_ROOT) -> ScanResult:
	var result := ScanResult.new()
	for path in list_resource_paths(root):
		var res := load(path)
		if not res is GameData:
			continue
		var data := res as GameData
		if data.id == &"":
			result.errors.append("%s: id vazio" % path)
			continue
		if result.by_id.has(data.id):
			var other := (result.by_id[data.id] as GameData).resource_path
			result.errors.append("%s: id '%s' duplicado (ja usado em %s)" % [path, data.id, other])
			continue
		for err in data.validate():
			result.errors.append("%s: %s" % [path, err])
		result.by_id[data.id] = data
	return result
