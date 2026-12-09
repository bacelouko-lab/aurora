## O Mapa 1 carrega com o jogador, as Gotinhas com arte e o portal de volta.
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


func test_map_loads_with_slimes_and_portal() -> void:
	var map: Node2D = (load("res://scenes/maps/map_01.tscn") as PackedScene).instantiate()
	add_child_autofree(map)
	await wait_physics_frames(30)
	assert_false(GameState.in_town, "mapa e instancia: reset bloqueado")
	assert_not_null(map.get(&"player"))
	var slimes := 0
	var with_art := 0
	for child in map.get_children():
		if child is Enemy:
			slimes += 1
			if child.get_children().any(func(n: Node) -> bool: return n is SlimeVisual):
				with_art += 1
	assert_eq(slimes, 9)
	assert_eq(with_art, slimes)
	assert_eq(get_tree().get_nodes_in_group(&"portal").size(), 1)
	var player: Player = map.get(&"player")
	assert_true(player.is_on_floor(), "jogador em pe no chao do mapa")
