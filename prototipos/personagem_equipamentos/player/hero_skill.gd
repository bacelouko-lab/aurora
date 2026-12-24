## Dados de uma habilidade ativa. Numeros aqui; as poses ficam em
## AttackLibrary, com o mesmo [member move_id].
class_name HeroSkill
extends Resource

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var move_id: StringName
@export var action: StringName
@export var key_hint := ""
@export var energy_cost := 10.0
@export var cooldown := 3.0
@export var damage := 1.0
@export var knockback := Vector2(180, -120)
@export var hit_stop := 0.083
@export var shake := 6.0
## Velocidade do avanco durante a janela de acerto.
@export var lunge := 0.0
## Impulso para cima do proprio heroi.
@export var hop := 0.0
@export var min_reach := 90.0
@export var glow := Color(1, 0.89, 0.48, 1)

var _move: AttackMove


func move() -> AttackMove:
	if _move == null:
		_move = AttackLibrary.skill(move_id)
		_move.damage = damage
		_move.knockback = knockback
		_move.hit_stop = hit_stop
		_move.shake = shake
		_move.min_reach = min_reach
	return _move
