## Mostra o desenho AprendizProcedural (enviado pelo usuario) dentro da arena:
## um quadro ao lado do Aprendiz animado (para comparar o tamanho) e outro
## no lugar dele. Tambem salva as tres vistas sozinhas.
## Uso: xvfb-run godot --rendering-driver opengl3 --resolution 1920x1080 --script res://tools/capture_aprendiz_procedural.gd
## As imagens vao para user://captures/aprendiz_proc_*.png.
extends SceneTree

## Altura do desenho (do topo do cabelo a sola) nas coordenadas do script.
const DRAW_HEIGHT := 807.0
## Ponto do desenho de lado que fica sob os pes (centro da sola).
const SIDE_FEET := Vector2(215, 812)
## Altura do Aprendiz animado em unidades do rig.
const RIG_HEIGHT := 224.0

var _frame: int = 0
var _room: Node
var _art: Node2D


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	_room = (load("res://scenes/dev/vector_arena.tscn") as PackedScene).instantiate()
	root.add_child(_room)


func _place(beside: bool) -> void:
	var player: Node2D = _room.get(&"player")
	var animator: Node2D = _room.get(&"animator")
	var rig: Node2D = animator.get(&"rig")
	var world_height := RIG_HEIGHT * absf(rig.global_scale.y)
	var s := world_height / DRAW_HEIGHT
	if _art == null:
		_art = AprendizProcedural.new()
		_art.set(&"view", "SIDE")
		_art.set(&"character_scale", 1.0)
		_art.set(&"line_width", 4.0)
		player.add_child(_art)
	_art.scale = Vector2(s, s)
	var dx := 150.0 if beside else 0.0
	_art.position = Vector2(dx, 0) - SIDE_FEET * s
	animator.visible = beside
	_art.queue_redraw()


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 20:
		_place(true)
	elif _frame == 24:
		_save("aprendiz_proc_lado_a_lado")
		_place(false)
	elif _frame == 28:
		_save("aprendiz_proc_no_jogo")
	return _frame > 30


func _save(name: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://captures")
	root.get_texture().get_image().save_png("user://captures/%s.png" % name)
