## Escolhe o visual de um monstro pelo visual_id do EnemyData.
## Sem arte ainda, o monstro continua com a forma provisoria.
class_name EnemyVisuals
extends RefCounted


static func attach(enemy: Enemy) -> void:
	if enemy.data == null:
		return
	match enemy.data.visual_id:
		&"enemy.slime_drop":
			enemy.show_placeholder = false
			enemy.add_child(SlimeVisual.new(enemy))
