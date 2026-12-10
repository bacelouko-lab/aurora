## Jogador da cena de prova 3D: anda no plano X/Y (eixo Z travado), cai com
## gravidade e faz o ataque 1. Le so InputCommand, como o jogador 2D.
class_name Player3D
extends CharacterBody3D

const A := InputCommand.Action

@export var move_speed: float = 4.0
@export var gravity: float = 25.0

var visual: CharacterModel3D
var facing: float = 1.0
var _input := PlayerInput.new()
var _attacking := false


func _init() -> void:
	axis_lock_linear_z = true
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.5
	shape.shape = capsule
	shape.position.y = 0.75
	add_child(shape)


func setup(body: CharacterModelData, lookup: Callable) -> void:
	visual = CharacterModel3D.new()
	visual.name = "Visual"
	add_child(visual)
	visual.setup(body, lookup)
	visual.attack_finished.connect(func() -> void: _attacking = false)
	CommandBus.command_submitted.connect(_on_command)


func _physics_process(_delta: float) -> void:
	CommandBus.submit(0, _input.build())


func _on_command(player_id: int, cmd: InputCommand) -> void:
	if player_id != 0:
		return
	step(cmd, get_physics_process_delta_time())


## Um quadro de simulacao a partir do comando (separado para testar e, no
## futuro, rodar no servidor).
func step(cmd: InputCommand, delta: float) -> void:
	if cmd.has(A.ATTACK) and not _attacking and is_on_floor():
		_attacking = true
		visual.play_attack()
	var move := 0.0 if _attacking else cmd.move_x
	velocity.x = move * move_speed
	velocity.y = 0.0 if is_on_floor() else velocity.y - gravity * delta
	velocity.z = 0.0
	move_and_slide()
	if move != 0.0:
		facing = signf(move)
	visual.set_facing(facing)
	if not _attacking:
		if absf(move) > 0.1:
			visual.play_run()
		else:
			visual.play_idle()


# --- Leitura para o HUD de combate (mesma interface do Player 2D) ---------

var hp := ResourcePool.new(300.0)
var mp := ResourcePool.new(60.0, -1.0, 2.0)
var energy := ResourcePool.new(100.0, 0.0)
var loadout: Array[StringName] = [&"skill.rising_slash", &"skill.charge", &"", &""]
var special_id: StringName = &"skill.fury_blade"


func skill_level(id: StringName) -> int:
	return GameState.character.skill_level(id) if GameState.character else 0


func attack_for_slot(_id: StringName) -> AttackData:
	return null


func get_cooldown_left(_id: StringName) -> float:
	return 0.0
