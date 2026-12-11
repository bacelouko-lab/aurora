## Esqueleto do Aprendiz desenhado por codigo: ossos (RigPart) montados em
## hierarquia, pose aplicada por angulos (RigPose), squash and stretch na raiz,
## aba de tras da tunica com fisica de pano (corda de Verlet) e piscar
## branco por shader. Membros do lado de tras ficam um pouco mais escuros.
## A origem e o ponto entre os pes, no chao.
class_name ApprenticeRig
extends Node2D

const HIP_REST := Vector2(0, -99)
const Z_BASE := 10
const FLASH_SHADER := preload("res://presentation/procedural/shaders/flash.gdshader")
const CLOTH_SEGMENTS := 5
const CLOTH_SEGMENT_LENGTH := 7.0
const BACK_TINT := Color(0.84, 0.8, 0.79)

var look := ApprenticeLook.new()
var bones: Dictionary[StringName, RigPart] = {}
var pose := RigPose.new()
## Onde a aba de pano sai do tronco (local do tronco, costas na cintura).
var cloth_knot := Vector2(-11, -4)

var _cloth: PackedVector2Array = []      # pontos globais da corda
var _cloth_prev: PackedVector2Array = []
var _cloth_node: Node2D
## Recebe o squash and stretch (a raiz fica livre para espelhar e escalar).
var _body := Node2D.new()
var _material := ShaderMaterial.new()


func _init() -> void:
	_material.shader = FLASH_SHADER
	material = _material
	_build()
	apply_pose(pose)


func _build() -> void:
	_body.name = "Body"
	_body.use_parent_material = true
	add_child(_body)
	var hip := _bone(&"hip", _body, HIP_REST, Callable(), 0)
	_limb_leg(&"b", hip, Vector2(-6, 2), 1)
	_limb_leg(&"f", hip, Vector2(5, 2), 2)
	_bone(&"shorts", hip, Vector2.ZERO, look.paint_shorts, 3)
	var torso := _bone(&"torso", hip, Vector2.ZERO, look.paint_torso, 4)
	_limb_arm(&"b", torso, Vector2(-4, -50), 0)
	_cloth_node = Node2D.new()
	_cloth_node.name = "Cloth"
	_cloth_node.z_as_relative = false
	_cloth_node.z_index = Z_BASE - 1
	_cloth_node.use_parent_material = true
	_cloth_node.draw.connect(_draw_cloth)
	_body.add_child(_cloth_node)
	_bone(&"head", torso, Vector2(3, -60), look.paint_head, 6)
	_limb_arm(&"f", torso, Vector2(5, -50), 7)


func _bone(id: StringName, parent: Node2D, pos: Vector2, painter: Callable, z: int) -> RigPart:
	var b := RigPart.new(String(id), painter, Z_BASE + z)
	b.position = pos
	parent.add_child(b)
	bones[id] = b
	return b


func _limb_arm(side: StringName, torso: Node2D, shoulder: Vector2, z: int) -> void:
	var upper := _bone(StringName("arm_%s" % side), torso, shoulder, look.paint_upper_arm, z)
	var lower := _bone(StringName("forearm_%s" % side), upper, Vector2(0, ApprenticeLook.UPPER_ARM), look.paint_forearm, z)
	if side == &"f":
		_bone(&"sword", lower, Vector2(3, ApprenticeLook.FOREARM + 8), look.paint_sword, z + 1)
		_bone(&"hand_f", lower, Vector2(0, ApprenticeLook.FOREARM), look.paint_hand, z + 2)
	else:
		var hand := _bone(&"hand_b", lower, Vector2(0, ApprenticeLook.FOREARM), look.paint_hand, z)
		for b: RigPart in [upper, lower, hand]:
			b.self_modulate = BACK_TINT


func _limb_leg(side: StringName, hip: Node2D, at: Vector2, z: int) -> void:
	var thigh := _bone(StringName("thigh_%s" % side), hip, at, look.paint_thigh, z)
	var shin := _bone(StringName("shin_%s" % side), thigh, Vector2(0, ApprenticeLook.THIGH), look.paint_shin, z)
	var foot := _bone(StringName("foot_%s" % side), shin, Vector2(0, ApprenticeLook.SHIN), look.paint_foot, z)
	if side == &"b":
		for b: RigPart in [thigh, shin, foot]:
			b.self_modulate = BACK_TINT


