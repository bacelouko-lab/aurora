## Visual do personagem montado com Skeleton2D + Bone2D e pecas rigidas
## (Art Bible): corpo, cabelo com cor por shader, Topo, arma e Costa.
## Animacao procedural (parado, correr, pular, atacar, dash, esquiva, dano)
## lendo o estado do Player. So mostra; nunca altera regras.
class_name CharacterVisual
extends Node2D

## Escala da arte 2x para o jogo (~200 px de altura).
const ART_SCALE := 0.5
const BODY_DIR := "res://art/char/body_%s/"
const HAIR_PATH := "res://art/char/hair/%s_%d_%s.png"
## Paletas de cor do cabelo (sombra, meio, luz). Indice 0 = arte original.
const HAIR_PALETTES := [
	[],
	[Color(0.70, 0.48, 0.18), Color(0.93, 0.76, 0.40), Color(1.0, 0.94, 0.70)],
	[Color(0.04, 0.04, 0.08), Color(0.09, 0.10, 0.18), Color(0.22, 0.26, 0.42)],
]
## Topo da imagem do cabelo (frente, tras) em pixels da arte 2x; x do centro.
const HAIR_FRONT_TOP := Vector2(4, -433)
const HAIR_BACK_TOP := Vector2(-13, -423)

## Ossos: nome -> [pai, junta no mundo em pose de descanso (arte 2x, pes em 0,0)].
const BONES := {
	&"pelvis": [&"", Vector2(0, -150)],
	&"torso": [&"pelvis", Vector2(0, -190)],
	&"head": [&"torso", Vector2(4, -262)],
	&"arm_f_upper": [&"torso", Vector2(-24, -241)],
	&"arm_f_fore": [&"arm_f_upper", Vector2(-26, -199)],
	&"arm_f_hand": [&"arm_f_fore", Vector2(-26, -146)],
	&"arm_b_upper": [&"torso", Vector2(22, -241)],
	&"arm_b_fore": [&"arm_b_upper", Vector2(24, -197)],
	&"arm_b_hand": [&"arm_b_fore", Vector2(24, -146)],
	&"leg_f_thigh": [&"pelvis", Vector2(-22, -140)],
	&"leg_f_shin": [&"leg_f_thigh", Vector2(-22, -106)],
	&"leg_f_boot": [&"leg_f_shin", Vector2(-22, -70)],
	&"leg_b_thigh": [&"pelvis", Vector2(22, -140)],
	&"leg_b_shin": [&"leg_b_thigh", Vector2(24, -106)],
	&"leg_b_boot": [&"leg_b_shin", Vector2(24, -70)],
}
## Pecas do corpo: nome -> [osso, arquivo, centro no mundo, camada].
## Vista 3/4 olhando para a direita: o braco e a perna "da frente" (mais perto
## da camera) ficam do lado esquerdo do corpo, por cima; os "de tras", a direita.
## Camadas (Art Bible): Costa tras 0, cabelo tras 10, braco/perna de tras 20,
## arma de tras 30, corpo 40, cabelo frente 60, Topo 70, Costa frente 80,
## braco/perna da frente 88-92, arma 91, VFX 100. O tronco nao tem manga: cada
## manga e uma peca presa ao braco, com uma tampa que entra sob o ombro do
## tronco. O braco da frente inteiro fica na frente do tronco: antebraco 43,
## braco 44 (a pele extra cobre o cotovelo) e manga 45, abaixo da cabeca (46).
## O ombro do tronco (recorte com borda suave) vai por cima de tudo isso (47)
## para esconder a junta da manga; a manga mistura tronco (tampa) e braco.
## Pecas _v2: membros com a ponta de baixo aberta e ~15 px a mais de pele, que
## ficam por cima da peca seguinte (z maior) para esconder o contorno da junta.
const PARTS := {
	&"arm_b_upper": [&"arm_b_upper", "braco_back", Vector2(22, -217), 20],
	&"arm_b_fore": [&"arm_b_fore", "antebraco_back", Vector2(24, -164.5), 19],
	&"arm_b_hand": [&"arm_b_hand", "mao_back", Vector2(24, -126), 22],
	&"sleeve_b": [&"arm_b_upper", "manga_back", Vector2(22, -236), 21],
	&"leg_b_thigh": [&"leg_b_thigh", "coxa_back", Vector2(22, -116.5), 21],
	&"leg_b_shin": [&"leg_b_shin", "canela_back", Vector2(24, -88), 20],
	&"leg_b_boot": [&"leg_b_boot", "bota_back", Vector2(30, -48), 21],
	&"leg_f_thigh": [&"leg_f_thigh", "coxa_front", Vector2(-22, -116.5), 37],
	&"torso": [&"torso", "tronco", Vector2(3, -226), 40],
	&"hip": [&"pelvis", "quadril_calcao", Vector2(0, -151), 41],
	&"head": [&"head", "cabeca", Vector2(6, -324), 46],
	&"leg_f_shin": [&"leg_f_shin", "canela_front", Vector2(-22, -87.5), 36],
	&"leg_f_boot": [&"leg_f_boot", "bota_front", Vector2(-12, -47), 89],
	&"arm_f_upper": [&"arm_f_upper", "braco_front", Vector2(-24, -218.5), 44],
	&"sleeve_f": [&"arm_f_upper", "manga_front", Vector2(-24, -236), 45],
	&"shoulder_f": [&"torso", "ombro_front", Vector2(3, -226), 47],
	&"arm_f_fore": [&"arm_f_fore", "antebraco_front", Vector2(-26, -166), 43],
	&"arm_f_hand": [&"arm_f_hand", "mao_front", Vector2(-26, -128), 92],
}
## O corpo feminino troca cabeca, tronco (que ja tem o cinto) e mangas.
const FEMALE_OVERRIDES := {
	&"torso": [Vector2(3.5, -207), 42],
	&"head": [Vector2(6, -324), 46],
	&"sleeve_f": [Vector2(-24, -232), 45],
	&"sleeve_b": [Vector2(22, -232), 21],
	&"shoulder_f": [Vector2(3.5, -207), 47],
}
## Pecas que dobram (malha com pesos em vez de recorte rigido):
## peca -> [osso de cima, osso de baixo]. Perto da junta (a origem do osso de
## baixo) os vertices das duas pecas misturam os dois ossos, entao cotovelo,
## joelho e cintura dobram como borracha e a sobreposicao continua colada.
const SKINNED := {
	&"arm_f_upper": [&"arm_f_upper", &"arm_f_fore"],
	&"arm_f_fore": [&"arm_f_upper", &"arm_f_fore"],
	&"arm_b_upper": [&"arm_b_upper", &"arm_b_fore"],
	&"arm_b_fore": [&"arm_b_upper", &"arm_b_fore"],
	&"leg_f_thigh": [&"leg_f_thigh", &"leg_f_shin"],
	&"leg_f_shin": [&"leg_f_thigh", &"leg_f_shin"],
	&"leg_b_thigh": [&"leg_b_thigh", &"leg_b_shin"],
	&"leg_b_shin": [&"leg_b_thigh", &"leg_b_shin"],
	&"torso": [&"torso", &"pelvis"],
	&"sleeve_f": [&"torso", &"arm_f_upper"],
	&"sleeve_b": [&"torso", &"arm_b_upper"],
}
## Meia altura da faixa de mistura em volta da junta (px da arte 2x).
const BLEND_HALF := 14.0
const BLEND_HALF_TORSO := 22.0
## Espaco entre as linhas de vertices da malha (px da arte 2x).
const MESH_STEP := 8.0

