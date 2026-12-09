## Cria o monstro certo para cada EnemyData (pelo comportamento).
class_name EnemyFactory
extends RefCounted


static func create(enemy_id: StringName) -> Enemy:
	var d := DataRegistry.get_data(enemy_id) as EnemyData
	var e: Enemy
	match d.behavior if d else EnemyData.Behavior.PATROL_CHASE:
		EnemyData.Behavior.RANGED:
			e = RangedEnemy.new()
		EnemyData.Behavior.FLYER:
			e = FlyingEnemy.new()
		EnemyData.Behavior.BOSS:
			e = BossAlpha.new()
		_:
			e = Enemy.new()
	e.data_id = enemy_id
	return e
