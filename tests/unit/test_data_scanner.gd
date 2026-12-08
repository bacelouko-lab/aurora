extends GutTest


func test_scan_finds_sample_item() -> void:
	var result := DataScanner.scan()
	assert_true(result.by_id.has(&"item.sword_wood"), "item de exemplo deve ser encontrado")


func test_project_data_has_no_errors() -> void:
	var result := DataScanner.scan()
	assert_eq(result.errors.size(), 0, "erros: %s" % [result.errors])


func test_scan_detects_duplicate_ids() -> void:
	var dir := "user://test_data_dup"
	DirAccess.make_dir_recursive_absolute(dir)
	for n: String in ["a", "b"]:
		var item := ItemData.new()
		item.id = &"item.dup"
		item.name_key = "X"
		ResourceSaver.save(item, dir.path_join(n + ".tres"))
	var result := DataScanner.scan(dir)
	assert_eq(result.by_id.size(), 1)
	assert_eq(result.errors.size(), 1)
	assert_string_contains(result.errors[0], "duplicado")
	for n: String in ["a", "b"]:
		DirAccess.remove_absolute(dir.path_join(n + ".tres"))
	DirAccess.remove_absolute(dir)


func test_registry_autoload_loaded_sample() -> void:
	assert_true(DataRegistry.has(&"item.sword_wood"))
	assert_not_null(DataRegistry.get_item(&"item.sword_wood"))