## Onde cada equipamento visivel prende: [osso, ponto da pega no mundo, camada].
const WEAPON_GRIP := Vector2(-26, -128)
const TOP_CENTER := Vector2(-2, -352)

var player: Node2D
var body: StringName = &"m"
var hair_style: int = 1
var hair_color: int = 0

var _rig := Skeleton2D.new()
var _bones: Dictionary = {}       # StringName -> Bone2D
var _sprites: Dictionary = {}     # StringName -> Sprite2D (pecas rigidas)
var _polys: Dictionary = {}       # StringName -> Polygon2D (pecas que dobram)
var _rest: Dictionary = {}        # StringName -> Vector2 (posicao local de descanso)
var _hair_front := Sprite2D.new()
var _hair_back := Sprite2D.new()
var _weapon := Sprite2D.new()
var _top := Sprite2D.new()
var _hair_material := ShaderMaterial.new()
var _hides_hair: int = 0
var _anim := CharacterAnimator.new()


func _init(p_player: Node2D = null) -> void:
	player = p_player


func _ready() -> void:
	add_child(ContactShadow.new(Vector2(34, 8)))
	_rig.scale = Vector2(ART_SCALE, ART_SCALE)
	_rig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_rig)
	_build_bones()
	_build_parts()
	_hair_material.shader = preload("res://presentation/character/hair_recolor.gdshader")
	_attach(_hair_back, &"head", 10)
	_attach(_hair_front, &"head", 60)
	_attach(_top, &"head", 70)
	_attach(_weapon, &"arm_f_hand", 91)
	_hair_front.material = _hair_material
	_hair_back.material = _hair_material
	_anim.setup(_bones, _rest, _rig, _build_ik_targets())
	apply_appearance(body, hair_style, hair_color)


