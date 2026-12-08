## Validador de dados. Uso:
##   godot --headless --script res://tools/validate_data.gd
## Sai com codigo 1 se houver IDs vazios, duplicados ou definicoes invalidas.
extends SceneTree


func _initialize() -> void:
	var result := DataScanner.scan()
	for err in result.errors:
		printerr("ERRO: " + err)
	print("Validador: %d definicoes, %d erros" % [result.by_id.size(), result.errors.size()])
	quit(1 if result.errors.size() > 0 else 0)
