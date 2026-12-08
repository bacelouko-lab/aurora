extends GutTest

const REQUIRED := [
	&"move_left", &"move_right", &"jump", &"attack", &"dash", &"dodge",
	&"skill_1", &"skill_2", &"skill_3", &"skill_4", &"special", &"interact", &"menu",
]


func test_required_actions_exist() -> void:
	for action: StringName in REQUIRED:
		assert_true(InputMap.has_action(action), "acao ausente: %s" % action)


func test_combat_actions_have_keyboard_and_gamepad() -> void:
	for action: StringName in [&"jump", &"attack", &"dash", &"dodge", &"special"]:
		var has_key := false
		var has_pad := false
		for ev in InputMap.action_get_events(action):
			has_key = has_key or ev is InputEventKey
			has_pad = has_pad or ev is InputEventJoypadButton or ev is InputEventJoypadMotion
		assert_true(has_key and has_pad, "%s precisa de teclado e controle" % action)


func test_make_event_key_uses_physical_keycode() -> void:
	var ev := InputRouter.make_event(["key", KEY_J]) as InputEventKey
	assert_eq(ev.physical_keycode, KEY_J)
