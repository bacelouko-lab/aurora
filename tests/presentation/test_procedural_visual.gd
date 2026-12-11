## Visual feito por codigo: poses, IK das pernas, coreografia dos golpes e a
## arena rodando um combo de verdade (rastro da espada e acerto no boneco).
extends GutTest

const A := InputCommand.Action


class MashAttack:
	extends RefCounted
	func build() -> InputCommand:
		var cmd := InputCommand.new()
		cmd.pressed.append(InputCommand.Action.ATTACK)
		return cmd


func test_pose_lerp_and_approach() -> void:
	var a := RigPose.new({&"sh_f": 0.0, &"y": 10.0})
	var b := RigPose.new({&"sh_f": 100.0, &"y": -10.0})
	var mid := RigPose.lerp_pose(a, b, 0.5)
	assert_almost_eq(mid.get_value(&"sh_f"), 50.0, 0.001)
	assert_almost_eq(mid.get_value(&"y"), 0.0, 0.001)
	a.approach(b, 1000.0, 1.0)
	assert_almost_eq(a.get_value(&"sh_f"), 100.0, 0.01, "taxa alta chega no alvo")


func test_planted_feet_touch_the_target() -> void:
	var rig := ApprenticeRig.new()
	add_child_autofree(rig)
	var p := ApprenticePoses.crouch(1.0)
	p.v[&"sq"] = 0.0   # o squash escala o corpo a partir dos pes; aqui so o IK
	rig.apply_pose(p)
	var foot := rig.bones[&"foot_f"].get_global_transform().origin
	assert_almost_eq(foot.x, 18.0 * ApprenticeRig.POSE_SCALE, 0.5, "pe da frente no alvo x")
	assert_almost_eq(foot.y, ApprenticePoses.FOOT_PIVOT_Y, 0.5, "pe da frente no chao")


func test_every_player_attack_has_three_keys() -> void:
	for id: StringName in [&"attack.sword_ground_1", &"attack.sword_ground_2", &"attack.sword_ground_3",
			&"attack.sword_air_1", &"attack.sword_air_2", &"attack.skill_rising_slash",
			&"attack.skill_charge", &"attack.special_fury_blade", &"attack.qualquer"]:
		assert_eq(ApprenticeMoves.keys_for(id).size(), 3, String(id))


func test_arena_combo_draws_trail_and_hits_dummy() -> void:
	var arena: Node2D = (load("res://scenes/dev/vector_arena.tscn") as PackedScene).instantiate()
	add_child_autofree(arena)
	await wait_physics_frames(2)
	var player: Player = arena.get(&"player")
	var animator: ApprenticeAnimator = arena.get(&"animator")
	var dummies: Array[Enemy] = arena.get(&"dummies")
	player.position.x = dummies[0].position.x - 90.0
	player.input_source = MashAttack.new()
	var samples := 0
	for i in 40:
		await wait_physics_frames(1)
		samples = maxi(samples, animator.trail.sample_count())
	assert_gt(samples, 6, "o corte gera varias amostras no rastro")
	assert_gt(dummies[0].total_damage_taken, 0, "o combo acerta o boneco")
