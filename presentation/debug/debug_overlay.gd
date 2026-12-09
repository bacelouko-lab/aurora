## Overlay de debug (F3): FPS, cena, dispositivo, ultima acao e dados carregados.
## Fica na camada de apresentacao; so le estado, nunca altera regras do jogo.
extends CanvasLayer

var _label: Label
var _last_action: StringName = &"-"


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.position = Vector2(16, 16)
	_label.add_theme_font_size_override("font_size", 20)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	add_child(_label)
	visible = OS.is_debug_build()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_toggle"):
		visible = not visible
		return
	if event.is_action_pressed(&"debug_hitboxes"):
		HitboxComponent.debug_draw = not HitboxComponent.debug_draw
	for action: StringName in InputRouter.DEFAULTS:
		if event.is_action_pressed(action):
			_last_action = action
			break


func _process(_delta: float) -> void:
	if not visible:
		return
	var device := "Teclado" if InputRouter.current_device == InputRouter.Device.KEYBOARD else "Controle"
	var scene := get_tree().current_scene
	_label.text = "\n".join([
		"Aurora %s  |  %d FPS" % [ProjectSettings.get_setting("application/config/version"), Engine.get_frames_per_second()],
		"Cena: %s" % (scene.name if scene else "-"),
		"Dispositivo: %s" % device,
		"Ultima acao: %s" % _last_action,
		"Dados: %d definicoes, %d erros" % [DataRegistry.count(), DataRegistry.load_errors.size()],
		_player_line(),
		"F3: esconder | F4: hitboxes (%s) | F5: recolocar" % ("on" if HitboxComponent.debug_draw else "off"),
	])


func _player_line() -> String:
	var p := get_tree().get_first_node_in_group(&"player") as Player
	if p == null:
		return "Jogador: -"
	return "Jogador: %s quadro %d | vel (%.0f, %.0f) | chao: %s" % [Player.State.keys()[p.state], p.state_frame, p.velocity.x, p.velocity.y, "sim" if p.is_grounded() else "nao"]
