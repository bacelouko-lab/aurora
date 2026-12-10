## Visual 3D de um personagem: corpo com esqueleto, encaixes nos ossos e
## animacoes. Recebe a aparencia so por IDs (Appearance) e monta o resto.
class_name CharacterModel3D
extends Node3D

const ANIM_IDLE := &"idle"
const ANIM_RUN := &"run"
const BLEND := 0.12
## Quanto do giro do quadril nos golpes e removido (1 = todo).
const FACING_KEEP := 1.0
## Ossos do tronco que perdem o giro para tras nos golpes.
const TORSO: Array[String] = ["Hips", "Spine", "Chest", "UpperChest"]
## Tempos da corrida usados como pose de subida e de queda (segundos).
const AIR_POSE_UP := 0.12
const AIR_POSE_DOWN := 0.42
## Altura da base da lamina no modelo da arma (0 = pomo, 1 = ponta).
const BLADE_BASE := 0.32

var body: CharacterModelData
var appearance := Appearance.new()
var _skeleton: Skeleton3D
var _player: AnimationPlayer
var _sockets: Dictionary = {}      # encaixe -> BoneAttachment3D
var _attached: Dictionary = {}     # encaixe -> Node3D do item
var _lookup: Callable
var _yaw: Node3D


## Monta o corpo. [param lookup] devolve definicoes por ID.
func setup(p_body: CharacterModelData, p_lookup: Callable) -> void:
	body = p_body
	_lookup = p_lookup
	var model := (load(body.scene_path) as PackedScene).instantiate() as Node3D
	model.name = "Body"
	model.scale = Vector3.ONE * body.scale_factor()
	# Mixamo olha para +Z; o giro vem dos dados para o personagem ficar de lado.
	var yaw := Node3D.new()
	yaw.name = "Yaw"
	yaw.rotation_degrees.y = body.facing_yaw_deg
	add_child(yaw)
	yaw.add_child(model)
	_yaw = yaw
	_skeleton = model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	_player = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	ToonMaterials.apply(model, body.scale_factor())
	_build_sockets()
	_load_animations(model)
	play_idle()


func _build_sockets() -> void:
	for socket: StringName in body.socket_bones:
		var att := BoneAttachment3D.new()
		att.name = "Socket_%s" % socket
		att.bone_name = str(body.socket_bones[socket])
		_skeleton.add_child(att)
		_sockets[socket] = att


func _load_animations(model: Node3D) -> void:
	var lib := AnimationLibrary.new()
	lib.add_animation(ANIM_IDLE, _take(body.idle_path, true, false))
	lib.add_animation(ANIM_RUN, _take(body.run_path, true, false))
	for family: Variant in body.combos:
		for step: Dictionary in body.combos[family]:
			var key := _anim_key(str(step["anim"]))
			if not lib.has_animation(key):
				lib.add_animation(key, _take(str(step["anim"]), false, true))
	_player.add_animation_library(&"aurora", lib)
	# Mesmo relogio do combate (quadros de fisica): o impacto cai no quadro certo.
	_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	_skeleton.motion_scale = _anim_motion_scale(body.idle_path)
	_player.root_node = _player.get_path_to(model)


static func _anim_key(path: String) -> StringName:
	return StringName("atk_" + path.get_file().get_basename())


## Corpo e animacoes importam com o mesmo esqueleto humanoide
## (%GeneralSkeleton, ver tools/make_mixamo_bone_map.gd), entao as trilhas
## servem direto. O quadril perde o avanco horizontal (quem move e o
## gameplay) e, nos golpes, o giro para tras: o corpo fica de lado.
static func _take(path: String, loop: bool, keep_facing: bool) -> Animation:
	var scene := (load(path) as PackedScene).instantiate()
	var src := scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var anim := src.get_animation(src.get_animation_list()[0]).duplicate(true) as Animation
	scene.free()
	for t: int in anim.get_track_count():
		var bone := anim.track_get_path(t).get_concatenated_subnames()
		var kind := anim.track_get_type(t)
		if bone == "Hips" and kind == Animation.TYPE_POSITION_3D:
			_lock_hips(anim, t)
		elif keep_facing and bone in TORSO and kind == Animation.TYPE_ROTATION_3D:
			_keep_facing(anim, t)
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	return anim


