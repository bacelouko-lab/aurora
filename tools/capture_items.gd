## Captura o aprendiz V2 com itens da ficha em quatro cenas: combo com a adaga
## desenhada, ataque2 com a espada, elmo + capa correndo e chapeu + mochila
## parado e no dash, e elmo + capa derrubado/levantando. Salva user://captures/itens_<cena>.png (um quadro por
## mudanca de animacao/quadro). Uso: xvfb-run godot --rendering-driver opengl3
## --script res://tools/capture_items.gd
extends SceneTree

## [nome, inicio, arma, cabeca, costas, fim, prefixos capturados]
const SCENES := [
	["combo_adaga", 20, &"adaga", &"faixa", &"", 110, ["ataque"]],
	["espada", 130, &"espada", &"faixa", &"", 220, ["ataque2"]],
	["elmo_capa", 240, &"adaga", &"elmo", &"capa", 300, ["correr"]],
	["chapeu_mochila", 320, &"adaga", &"chapeu", &"mochila", 400, ["parado", "dash"]],
	["adaga_capa", 530, &"adaga", &"faixa", &"capa", 620, ["parado", "correr"]],
	["combo_capa", 630, &"adaga", &"faixa", &"capa", 790, ["ataque", "pulo", "caindo", "aterrissar", "dash", "dano"]],
	["elmo_capa_queda", 410, &"adaga", &"elmo", &"capa", 520, ["derrubado", "levantar"]],
]


class Script1:
	extends RefCounted
	var frame: int = 0

	func build() -> InputCommand:
		frame += 1
		var cmd := InputCommand.new()
		if frame in [30, 46, 64, 150, 166]:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		if frame >= 240 and frame < 300:
			cmd.move_x = 1.0 if frame < 270 else -1.0
		if frame >= 570 and frame < 610:
			cmd.move_x = 1.0
		if frame in [640, 656, 674, 726]:
			cmd.pressed.append(InputCommand.Action.ATTACK)
		if frame == 716:
			cmd.pressed.append(InputCommand.Action.JUMP)
		cmd.jump_held = frame >= 716 and frame < 736
		if frame == 756:
			cmd.pressed.append(InputCommand.Action.DASH)
		if frame == 370:
			cmd.pressed.append(InputCommand.Action.DASH)
		return cmd


var _frame := 0
var _room: Node
var _vis: Node
var _scene := -1
var _seen: Dictionary = {}
var _shots: Array[Image] = []


func _initialize() -> void:
	_start.call_deferred()


func _start() -> void:
	var gs: Node = root.get_node("GameState")
	gs.set(&"persistence_enabled", false)
	gs.call(&"set_character", gs.call(&"create_default_character"))
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	_room = (load("res://scenes/maps/map_01.tscn") as PackedScene).instantiate()
	root.add_child(_room)


func _physics_process(_delta: float) -> bool:
	_frame += 1
	if _frame == 3:
		_vis = (_room.get(&"session") as Object).get(&"sheet_visual")
		(_room.get(&"player") as Object).set(&"input_source", Script1.new())
	for i: int in SCENES.size():
		if _frame == SCENES[i][1]:
			_begin(i)
		if _frame == SCENES[i][5]:
			_compose(SCENES[i][0])
	if _scene >= 0 and _frame < int(SCENES[_scene][5]):
		_maybe_grab()
	if _frame == 420:
		_knockdown()
	if _frame == 776:
		_knockdown(0)
	return _frame > 792


func _knockdown(reaction: int = 3) -> void:
	var atk: Resource = load("res://core/model/defs/attack_data.gd").new()
	atk.set(&"reaction", reaction)
	atk.set(&"hitstun", 14)
	atk.set(&"push", Vector2(120, 0))
	var info: RefCounted = load("res://gameplay/combat/hit_info.gd").new()
	info.set(&"attack", atk)
	info.set(&"direction", -1.0)
	info.set(&"damage", 1)
	(_room.get(&"player") as Object).call(&"on_hit", info)


func _begin(i: int) -> void:
	_scene = i
	_seen.clear()
	_shots.clear()
	_vis.set(&"weapon_item", SCENES[i][2])
	_vis.set(&"head_item", SCENES[i][3])
	_vis.set(&"back_item", SCENES[i][4])


func _maybe_grab() -> void:
	var spr: AnimatedSprite2D = _vis.get(&"_sprite")
	var key := "%s/%d" % [spr.animation, spr.frame]
	if _seen.has(key) or _shots.size() >= 30:
		return
	for prefix: String in SCENES[_scene][6]:
		if String(spr.animation).begins_with(prefix):
			_seen[key] = true
			_grab()
			return


func _grab() -> void:
	await process_frame
	var img := root.get_texture().get_image()
	var k := Vector2(img.get_size()) / root.get_visible_rect().size
	var p := (_room.get(&"player") as Node2D).get_global_transform_with_canvas().origin * k
	var r := Rect2i(int(p.x - 140 * k.x), int(p.y - 180 * k.y), int(280 * k.x), int(200 * k.y))
	_shots.append(img.get_region(r.intersection(Rect2i(Vector2i.ZERO, img.get_size()))))


func _compose(scene_name: String) -> void:
	await process_frame
	if _shots.is_empty():
		print("sem quadros: ", scene_name)
		return
	var w := _shots[0].get_width()
	var h := _shots[0].get_height()
	var cols := mini(_shots.size(), 6)
	var out := Image.create(w * cols, h * ((_shots.size() + cols - 1) / cols), false, _shots[0].get_format())
	for i: int in _shots.size():
		out.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, _shots[i].get_size()), Vector2i((i % cols) * w, (i / cols) * h))
	DirAccess.make_dir_recursive_absolute("user://captures")
	out.save_png("user://captures/itens_%s.png" % scene_name)
	print("%s: %d quadros" % [scene_name, _shots.size()])
