## Integracao do M2: personagem salvo -> jogador, EXP por abate, ouro, pocoes,
## morte e o visual reagindo ao equipamento.
extends GutTest

var _root: Node2D
var _player: Player
var _saved_persistence: bool


func before_each() -> void:
	_saved_persistence = GameState.persistence_enabled
	GameState.persistence_enabled = false
	GameState.set_character(GameState.create_default_character())
	_root = Node2D.new()
	add_child_autofree(_root)
	var geo := LevelGeometry.new()
	geo.solids = [Rect2(-1000, 0, 4000, 200)]
	_root.add_child(geo)
	_player = Player.new()
	_player.position = Vector2(0, -2)
	_root.add_child(_player)
	_player.add_child(CharacterLink.new(_player))


func after_each() -> void:
	GameState.persistence_enabled = _saved_persistence
	GameState.reset()


func test_player_uses_character_stats_and_skills() -> void:
	await wait_physics_frames(2)
	assert_almost_eq(_player.hp.maximum, GameState.derived.max_hp, 0.01)
	assert_eq(_player.loadout[0], &"skill.rising_slash")
	assert_eq(_player.skill_level(&"skill.rising_slash"), 1)
	assert_eq(_player.skill_level(&"skill.charge"), 0, "investida libera no nivel 3")


func test_kill_grants_exp() -> void:
	var rewards := RewardSpawner.new()
	_root.add_child(rewards)
	var slime := Enemy.new()
	slime.data_id = &"enemy.test_slime"
	slime.position = Vector2(300, -2)
	_root.add_child(slime)
	EventBus.actor_died.emit(slime)
	assert_eq(GameState.character.exp, slime.data.exp)


func test_level_up_unlocks_skill_and_points() -> void:
	GameState.grant_exp(100 + 300, 3, &"test")
	var c := GameState.character
	assert_eq(c.level, 3)
	assert_eq(c.unspent_stat_points, 10)
	assert_eq(c.skill_level(&"skill.charge"), 1)


func test_gold_pickup_goes_through_economy() -> void:
	var rewards := RewardSpawner.new()
	_root.add_child(rewards)
	var drop := LootDrop.make_gold(15, Vector2.ZERO)
	rewards._on_collected(drop)
	assert_eq(GameState.character.gold, 15)
	assert_eq(GameState.economy.ledger.back()["source"], "pickup.gold")
	drop.free()


func test_potion_heals_and_is_consumed() -> void:
	await wait_physics_frames(2)
	var before := GameState.character.inventory.count(&"item.potion_hp_small")
	_player.hp.damage(_player.hp.maximum * 0.5)
	_player.potion_requested.emit(true)
	assert_eq(GameState.character.inventory.count(&"item.potion_hp_small"), before - 1)
	assert_gt(_player.hp.ratio(), 0.75)


func test_death_respawns_with_full_hp() -> void:
	await wait_physics_frames(2)
	_player.position = Vector2(500, -2)
	_player.set_spawn(Vector2(0, -2))
	_player.hp.damage(99999)
	assert_true(_player.dead)
	await wait_seconds(CharacterLink.RESPAWN_DELAY + 0.2)
	assert_false(_player.dead)
	assert_true(_player.hp.is_full())
	assert_almost_eq(_player.position.x, 0.0, 1.0)


func test_equipping_more_attack_raises_player_attack() -> void:
	await wait_physics_frames(2)
	var before := _player.stats.attack
	var inv_index := GameState.character.inventory.index_of(GameState.character.inventory.slots[0].uid)
	assert_eq(GameState.equipment.equip_from_inventory(GameState.character, inv_index), EquipmentService.Result.OK)
	assert_gt(_player.stats.attack, before, "espada de madeira (8) > adaga (6)")


func test_visual_builds_and_hides_hair_under_hat() -> void:
	var visual := CharacterVisual.new(_player)
	_player.add_child(visual)
	visual.apply_character(GameState.character)
	assert_true(visual._hair_front.visible, "faixa nao esconde cabelo")
	assert_not_null(visual._weapon.texture)
	visual.set_slot_visual(Equipment.Slot.HEAD, &"top.leather_cap", 1)
	assert_false(visual._hair_front.visible)
	assert_true(visual._hair_back.visible)
	visual.apply_appearance(&"f", 3, 2)
	assert_not_null(visual._hair_front.texture)
	await wait_frames(2)