## Aplica a pose aos ossos (rotacoes locais) e o squash na raiz.
func apply_pose(p: RigPose) -> void:
	pose = p
	var hip := bones[&"hip"]
	hip.position = HIP_REST + Vector2(p.v[&"x"], p.v[&"y"])
	hip.rotation = deg_to_rad(p.v[&"rot"])
	bones[&"torso"].rotation = deg_to_rad(p.v[&"torso"])
	bones[&"head"].rotation = deg_to_rad(p.v[&"head"])
	bones[&"arm_f"].rotation = -deg_to_rad(p.v[&"sh_f"])
	bones[&"forearm_f"].rotation = -deg_to_rad(p.v[&"el_f"])
	bones[&"sword"].rotation = -deg_to_rad(p.v[&"wr_f"])
	bones[&"arm_b"].rotation = -deg_to_rad(p.v[&"sh_b"])
	bones[&"forearm_b"].rotation = -deg_to_rad(p.v[&"el_b"])
	bones[&"thigh_f"].rotation = -deg_to_rad(p.v[&"hip_f"])
	bones[&"shin_f"].rotation = deg_to_rad(p.v[&"kn_f"])
	bones[&"thigh_b"].rotation = -deg_to_rad(p.v[&"hip_b"])
	bones[&"shin_b"].rotation = deg_to_rad(p.v[&"kn_b"])
	# Pe sempre perto de reto no chao (compensa coxa + canela).
	bones[&"foot_f"].rotation = deg_to_rad(p.v[&"hip_f"] - p.v[&"kn_f"]) * 0.8
	bones[&"foot_b"].rotation = deg_to_rad(p.v[&"hip_b"] - p.v[&"kn_b"]) * 0.8
	var s := clampf(p.v[&"sq"], -0.5, 0.5)
	_body.scale = Vector2(1.0 - s * 0.6, 1.0 + s)


func set_facing(dir: float) -> void:
	scale.x = absf(scale.x) * (1.0 if dir >= 0.0 else -1.0)


func set_flash(amount: float, color: Color = Color.WHITE) -> void:
	_material.set_shader_parameter(&"flash", clampf(amount, 0.0, 1.0))
	_material.set_shader_parameter(&"flash_color", color)


func redraw_all() -> void:
	for b: RigPart in bones.values():
		b.queue_redraw()
	_cloth_node.queue_redraw()


## Cabo e ponta da espada em coordenadas globais.
func sword_segment() -> PackedVector2Array:
	var xf := bones[&"sword"].get_global_transform()
	return PackedVector2Array([xf * Vector2(0, 14), xf * Vector2(0, ApprenticeLook.SWORD_LENGTH)])


## Pontos do pe de tras e da frente (para poeira de passos).
func foot_position(side: StringName) -> Vector2:
	return bones[StringName("foot_%s" % side)].get_global_transform() * Vector2(6, ApprenticeLook.ANKLE)


# --- Aba da tunica (corda com integracao de Verlet) --------------------------

func step_cloth(delta: float, wind: Vector2) -> void:
	var knot := bones[&"torso"].get_global_transform() * cloth_knot
	var back := -signf(get_global_transform().x.x) * Vector2.RIGHT
	if _cloth.size() != CLOTH_SEGMENTS:
		_cloth.resize(CLOTH_SEGMENTS)
		_cloth_prev.resize(CLOTH_SEGMENTS)
		for i in CLOTH_SEGMENTS:
			_cloth[i] = knot + Vector2.DOWN * CLOTH_SEGMENT_LENGTH * i
			_cloth_prev[i] = _cloth[i]
	var gravity := Vector2(0, 900) + wind
	_cloth[0] = knot
	for i in range(1, CLOTH_SEGMENTS):
		var cur := _cloth[i]
		var vel := (cur - _cloth_prev[i]) * 0.88
		_cloth_prev[i] = cur
		_cloth[i] = cur + vel + (gravity + back * 120.0) * delta * delta
	for _iter in 3:
		_cloth[0] = knot
		for i in range(1, CLOTH_SEGMENTS):
			var d := _cloth[i] - _cloth[i - 1]
			var len := d.length()
			if len > 0.001:
				_cloth[i] = _cloth[i - 1] + d / len * CLOTH_SEGMENT_LENGTH
	_cloth_node.queue_redraw()


func _draw_cloth() -> void:
	if _cloth.size() < 2 or not look.show_cloth:
		return
	var inv := _cloth_node.get_global_transform().affine_inverse()
	var pts := PackedVector2Array()
	for p in _cloth:
		pts.append(inv * p)
	ApprenticeLook.paint_cloth(_cloth_node, pts)