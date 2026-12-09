## Visual do Alfa Flamejante (chefe do Mapa 1). Juba e rabo de chama azul na
## fase 1 e laranja na fase 2, chamas vivas por cima, olhos de aviso
## (vermelho-laranja) na telegrafia, garrada com a pata, investida e uivo.
class_name AlphaVisual
extends QuadrupedVisual

const FLAME_FPS := 10.0

var _flames: Array[Sprite2D] = []
var _phase_shown := 1


func _dir() -> String:
	return "res://art/enemy/boss_alpha/"


func _scale_mult() -> float:
	return 1.1


func _part_list() -> Array:
	return [
		{&"n": &"leg_ff", &"f": "pata_frente_longe", &"c": Vector2(-110, -140), &"p": Vector2(-110, -250), &"z": 0},
		{&"n": &"leg_bf", &"f": "pata_tras_longe", &"c": Vector2(260, -140), &"p": Vector2(260, -250), &"z": 0},
		{&"n": &"tail", &"f": "rabo_fase1_azul", &"c": Vector2(360, -420), &"p": Vector2(250, -360), &"z": 1},
		{&"n": &"torso", &"f": "torso", &"c": Vector2(60, -300), &"z": 2},
		{&"n": &"leg_fn", &"f": "pata_frente_perto", &"c": Vector2(-170, -138), &"p": Vector2(-170, -250), &"z": 3},
		{&"n": &"leg_bn", &"f": "pata_tras_perto", &"c": Vector2(200, -142), &"p": Vector2(200, -250), &"z": 3},
		{&"n": &"mane", &"f": "juba_fase1_azul", &"c": Vector2(-130, -470), &"p": Vector2(-130, -370), &"z": 4},
		{&"n": &"jaw", &"f": "mandibula", &"c": Vector2(-330, -300), &"p": Vector2(-270, -340), &"z": 5},
		{&"n": &"head", &"f": "cabeca", &"c": Vector2(-240, -390), &"p": Vector2(-140, -300), &"z": 6},
		{&"n": &"eyes", &"f": "olhos_bravos", &"c": Vector2(-250, -410), &"z": 7, &"parent": &"head"},
	]


func _shadow_radius() -> Vector2:
	return Vector2(170, 20)


func _ready() -> void:
	super()
	leg_swing = 14.0
	step_rate = 8.0
	_add_flame(&"tail", Vector2(420, -540), 1.0)
	_add_flame(&"mane", Vector2(-170, -630), 1.1)
	_add_flame(&"mane", Vector2(-10, -590), 0.9)


func _add_flame(part: StringName, at: Vector2, size: float) -> void:
	var f := Sprite2D.new()
	f.texture = load("res://art/vfx/boss/chama_azul_loop.png") as Texture2D
	f.hframes = 4
	f.scale = Vector2.ONE * size
	f.position = at - _abs_pivot(part)
	f.modulate = Color(1, 1, 1, 0.9)
	f.z_index = 1
	(_pivots[part] as Node2D).add_child(f)
	_flames.append(f)


func _animate(state: int, delta: float) -> void:
	super(state, delta)
	var boss := enemy as BossAlpha
	if boss and boss.phase != _phase_shown:
		_set_phase(boss.phase)
	var i := 0
	for f: Sprite2D in _flames:
		f.frame = int(_time * FLAME_FPS + i) % 4
		i += 1
	if boss:
		_animate_skill(state, boss.current_skill())


func _set_phase(p: int) -> void:
	_phase_shown = p
	var two := p >= 2
	_set_tex(&"mane", "juba_fase2_laranja" if two else "juba_fase1_azul")
	_set_tex(&"tail", "rabo_fase2_laranja" if two else "rabo_fase1_azul")
	var flame := load("res://art/vfx/boss/chama_laranja_loop.png" if two else "res://art/vfx/boss/chama_azul_loop.png") as Texture2D
	for f: Sprite2D in _flames:
		f.texture = flame


func _animate_skill(state: int, skill: int) -> void:
	if state != Enemy.State.ATTACK or enemy.is_telegraphing():
		return
	match skill:
		-1:       # garrada: pata da frente sobe e corta
			_pose(&"leg_fn", 70.0, Vector2(-30, -60))
		BossAlpha.Skill.HOWL:
			_pose(&"head", 28.0, Vector2(20, -30))
			_pose(&"jaw", -38.0, Vector2(20, -30))
		BossAlpha.Skill.WAVE:
			_pose(&"head", -12.0, Vector2(-10, 30))
			_pose(&"leg_fn", 30.0, Vector2(-20, 0))


## O aviso do chefe e so o olho vermelho-laranja: sem piscar a cor do corpo,
## que deixava o roxo rosado.
func _update_color(state: int) -> void:
	var c := Color(2.0, 2.0, 2.0) if enemy.is_flashing() else Color.WHITE
	if state == Enemy.State.DEAD:
		c.a = 0.6
	modulate = c


func _eyes_file(state: int) -> String:
	if enemy.is_telegraphing():
		return "olhos_brilho_aviso"
	return _eyes_for(state, "olhos_bravos", "olhos_fechados", "olhos_tontos")