func _build_bones() -> void:
	for name: StringName in BONES:
		var bone := Bone2D.new()
		bone.name = String(name)
		bone.set_autocalculate_length_and_angle(false)
		bone.set_length(20.0)
		var parent: StringName = BONES[name][0]
		var joint: Vector2 = BONES[name][1]
		var parent_joint: Vector2 = BONES[parent][1] if parent != &"" else Vector2.ZERO
		bone.position = joint - parent_joint
		bone.rest = Transform2D(0.0, bone.position)
		_rest[name] = bone.position
		(_bones[parent] as Node if parent != &"" else _rig as Node).add_child(bone)
		_bones[name] = bone


func _build_parts() -> void:
	for name: StringName in PARTS:
		if SKINNED.has(name):
			var poly := Polygon2D.new()
			poly.name = "mesh_" + String(name)
			_rig.add_child(poly)
			poly.skeleton = poly.get_path_to(_rig)
			_polys[name] = poly
			continue
		var s := Sprite2D.new()
		s.name = "spr_" + String(name)
		var bone: StringName = PARTS[name][0]
		s.position = (PARTS[name][2] as Vector2) - (BONES[bone][1] as Vector2)
		s.z_index = PARTS[name][3]
		(_bones[bone] as Node).add_child(s)
		_sprites[name] = s


## Alvos de IK (Marker2D) de cada mao e pe, filhos do esqueleto: o animador
## move estes pontos e os membros seguem. Podem ser animados por fora.
func _build_ik_targets() -> Dictionary:
	var targets := {}
	for key: StringName in CharacterAnimator.LIMBS:
		var m := Marker2D.new()
		m.name = String(key)
		m.gizmo_extents = 12.0
		_rig.add_child(m)
		targets[key] = m
	return targets


func _attach(s: Sprite2D, bone: StringName, z: int) -> void:
	s.z_index = z
	(_bones[bone] as Node).add_child(s)


## Corpo ("m"/"f"), estilo de cabelo (1-3) e cor (indice da paleta).
func apply_appearance(p_body: StringName, p_hair: int, p_color: int) -> void:
	body = p_body
	hair_style = clampi(p_hair, 1, 3)
	hair_color = clampi(p_color, 0, HAIR_PALETTES.size() - 1)
	if _sprites.is_empty():
		return
	for name: StringName in PARTS:
		var file: String = PARTS[name][1]
		var center: Vector2 = PARTS[name][2]
		var z: int = PARTS[name][3]
		var dir := BODY_DIR % "m"
		if body == &"f" and FEMALE_OVERRIDES.has(name):
			dir = BODY_DIR % "f"
			center = FEMALE_OVERRIDES[name][0]
			z = FEMALE_OVERRIDES[name][1]
		var tex := load(dir + file + ".png") as Texture2D
		if _polys.has(name):
			_build_mesh(_polys[name], name, tex, center, z)
			continue
		var s: Sprite2D = _sprites[name]
		s.texture = tex
		s.position = center - (BONES[PARTS[name][0]][1] as Vector2)
		s.z_index = z
	_set_hair_textures()
	_apply_hair_color()


## Malha em grade sobre a peca (coordenadas do esqueleto), com pesos de dois
## ossos que se misturam na faixa em volta da junta.
func _build_mesh(poly: Polygon2D, name: StringName, tex: Texture2D, center: Vector2, z: int) -> void:
	poly.texture = tex
	poly.z_index = z
	poly.clear_bones()
	var size := tex.get_size()
	var cols := 3
	var rows := maxi(2, ceili(size.y / MESH_STEP))
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for r: int in rows + 1:
		for c: int in cols + 1:
			var uv := Vector2(size.x * c / cols, size.y * r / rows)
			uvs.append(uv)
			verts.append(center - size / 2.0 + uv)
	var quads: Array = []
	for r: int in rows:
		for c: int in cols:
			var i := r * (cols + 1) + c
			quads.append(PackedInt32Array([i, i + 1, i + cols + 2, i + cols + 1]))
	poly.polygon = verts
	poly.uv = uvs
	poly.polygons = quads
	_set_mesh_weights(poly, name, verts)


