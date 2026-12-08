## Primeira cena. Os autoloads ja carregaram os dados; aqui decidimos para onde ir.
## Enquanto nao existem menus (M3), vai direto para a sala de testes.
extends Node


func _ready() -> void:
	print("[Boot] Aurora %s | %d definicoes de dados" % [ProjectSettings.get_setting("application/config/version"), DataRegistry.count()])
	if not DataRegistry.load_errors.is_empty():
		push_warning("[Boot] dados com %d erro(s); veja o log" % DataRegistry.load_errors.size())
	SceneRouter.go_to.call_deferred(&"training_room")
