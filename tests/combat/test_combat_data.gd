extends GutTest


func test_all_player_attacks_exist() -> void:
	for id: StringName in [&"attack.sword_ground_1", &"attack.sword_ground_2", &"attack.sword_ground_3",
			&"attack.sword_air_1", &"attack.sword_air_2", &"attack.skill_rising_slash",
			&"attack.skill_charge", &"attack.special_fury_blade"]:
		assert_true(DataRegistry.get_data(id) is AttackData, "faltando %s" % id)


func test_enemy_attacks_are_referenced_correctly() -> void:
	for data: GameData in DataRegistry.all_of(EnemyData):
		var e := data as EnemyData
		if e.attack_id != &"":
			assert_true(DataRegistry.get_data(e.attack_id) is AttackData, "%s -> %s" % [e.id, e.attack_id])


func test_active_frames() -> void:
	var a := AttackData.new()
	a.startup = 5
	a.active = 3
	assert_false(a.is_active_frame(4))
	assert_true(a.is_active_frame(5))
	assert_true(a.is_active_frame(7))
	assert_false(a.is_active_frame(8))


func test_input_command_roundtrip() -> void:
	var cmd := InputCommand.new()
	cmd.move_x = -1.0
	cmd.jump_held = true
	cmd.pressed = [InputCommand.Action.ATTACK, InputCommand.Action.DASH]
	var back := InputCommand.from_dict(cmd.to_dict())
	assert_eq(back.move_x, -1.0)
	assert_true(back.jump_held)
	assert_true(back.has(InputCommand.Action.DASH))
