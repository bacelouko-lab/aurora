## Registra as acoes do teclado por codigo, para o personagem funcionar em
## qualquer projeto sem copiar o mapa de entrada.
class_name HeroInput
extends RefCounted

const ACTIONS: Dictionary[StringName, Array] = {
	&"hero_left": [KEY_A, KEY_LEFT],
	&"hero_right": [KEY_D, KEY_RIGHT],
	&"hero_jump": [KEY_W, KEY_UP],
	&"hero_attack": [KEY_Z, KEY_J],
	&"hero_dash": [KEY_SHIFT],
	&"hero_skill_1": [KEY_X, KEY_K],
	&"hero_skill_2": [KEY_C, KEY_L],
	&"hero_weapon_1": [KEY_1, KEY_KP_1],
	&"hero_weapon_2": [KEY_2, KEY_KP_2],
	&"hero_weapon_3": [KEY_3, KEY_KP_3],
	&"hero_cycle_head": [KEY_4, KEY_KP_4],
	&"hero_cycle_back": [KEY_5, KEY_KP_5],
	&"hero_inventory": [KEY_I, KEY_TAB],
}


static func ensure_actions() -> void:
	for action: StringName in ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in ACTIONS[action]:
			var event := InputEventKey.new()
			# Teclas fisicas: WASD continua no lugar em qualquer layout.
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