static func _lock_hips(anim: Animation, track: int) -> void:
	for k: int in anim.track_get_key_count(track):
		var v: Vector3 = anim.track_get_key_value(track, k)
		anim.track_set_key_value(track, k, Vector3(0.0, v.y, 0.0))


## Tira do quadril o giro em torno do eixo vertical que a animacao acumula
## depois do primeiro quadro (o golpe do Mixamo vira o corpo de costas).
static func _keep_facing(anim: Animation, track: int) -> void:
	if anim.track_get_key_count(track) == 0:
		return
	var first: Quaternion = anim.track_get_key_value(track, 0)
	var base_yaw := Basis(first).get_euler().y
	for k: int in anim.track_get_key_count(track):
		var q: Quaternion = anim.track_get_key_value(track, k)
		var yaw := Basis(q).get_euler().y - base_yaw
		anim.track_set_key_value(track, k, (Quaternion(Vector3.UP, -yaw * FACING_KEEP) * q).normalized())


## Altura do quadril no esqueleto das animacoes: as trilhas de posicao vem
## normalizadas por ela.
static func _anim_motion_scale(path: String) -> float:
	var scene := (load(path) as PackedScene).instantiate()
	var skel := scene.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var value := skel.motion_scale
	scene.free()
	return value


## Vira para a direita (1) ou esquerda (-1), sempre com a frente para a camera.
func set_facing(dir: float) -> void:
	_yaw.rotation_degrees.y = body.facing_yaw_deg * signf(dir)


func play_idle() -> void:
	_play(ANIM_IDLE, 1.0)


func play_run() -> void:
	_play(ANIM_RUN, 1.3)


## Pose de pulo/queda: um quadro da corrida, parado.
func play_air(rising: bool) -> void:
	_player.play(&"aurora/" + ANIM_RUN, BLEND)
	_player.seek(AIR_POSE_UP if rising else AIR_POSE_DOWN, true)
	_player.pause()


## Toca o golpe [param step] (um item de CharacterModelData.combos) de forma
## que o "impact" da animacao caia no primeiro quadro ativo do ataque.
func play_combo_step(step: Dictionary, attack: AttackData) -> void:
	var key := StringName("aurora/%s" % _anim_key(str(step["anim"])))
	var length := _player.get_animation(key).length
	var start := float(step.get("start", 0.0)) * length
	var impact := float(step["impact"]) * length
	var speed := (impact - start) / (attack.startup / 60.0)
	_player.play(key, 0.05, speed)
	_player.seek(start, true)


func _play(anim: StringName, speed: float) -> void:
	var full := StringName("aurora/%s" % anim)
	if _player.current_animation == full and _player.is_playing():
		return
	_player.play(full, BLEND, speed)


## Congela a animacao (hit-stop) ou solta de novo.
func set_frozen(frozen: bool) -> void:
	_player.speed_scale = 0.0 if frozen else 1.0


## Ponta e base da lamina no mundo (para o rastro). Vazio sem arma.
func blade_points() -> PackedVector3Array:
	var weapon: Node3D = _attached.get(&"weapon")
	if weapon == null:
		return PackedVector3Array()
	var xf := weapon.global_transform
	return PackedVector3Array([xf * Vector3(0, BLADE_BASE, 0), xf * Vector3(0, 1.0, 0)])


## Troca os itens visiveis para bater com [param p_appearance].
func set_appearance(p_appearance: Appearance) -> void:
	appearance = p_appearance
	for socket: StringName in _sockets:
		var want: StringName = appearance.models.get(socket, &"")
		var current: Node3D = _attached.get(socket)
		if current and current.get_meta(&"model_id", &"") == want:
			continue
		if current:
			current.queue_free()
			_attached.erase(socket)
		if want != &"":
			_attached[socket] = _attach(socket, want)


func _attach(socket: StringName, model_id: StringName) -> Node3D:
	var def := _lookup.call(model_id) as ModelVisualData
	var item := (load(def.scene_path) as PackedScene).instantiate() as Node3D
	item.set_meta(&"model_id", model_id)
	item.position = def.offset
	item.rotation_degrees = def.rotation_deg
	item.scale = Vector3.ONE * def.scale
	ToonMaterials.apply(item, def.scale * body.scale_factor())
	(_sockets[socket] as Node3D).add_child(item)
	return item


## Encaixe -> no do item montado (para testes e capturas).
func attached_items() -> Dictionary:
	return _attached.duplicate()


func animation_player() -> AnimationPlayer:
	return _player
