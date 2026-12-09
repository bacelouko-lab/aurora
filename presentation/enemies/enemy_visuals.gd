## Escolhe o visual de um monstro pelo visual_id do EnemyData.
## Sem arte ainda, o monstro continua com a forma provisoria.
class_name EnemyVisuals
extends RefCounted


static func attach(enemy: Enemy) -> void:
	if enemy.data == null:
		return
	var v: Node2D = null
	match enemy.data.visual_id:
		&"enemy.slime_drop":
			v = SlimeVisual.new(enemy)
		&"enemy.mushroom_spitter":
			v = MushroomVisual.new(enemy)
		&"enemy.beetle_drone":
			v = BeetleVisual.new(enemy)
		&"enemy.slime_wolf":
			v = WolfVisual.new(enemy)
		&"enemy.alpha_cub":
			v = CubVisual.new(enemy)
		&"enemy.boss_alpha":
			v = AlphaVisual.new(enemy)
	if v:
		enemy.show_placeholder = false
		enemy.add_child(v)
