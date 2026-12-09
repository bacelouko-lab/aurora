## Toca do Alfa: clareira queimada no fim do Mapa 1, arena do chefe. Usa a
## montagem do Mapa 1 com o cenario escurecido e alaranjado. Quando o Alfa
## cai, aparece o aviso de vitoria; o portal leva de volta aos campos.
extends Map01

const ARENA_WIDTH := 2400.0
const BOSS_POS := Vector2(1750, 900)
const ARENA_HELP := "Toca do Alfa: o Alfa Flamejante. Com metade da vida ele invoca lobinhos\ne as chamas ficam laranja. Fuja da onda de fogo pulando. Portal a esquerda volta (Y)."


func _layout() -> void:
	width = ARENA_WIDTH
	wood = [Vector2(520, 700), Vector2(1700, 640)]
	mushrooms = []
	decor = [["pedra", 300.0], ["tufo_grama", 900.0], ["pedra", 1400.0], ["tufo_grama", 2100.0]]
	bg_tint = Color(0.85, 0.62, 0.55)
	ground_tint = Color(0.82, 0.66, 0.55)


func _populate() -> void:
	var boss := session.spawn_once(&"enemy.boss_alpha", BOSS_POS)
	boss.died.connect(_on_boss_died)
	_add_portal(&"map_01", "Campos de Aurora", 110.0)
	add_child(PlaySession.help_label(ARENA_HELP))
	EventBus.area_entered.emit(&"map.01", &"boss")


func _on_boss_died(_boss: Enemy) -> void:
	EventBus.toast.emit("Alfa Flamejante derrotado!", Color(1, 0.8, 0.3))
	EventBus.camera_shake.emit(14.0, 40)
