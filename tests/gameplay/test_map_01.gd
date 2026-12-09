## O Mapa 1 carrega com o jogador, os monstros com arte e os dois portais;
## a Toca do Alfa carrega com o chefe.
extends GutTest

var _saved_persistence: bool


func before_each() -> void:
	_saved_persistence = GameState.persistence_enabled
	GameState.persistence_enabled = false
	GameState.set_character(GameState.create_default_character())


func after_each() -> void:
	GameState.persistence_enabled = _saved_persistence
	GameState.reset()
	GameState.in_town = true


func test_map_loads_with_monsters_and_portals() -> void:
	var map: Node2D = (load("res://scenes/maps/map_01.tscn") as PackedScene).instantiate()
	add_child_autofree(map)
	await wait_physics_frames(30)
	assert_false(GameState.in_town, "mapa e instancia: reset bloqueado")
	assert_not_null(map.get(&"player"))
	var enemies := 0
	var with_art := 0
	for child in map.get_children():
		if child is Enemy:
			enemies += 1
			if child.get_children().any(func(n: Node) -> bool: return n is SlimeVisual or n is PartMonsterVisual):
				with_art += 1
	assert_eq(enemies, Map01.FIELD_ENEMIES.size())
	assert_eq(with_art, enemies)
	assert_eq(get_tree().get_nodes_in_group(&"portal").size(), 2)
	var player: Player = map.get(&"player")
	assert_true(player.is_on_floor(), "jogador em pe no chao do mapa")


func test_boss_room_has_boss_with_art() -> void:
	var map: Node2D = (load("res://scenes/maps/map_01_boss.tscn") as PackedScene).instantiate()
	add_child_autofree(map)
	await wait_physics_frames(20)
	var bosses := map.get_children().filter(func(n: Node) -> bool: return n is BossAlpha)
	assert_eq(bosses.size(), 1)
	var boss: BossAlpha = bosses[0]
	assert_true(boss.get_children().any(func(n: Node) -> bool: return n is AlphaVisual))
	assert_eq(boss.phase, 1)