func _set_mesh_weights(poly: Polygon2D, name: StringName, verts: PackedVector2Array) -> void:
	var upper: StringName = SKINNED[name][0]
	var lower: StringName = SKINNED[name][1]
	# Junta: a origem do osso de baixo; no tronco o "de baixo" e a pelve, pai do
	# tronco, entao a junta e a origem do proprio tronco.
	var joint_bone: StringName = &"torso" if name == &"torso" else lower
	var joint_y: float = (BONES[joint_bone][1] as Vector2).y
	var half := BLEND_HALF_TORSO if name == &"torso" else BLEND_HALF
	var w_up := PackedFloat32Array()
	var w_low := PackedFloat32Array()
	for v: Vector2 in verts:
		var t := smoothstep(joint_y - half, joint_y + half, v.y)
		w_up.append(1.0 - t)
		w_low.append(t)
	poly.add_bone(_rig.get_path_to(_bones[upper]), w_up)
	poly.add_bone(_rig.get_path_to(_bones[lower]), w_low)


func _set_hair_textures() -> void:
	var head_joint: Vector2 = BONES[&"head"][1]
	for pair: Array in [[_hair_front, "front", HAIR_FRONT_TOP], [_hair_back, "back", HAIR_BACK_TOP]]:
		var s: Sprite2D = pair[0]
		s.texture = load(HAIR_PATH % [String(body), hair_style, pair[1]]) as Texture2D
		s.centered = false
		var top: Vector2 = pair[2]
		if s.texture:
			s.offset = Vector2(-s.texture.get_width() / 2.0, 0.0)
		s.position = top - head_joint
	_update_hair_visibility()


func _apply_hair_color() -> void:
	var pal: Array = HAIR_PALETTES[hair_color]
	_hair_material.set_shader_parameter(&"enabled", not pal.is_empty())
	if not pal.is_empty():
		_hair_material.set_shader_parameter(&"shadow_color", pal[0])
		_hair_material.set_shader_parameter(&"mid_color", pal[1])
		_hair_material.set_shader_parameter(&"light_color", pal[2])


## Troca o visual de um slot visivel (arma, Topo, Costa) pelo visual_id do item.
## visual_id vazio = sem item. [param hides_hair]: 0 nenhum, 1 parcial, 2 total.
func set_slot_visual(slot: Equipment.Slot, visual_id: StringName, hides_hair: int = 0) -> void:
	match slot:
		Equipment.Slot.WEAPON:
			_weapon.texture = _equip_texture(visual_id, true)
			_weapon.position = _weapon_offset()
		Equipment.Slot.HEAD:
			_top.texture = _equip_texture(visual_id, false)
			_top.position = TOP_CENTER - (BONES[&"head"][1] as Vector2)
			_hides_hair = hides_hair if visual_id != &"" else 0
			_update_hair_visibility()


func _weapon_offset() -> Vector2:
	if _weapon.texture == null:
		return Vector2.ZERO
	# A pega fica no terco esquerdo da imagem (cabo), a lamina para a frente.
	return Vector2(_weapon.texture.get_width() * 0.5 - 18.0, 0.0) + (WEAPON_GRIP - (BONES[&"arm_f_hand"][1] as Vector2))


func _equip_texture(visual_id: StringName, is_weapon: bool) -> Texture2D:
	if visual_id == &"":
		return null
	var kind := String(visual_id).get_slice(".", 0)
	var file := String(visual_id).get_slice(".", 1)
	var path := "res://art/equip/%s/%s.png" % [kind, file]
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return _placeholder_weapon() if is_weapon else null


## Arma sem arte ainda: uma lamina simples, para nao ficar de mao vazia.
func _placeholder_weapon() -> Texture2D:
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.45, 0.3, 0.15), Color(0.45, 0.3, 0.15), Color(0.85, 0.85, 0.9), Color(0.95, 0.95, 1.0)])
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.26, 1.0])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 130
	t.height = 18
	return t


func _update_hair_visibility() -> void:
	# Parcial: some o cabelo da frente que ficaria por cima do chapeu.
	_hair_front.visible = _hides_hair == 0
	_hair_back.visible = _hides_hair < 2


## Atualiza tudo a partir do personagem salvo.
func apply_character(c: CharacterData) -> void:
	apply_appearance(c.body, c.hair, c.hair_color)
	for slot: Equipment.Slot in [Equipment.Slot.WEAPON, Equipment.Slot.HEAD, Equipment.Slot.BACK]:
		var item := c.equipment.get_item(slot)
		var def: ItemData = DataRegistry.get_item(item.base_id) if item else null
		set_slot_visual(slot, def.visual_id if def else &"", def.hides_hair if def else 0)


func _process(delta: float) -> void:
	if player == null:
		return
	var facing: float = player.get(&"facing")
	scale.x = -1.0 if facing < 0.0 else 1.0
	_anim.update(player, delta)
	_rig.scale = Vector2(ART_SCALE * _anim.squash.x, ART_SCALE * _anim.squash.y)
	modulate.a = _anim.alpha
