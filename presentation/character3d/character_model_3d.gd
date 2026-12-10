## Visual 3D de um personagem: corpo com esqueleto, encaixes nos ossos e
## animacoes. Recebe a aparencia so por IDs (Appearance) e monta o resto.
class_name CharacterModel3D
extends Node3D

signal attack_finished

const ANIM_IDLE := &"idle"
const ANIM_RUN := &"run"
const BLEND := 0.12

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
	lib.add_animation(ANIM_IDLE, _take(body.idle_path, true))
	lib.add_animation(ANIM_RUN, _take(body.run_path, true))
	for family: StringName in body.attack_paths:
		lib.add_animation(_attack_name(family), _take(str(body.attack_paths[family]), false))
	_player.add_animation_library(&"aurora", lib)
	_player.animation_finished.connect(_on_animation_finished)
	_skeleton.motion_scale = _anim_motion_scale(body.idle_path)
	_player.root_node = _player.get_path_to(model)


## Corpo e animacoes importam com o mesmo esqueleto humanoide
## (%GeneralSkeleton, ver tools/make_mixamo_bone_map.gd), entao as trilhas
## servem direto. So o quadril perde o avanco horizontal: golpes do Mixamo
## andam para frente, e quem move o personagem e o gameplay.
static func _take(path: String, loop: bool) -> Animation:
	var scene := (load(path) as PackedScene).instantiate()
	var src := scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var anim := src.get_animation(src.get_animation_list()[0]).duplicate(true) as Animation
	scene.free()
	for t: int in anim.get_track_count():
		if anim.track_get_path(t) == NodePath("%GeneralSkeleton:Hips") and anim.track_get_type(t) == Animation.TYPE_POSITION_3D:
			_lock_hips(anim, t)
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	return anim


static func _lock_hips(anim: Animation, track: int) -> void:
	for k: int in anim.track_get_key_count(track):
		var v: Vector3 = anim.track_get_key_value(track, k)
		anim.track_set_key_value(track, k, Vector3(0.0, v.y, 0.0))


## Altura do quadril no esqueleto das animacoes: as trilhas de posicao vem
## normalizadas por ela.
static func _anim_motion_scale(path: String) -> float:
	var scene := (load(path) as PackedScene).instantiate()
	var skel := scene.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var value := skel.motion_scale
	scene.free()
	return value


static func _attack_name(family: StringName) -> StringName:
	return StringName("attack_%s" % family)


## Vira para a direita (1) ou esquerda (-1), sempre com a frente para a camera.
func set_facing(dir: float) -> void:
	_yaw.rotation_degrees.y = body.facing_yaw_deg * signf(dir)


func play_idle() -> void:
	_play(ANIM_IDLE)


func play_run() -> void:
	_play(ANIM_RUN)


func play_attack() -> void:
	var family := appearance.weapon_family if appearance.weapon_family != &"" else body.default_family
	_play(_attack_name(family), true)


func is_attacking() -> bool:
	return String(_player.current_animation).contains("attack_")


func _play(anim: StringName, restart: bool = false) -> void:
	var full := StringName("aurora/%s" % anim)
	if _player.current_animation == full and not restart:
		return
	_player.play(full, BLEND)
	if restart:
		_player.seek(0.0, true)


func _on_animation_finished(anim: StringName) -> void:
	if String(anim).contains("attack_"):
		attack_finished.emit()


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
