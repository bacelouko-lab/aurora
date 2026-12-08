## Le teclado e controle e monta o InputCommand do quadro.
## No controle, segurar LB transforma X/Y/A/B nas skills 1 a 4.
class_name PlayerInput
extends RefCounted

const A := InputCommand.Action


func build() -> InputCommand:
	var cmd := InputCommand.new()
	cmd.move_x = Input.get_axis(&"move_left", &"move_right")
	cmd.down_held = Input.is_action_pressed(&"move_down")
	var modifier := Input.is_action_pressed(&"skill_modifier")
	cmd.jump_held = Input.is_action_pressed(&"jump") and not modifier
	if modifier:
		_add_if(cmd, &"attack", A.SKILL_1)
		_add_if(cmd, &"interact", A.SKILL_2)
		_add_if(cmd, &"jump", A.SKILL_3)
		_add_if(cmd, &"dodge", A.SKILL_4)
	else:
		_add_if(cmd, &"jump", A.JUMP)
		_add_if(cmd, &"attack", A.ATTACK)
		_add_if(cmd, &"dodge", A.DODGE)
	_add_if(cmd, &"dash", A.DASH)
	_add_if(cmd, &"skill_1", A.SKILL_1)
	_add_if(cmd, &"skill_2", A.SKILL_2)
	_add_if(cmd, &"skill_3", A.SKILL_3)
	_add_if(cmd, &"skill_4", A.SKILL_4)
	_add_if(cmd, &"special", A.SPECIAL)
	return cmd


func _add_if(cmd: InputCommand, action: StringName, value: InputCommand.Action) -> void:
	if Input.is_action_just_pressed(action) and not cmd.has(value):
		cmd.pressed.append(value)
