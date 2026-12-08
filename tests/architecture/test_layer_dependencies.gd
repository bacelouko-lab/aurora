## Garante a regra de ouro da arquitetura: core/ nao depende de gameplay/
## nem de presentation/. E isso que permite rodar core/ no servidor no futuro.
extends GutTest

const FORBIDDEN := ["res://gameplay", "res://presentation"]


func _gd_files(root: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var dir := DirAccess.open(root)
	if dir == null:
		return out
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var path := root.path_join(entry)
		if dir.current_is_dir():
			out.append_array(_gd_files(path))
		elif entry.ends_with(".gd"):
			out.append(path)
		entry = dir.get_next()
	return out


func test_core_does_not_reference_gameplay_or_presentation() -> void:
	var offenders: PackedStringArray = []
	for path in _gd_files("res://core"):
		var text := FileAccess.get_file_as_string(path)
		for bad: String in FORBIDDEN:
			if text.contains(bad):
				offenders.append("%s -> %s" % [path, bad])
	assert_eq(offenders.size(), 0, "dependencias proibidas: %s" % [offenders])
