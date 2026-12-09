## Monstros novos do Mapa 1: fabrica escolhe a classe certa, o Cogumelo
## atira um esporo, o Besouro paira e o Alfa muda de fase e invoca lobinhos.
extends GutTest

var _room: Node2D


func before_each() -> void:
	_room = Node2D.new()
	add_child_autofree(_room)
	var geo := LevelGeometry.new()
	geo.solids = [Rect2(-2000, 0, 6000, 200)]
	_room.add_child(geo)


func _player_at(pos: Vector2) -> Player:
	var p := Player.new()
	p.position = pos
	_room.add_child(p)
	return p


func test_factory_picks_class_by_behavior() -> void:
	assert_true(EnemyFactory.create(&"enemy.mushroom_spitter") is RangedEnemy)
	assert_true(EnemyFactory.create(&"enemy.beetle_drone") is FlyingEnemy)
	assert_true(EnemyFactory.create(&"enemy.boss_alpha") is BossAlpha)
	var wolf := EnemyFactory.create(&"enemy.slime_wolf")
	assert_false(wolf is RangedEnemy or wolf is FlyingEnemy or wolf is BossAlpha)
	for e: Enemy in [EnemyFactory.create(&"enemy.mushroom_spitter"), EnemyFactory.create(&"enemy.beetle_drone"), EnemyFactory.create(&"enemy.boss_alpha"), wolf]:
		e.free()


func test_mushroom_spits_a_projectile() -> void:
	_player_at(Vector2(400, 0))
	var m := EnemyFactory.create(&"enemy.mushroom_spitter")
	m.position = Vector2(0, 0)
	_room.add_child(m)
	var seen := []
	var on_spawn := func(p: Node2D) -> void: seen.append(p)
	EventBus.projectile_spawned.connect(on_spawn)
	await wait_physics_frames(120)
	EventBus.projectile_spawned.disconnect(on_spawn)
	assert_gt(seen.size(), 0, "cuspiu pelo menos um esporo")


func test_beetle_hovers_above_ground() -> void:
	var b := EnemyFactory.create(&"enemy.beetle_drone")
	b.position = Vector2(0, 0)
	_room.add_child(b)
	await wait_physics_frames(60)
	assert_lt(b.position.y, -100.0, "continua no ar")


func test_alpha_enters_phase_two_and_summons() -> void:
	_player_at(Vector2(300, 0))
	var boss := EnemyFactory.create(&"enemy.boss_alpha") as BossAlpha
	boss.position = Vector2(0, 0)
	_room.add_child(boss)
	var summons := []
	boss.summon_requested.connect(func(id: StringName, _at: Vector2) -> void: summons.append(id))
	await wait_physics_frames(2)
	var info := HitInfo.new()
	info.attack = DataRegistry.get_data(&"attack.sword_ground_1") as AttackData
	info.direction = 1.0
	info.damage = int(boss.data.max_hp * 0.55)
	boss.on_hit(info)
	assert_eq(boss.phase, 2)
	await wait_physics_frames(200)
	assert_eq(summons.size(), boss.data.summon_count)
	assert_eq(summons[0], &"enemy.alpha_cub")
