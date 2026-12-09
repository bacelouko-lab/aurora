## Area que recebe golpes. Confere invencibilidade, calcula o dano com os
## atributos do atacante e do dono, e repassa o golpe ao dono.
## O dono precisa ter: get_combat_stats() e on_hit(info) -> bool.
class_name HurtboxComponent
extends Area2D

signal hit_received(info: HitInfo)

var owner_actor: Node2D
var invulnerable_frames: int = 0
var _rng := SeededRng.new()


func setup(actor: Node2D, size: Vector2, offset: Vector2) -> void:
	owner_actor = actor
	monitoring = false
	monitorable = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = offset
	add_child(shape)


func _physics_process(_delta: float) -> void:
	if invulnerable_frames > 0:
		invulnerable_frames -= 1


func is_invulnerable() -> bool:
	return invulnerable_frames > 0


## Retorna true se o golpe foi aceito (conta como acerto).
func receive_hit(info: HitInfo) -> bool:
	if is_invulnerable() or owner_actor == null:
		return false
	var atk: DerivedStats = info.attacker.call(&"get_combat_stats")
	var def: DerivedStats = owner_actor.call(&"get_combat_stats")
	var result := DamageFormula.compute(atk, def, info.attack, _rng, info.multiplier)
	if result.is_miss:
		EventBus.attack_missed.emit(info.attacker, owner_actor)
		return false
	info.damage = result.amount
	info.is_crit = result.is_crit
	var accepted: bool = owner_actor.call(&"on_hit", info)
	if accepted:
		hit_received.emit(info)
		EventBus.damage_dealt.emit(info.attacker, owner_actor, info.damage, info.is_crit)
		EventBus.hit_landed.emit(info.attacker, owner_actor, info.attack)
	return accepted
