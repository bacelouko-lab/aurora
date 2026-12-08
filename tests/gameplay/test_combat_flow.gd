## Testes de combate de ponta a ponta: um jogador roteirizado contra o boneco.
extends GutTest

const A := InputCommand.Action


## Entrada roteirizada: cada quadro devolve as acoes marcadas para ele.
class ScriptedInput:
	extends RefCounted
	var frame: int = 0
	var timeline: Dictionary = {}   # quadro -> Array[Action]
	var move_x: float = 0.0
	## Acao apertada em todo quadro (simula o jogador repetindo o botao).
	var mash: InputCommand.Action = InputCommand.Action.NONE

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		cmd.move_x = move_x
		for a: int in timeline.get(frame, []):
			cmd.pressed.append(a as InputCommand.Action)
		if mash != InputCommand.Action.NONE:
			cmd.pressed.append(mash)
		return cmd


var _root: Node2D
var _player: Player
var _dummy: Enemy
var _input: ScriptedInput
var _hits: int = 0


func before_each() -> void:
	_hits = 0
	_root = Node2D.new()
	add_child_autofree(_root)
	var geo := LevelGeometry.new()
	geo.solids = [Rect2(-1000, 0, 4000, 200)]
	_root.add_child(geo)
	_input = ScriptedInput.new()
	_player = Player.new()
	_player.input_source = _input
	_player.position = Vector2(0, -2)
	_root.add_child(_player)
	_dummy = Enemy.new()
	_dummy.data_id = &"enemy.training_dummy"
	_dummy.position = Vector2(90, -2)
	_root.add_child(_dummy)
	EventBus.damage_dealt.connect(_count_hit)


func after_each() -> void:
	EventBus.damage_dealt.disconnect(_count_hit)


func _count_hit(attacker: Node, _t: Node, _a: int, _c: bool) -> void:
	if attacker == _player:
		_hits += 1


func test_auto_attack_chain_hits_dummy_three_times() -> void:
	_input.timeline = {20: [A.ATTACK], 32: [A.ATTACK], 44: [A.ATTACK]}
	await wait_physics_frames(110)
	assert_eq(_hits, 3, "os 3 golpes do auto ataque devem acertar")
	assert_gt(_dummy.total_damage_taken, 0)


func test_gdd_combo_chain_executes_every_step() -> void:
	# ataque -> ataque -> skill -> dash -> ataque -> esquiva -> skill
	# Cada botao e repetido ate o passo comecar, como um jogador faria.
	var chain := [
		[A.ATTACK, "attack.sword_ground_1"], [A.ATTACK, "attack.sword_ground_2"],
		[A.SKILL_2, "attack.skill_charge"], [A.DASH, "DASH"], [A.ATTACK, "attack.sword_ground_1"],
		[A.DODGE, "DODGE"], [A.SKILL_1, "attack.skill_rising_slash"],
	]
	await wait_physics_frames(15)
	for step: Array in chain:
		_input.mash = step[0]
		var reached := false
		for i in 60:
			# O jogador mira no boneco; so a esquiva usa o padrao (para tras).
			var toward := signf(_dummy.position.x - _player.position.x)
			_input.move_x = 0.0 if step[1] == "DODGE" else toward
			await wait_physics_frames(1)
			if _step_name() == step[1]:
				reached = true
				break
		_input.mash = A.NONE
		assert_true(reached, "o passo %s nao comecou" % step[1])
		if not reached:
			return
	await wait_physics_frames(30)
	assert_gte(_hits, 4, "o combo deve acertar varias vezes (acertou %d)" % _hits)


func _step_name() -> String:
	match _player.state:
		Player.State.ATTACK: return String(_player.current_attack_id())
		Player.State.DASH: return "DASH"
		Player.State.DODGE: return "DODGE"
	return ""


func test_dodge_grants_invulnerability() -> void:
	_input.timeline = {20: [A.DODGE]}
	await wait_physics_frames(23)
	assert_eq(_player.state, Player.State.DODGE)
	assert_true(_player.hurtbox.is_invulnerable())


func test_rising_slash_launches_target() -> void:
	_input.timeline = {20: [A.SKILL_1]}
	await wait_physics_frames(34)
	assert_eq(_dummy.state, Enemy.State.LAUNCHED)
	assert_lt(_dummy.velocity.y, 0.0, "o alvo deve subir")


func test_special_requires_full_energy() -> void:
	_input.timeline = {20: [A.SPECIAL]}
	await wait_physics_frames(24)
	assert_ne(_player.state, Player.State.ATTACK, "sem energia o especial nao sai")
	_player.energy.refill()
	_input.timeline = {30: [A.SPECIAL]}
	await wait_physics_frames(10)
	assert_eq(_player.state, Player.State.ATTACK)
	assert_true(_player.energy.is_empty(), "o especial gasta a barra inteira")


func test_drop_through_platform() -> void:
	var platform := LevelGeometry.new()
	platform.platforms = [Rect2(-200, -300, 400, 24)]
	_root.add_child(platform)
	_player.position = Vector2(0, -305)
	await wait_physics_frames(20)
	assert_true(_player.is_on_floor(), "deve estar em pe na plataforma")
	_input.timeline = {_input.frame + 2: [A.DROP]}
	await wait_physics_frames(40)
	assert_gt(_player.position.y, -100.0, "deve ter descido da plataforma")
