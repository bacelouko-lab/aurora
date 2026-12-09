## Le teclado e controle e monta o InputCommand do quadro.
## Teclado: toque duplo em A ou D = dash; S = descer da plataforma.
## Controle: RB = dash; baixo + A = descer; segurar LB transforma X/Y/A/B
## nas skills 1 a 4.
class_name PlayerInput
extends RefCounted

const A := InputCommand.Action
## Janela do toque duplo, em milissegundos.
const DOUBLE_TAP_MS := 250

var _last_tap_dir: float = 0.0
var _last_tap_ms: int = -10000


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
		_add_if(cmd, &"interact", A.INTERACT)
	_add_if(cmd, &"dash", A.DASH)
	_add_if(cmd, &"skill_1", A.SKILL_1)
	_add_if(cmd, &"skill_2", A.SKILL_2)
	_add_if(cmd, &"skill_3", A.SKILL_3)
	_add_if(cmd, &"skill_4", A.SKILL_4)
	_add_if(cmd, &"special", A.SPECIAL)
	_add_if(cmd, &"potion_hp", A.POTION_HP)
	_add_if(cmd, &"potion_mp", A.POTION_MP)
	if _keyboard():
		_check_double_tap(cmd)
		_add_if(cmd, &"move_down", A.DROP)
	return cmd


func _check_double_tap(cmd: InputCommand) -> void:
	var dir := 0.0
	if Input.is_action_just_pressed(&"move_left"):
		dir = -1.0
	elif Input.is_action_just_pressed(&"move_right"):
		dir = 1.0
	if dir != 0.0 and register_tap(dir, Time.get_ticks_msec()) and not cmd.has(A.DASH):
		cmd.pressed.append(A.DASH)


## Registra um toque de direcao. Retorna true se completou um toque duplo.
func register_tap(dir: float, now_ms: int) -> bool:
	if dir == _last_tap_dir and now_ms - _last_tap_ms <= DOUBLE_TAP_MS:
		_last_tap_ms = -10000
		return true
	_last_tap_dir = dir
	_last_tap_ms = now_ms
	return false


func _keyboard() -> bool:
	return InputRouter.current_device == InputRouter.Device.KEYBOARD


func _add_if(cmd: InputCommand, action: StringName, value: InputCommand.Action) -> void:
	if Input.is_action_just_pressed(action) and not cmd.has(value):
		cmd.pressed.append(value)
