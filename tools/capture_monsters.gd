## Folha de poses dos monstros do Mapa 1 (parado, andando, aviso, ataque,
## dano, derrubado) e do Alfa na fase 2. Uso: xvfb-run ... godot
## --rendering-driver opengl3 --script res://tools/capture_monsters.gd
## Salva em user://captures/monsters_sheet.png.
extends SceneTree

const ROWS := [
	[&"enemy.slime_drop", 0.8], [&"enemy.mushroom_spitter", 0.8], [&"enemy.beetle_drone", 0.8],
	[&"enemy.slime_wolf", 0.5], [&"enemy.alpha_cub", 0.5], [&"enemy.boss_alpha", 0.3], [&"enemy.boss_alpha", 0.3],
]
## [estado (Enemy.State), quadro, velocidade x]. Numeros porque este script
## compila antes dos autoloads e nao pode citar as classes do jogo.
const POSES := [[1, 0, 0.0], [2, 0, 200.0], [3, 4, 0.0], [3, 60, 0.0], [4, 2, 0.0], [6, 5, 0.0]]
const HOWL := 3

var _frame := 0
var _enemies: Array[Node2D] = []
var _setup: Array = []


func _initialize() -> void:
	_build.call_deferred()


func _build() -> void:
	var overlay: Node = root.get_node_or_null("DebugOverlay")
	if overlay:
		overlay.set(&"visible", false)
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.55, 0.42)
	bg.size = Vector2(1920, 1080)
	root.add_child(bg)
	for r: int in ROWS.size():
		for c: int in POSES.size():
			var id: StringName = ROWS[r][0]
			var e: Node2D = (load("res://gameplay/actors/enemies/enemy_factory.gd") as GDScript).call(&"create", id)
			e.position = Vector2(170 + c * 300, 150 + r * 150)
			e.scale = Vector2.ONE * float(ROWS[r][1])
			root.add_child(e)
			e.set_physics_process(false)
			(load("res://presentation/enemies/enemy_visuals.gd") as GDScript).call(&"attach", e)
			if e.get(&"_home_y") != null:
				e.position.y += float((e.get(&"data") as Resource).get(&"hover_height")) * float(ROWS[r][1])   # voador sobe no _ready
			_enemies.append(e)
			_setup.append([r, c])


func _apply_pose(e: Node2D, r: int, c: int) -> void:
	var pose: Array = POSES[c]
	e.set(&"state", pose[0])
	e.set(&"state_frame", pose[1])
	e.set(&"velocity", Vector2(pose[2], 0))
	e.set(&"facing", -1.0)
	e.set(&"_attack", e.get(&"_base_attack"))
	if e.get(&"phase") != null and r == ROWS.size() - 1:
		e.set(&"phase", 2)
		if c == 3:
			e.set(&"_skill", HOWL)
			e.set(&"_attack", (e.get(&"_skills") as Array)[HOWL])


func _process(_delta: float) -> bool:
	_frame += 1
	for i in _enemies.size():
		if is_instance_valid(_enemies[i]):
			_apply_pose(_enemies[i], _setup[i][0], _setup[i][1])
	if _frame == 50:
		_save()
	return _frame > 52


func _save() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute("user://captures")
	root.get_texture().get_image().save_png("user://captures/monsters_sheet.png")
