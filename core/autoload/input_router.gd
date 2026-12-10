## Define o mapa de acoes (teclado e controle), detecta o dispositivo em uso
## e guarda o remapeamento do jogador em user://input.cfg.
##
## As teclas usam physical_keycode: a posicao fisica da tecla, entao o mapa
## funciona igual em teclados ABNT2 e US (ex.: "Ç" no ABNT2 = ";" no US).
##
## Teclado: W pula, S desce da plataforma, Espaco esquiva, Z ataca,
## toque duplo em A/D da dash, Y interage.
##
## Skills no controle: segurar LB (acao "skill_modifier") + X/Y/A/B.
## A combinacao e resolvida pelo gameplay (M1), nao aqui.
extends Node

enum Device { KEYBOARD, GAMEPAD }

const PATH := "user://input.cfg"
const DEADZONE := 0.25

## Mapa padrao. Cada entrada: acao -> lista de eventos descritos como
## [tipo, valor] (+ direcao para eixos).
## Tipos: "key" (physical keycode), "joy_button", "joy_axis".
const DEFAULTS := {
	&"move_left": [["key", KEY_A], ["key", KEY_LEFT], ["joy_button", JOY_BUTTON_DPAD_LEFT], ["joy_axis", JOY_AXIS_LEFT_X, -1.0]],
	&"move_right": [["key", KEY_D], ["key", KEY_RIGHT], ["joy_button", JOY_BUTTON_DPAD_RIGHT], ["joy_axis", JOY_AXIS_LEFT_X, 1.0]],
	&"move_up": [["key", KEY_UP], ["joy_axis", JOY_AXIS_LEFT_Y, -1.0]],
	&"move_down": [["key", KEY_S], ["key", KEY_DOWN], ["joy_axis", JOY_AXIS_LEFT_Y, 1.0]],
	&"jump": [["key", KEY_W], ["key", KEY_UP], ["joy_button", JOY_BUTTON_A]],
	&"attack": [["key", KEY_Z], ["joy_button", JOY_BUTTON_X]],
	## No teclado o dash tambem sai com toque duplo em A ou D (PlayerInput).
	&"dash": [["joy_button", JOY_BUTTON_RIGHT_SHOULDER]],
	&"dodge": [["key", KEY_SPACE], ["joy_button", JOY_BUTTON_B]],
	&"skill_1": [["key", KEY_U]],
	&"skill_2": [["key", KEY_I]],
	&"skill_3": [["key", KEY_O]],
	&"skill_4": [["key", KEY_P]],
	&"skill_modifier": [["joy_button", JOY_BUTTON_LEFT_SHOULDER]],
	&"special": [["key", KEY_SEMICOLON], ["joy_axis", JOY_AXIS_TRIGGER_RIGHT, 1.0]],
	&"potion_hp": [["key", KEY_1], ["joy_button", JOY_BUTTON_DPAD_UP]],
	&"potion_mp": [["key", KEY_2], ["joy_button", JOY_BUTTON_DPAD_DOWN]],
	&"interact": [["key", KEY_Y], ["joy_button", JOY_BUTTON_Y]],
	&"menu": [["key", KEY_ESCAPE], ["joy_button", JOY_BUTTON_START]],
	&"inventory": [["key", KEY_TAB], ["joy_button", JOY_BUTTON_BACK]],
	&"debug_toggle": [["key", KEY_F3]],
	&"debug_hitboxes": [["key", KEY_F4]],
	&"debug_respawn": [["key", KEY_F5]],
	&"debug_exp": [["key", KEY_F6]],
	&"debug_drop": [["key", KEY_F7]],
	&"debug_save": [["key", KEY_F8]],
	&"debug_look": [["key", KEY_F9]],
	&"debug_weapon": [["key", KEY_F10]],
	&"debug_head": [["key", KEY_F11]],
	&"debug_back": [["key", KEY_F12]],
}

var current_device: Device = Device.KEYBOARD


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	apply_defaults()
	load_overrides()


## Recria todas as acoes do jogo com o mapa padrao.
func apply_defaults() -> void:
	for action: StringName in DEFAULTS:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action, DEADZONE)
		for spec: Array in DEFAULTS[action]:
			InputMap.action_add_event(action, make_event(spec))


static func make_event(spec: Array) -> InputEvent:
	match spec[0]:
		"key":
			var k := InputEventKey.new()
			k.physical_keycode = spec[1]
			return k
		"joy_button":
			var b := InputEventJoypadButton.new()
			b.button_index = spec[1]
			return b
		"joy_axis":
			var m := InputEventJoypadMotion.new()
			m.axis = spec[1]
			m.axis_value = spec[2]
			return m
	push_error("[InputRouter] tipo de evento desconhecido: %s" % [spec])
	return null


## Troca o evento de teclado (ou controle) de uma acao pelo novo evento.
func rebind(action: StringName, new_event: InputEvent) -> void:
	if not InputMap.has_action(action):
		return
	var is_pad := _is_gamepad_event(new_event)
	for ev in InputMap.action_get_events(action):
		if _is_gamepad_event(ev) == is_pad:
			InputMap.action_erase_event(action, ev)
			break
	InputMap.action_add_event(action, new_event)
	save_overrides()


func reset_to_defaults() -> void:
	apply_defaults()
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


func save_overrides() -> void:
	var cfg := ConfigFile.new()
	for action: StringName in DEFAULTS:
		cfg.set_value("actions", String(action), InputMap.action_get_events(action))
	cfg.save(PATH)


func load_overrides() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for key in cfg.get_section_keys("actions"):
		var action := StringName(key)
		if not InputMap.has_action(action):
			continue
		InputMap.action_erase_events(action)
		for ev: InputEvent in cfg.get_value("actions", key, []):
			InputMap.action_add_event(action, ev)


func _input(event: InputEvent) -> void:
	var device := current_device
	if event is InputEventKey or event is InputEventMouseButton:
		device = Device.KEYBOARD
	elif event is InputEventJoypadButton:
		device = Device.GAMEPAD
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5:
		device = Device.GAMEPAD
	if device != current_device:
		current_device = device
		EventBus.input_device_changed.emit(device)


func _is_gamepad_event(ev: InputEvent) -> bool:
	return ev is InputEventJoypadButton or ev is InputEventJoypadMotion


## Texto curto do comando de uma acao no dispositivo atual (para dicas na tela).
## No M3 isso vira icones por dispositivo (teclado, Xbox, PlayStation).
func get_prompt(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "?"
	for ev in InputMap.action_get_events(action):
		var pad := _is_gamepad_event(ev)
		if pad == (current_device == Device.GAMEPAD):
			if ev is InputEventKey:
				return _key_label((ev as InputEventKey).physical_keycode)
			return ev.as_text()
	return "?"


## Nome da tecla no layout do jogador (ex.: "Ç" no ABNT2). Sem tela
## (testes, servidor), usa o nome da tecla fisica.
func _key_label(physical: Key) -> String:
	var keycode := physical
	if DisplayServer.get_name() != "headless":
		keycode = DisplayServer.keyboard_get_keycode_from_physical(physical)
	return OS.get_keycode_string(keycode)
