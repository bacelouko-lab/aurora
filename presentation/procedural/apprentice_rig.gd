## Esqueleto do Aprendiz desenhado por codigo: ossos (RigPart) montados em
## hierarquia, pose aplicada por angulos (RigPose), squash and stretch na raiz,
## faixa da testa com fisica de corda e piscar branco por shader.
## A origem e o ponto entre os pes, no chao.
class_name ApprenticeRig
extends Node2D

const HIP_REST := Vector2(0, -58)
const Z_BASE := 10
const FLASH_SHADER := preload("res://presentation/procedural/shaders/flash.gdshader")
const BAND_SEGMENTS := 6
const BAND_SEGMENT_LENGTH := 9.0

var look := ApprenticeLook.new()
var bones: Dictionary[StringName, RigPart] = {}
var pose := RigPose.new()
## Ponto da cabeca onde a faixa e amarrada (local da cabeca).
var band_knot := Vector2(-28, -42)

var _band: PackedVector2Array = []      # pontos globais da corda
var _band_prev: PackedVector2Array = []
var _band_node: Node2D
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
	_limb_arm(&"b", torso, Vector2(-6, -36), 0)
	_band_node = Node2D.new()
	_band_node.name = "Band"
	_band_node.z_as_relative = false
	_band_node.z_index = Z_BASE + 5
	_band_node.use_parent_material = true
	_band_node.draw.connect(_draw_band)
	_body.add_child(_band_node)
	_bone(&"head", torso, Vector2(2, -44), look.paint_head, 6)
	_limb_arm(&"f", torso, Vector2(4, -36), 7)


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
		_bone(&"sword", lower, Vector2(0, ApprenticeLook.FOREARM + 2), look.paint_sword, z + 1)
		_bone(&"hand_f", lower, Vector2(0, ApprenticeLook.FOREARM), look.paint_hand, z + 2)
	else:
		_bone(&"hand_b", lower, Vector2(0, ApprenticeLook.FOREARM), look.paint_hand, z)


func _limb_leg(side: StringName, hip: Node2D, at: Vector2, z: int) -> void:
	var thigh := _bone(StringName("thigh_%s" % side), hip, at, look.paint_thigh, z)
	var shin := _bone(StringName("shin_%s" % side), thigh, Vector2(0, ApprenticeLook.THIGH), look.paint_shin, z)
	_bone(StringName("foot_%s" % side), shin, Vector2(0, ApprenticeLook.SHIN), look.paint_foot, z)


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
	_band_node.queue_redraw()


## Cabo e ponta da espada em coordenadas globais.
func sword_segment() -> PackedVector2Array:
	var xf := bones[&"sword"].get_global_transform()
	return PackedVector2Array([xf * Vector2(0, 14), xf * Vector2(0, ApprenticeLook.SWORD_LENGTH)])


## Pontos do pe de tras e da frente (para poeira de passos).
func foot_position(side: StringName) -> Vector2:
	return bones[StringName("foot_%s" % side)].get_global_transform() * Vector2(4, 6)


# --- Faixa (corda com integracao de Verlet) ----------------------------------

func step_band(delta: float, wind: Vector2) -> void:
	var knot := bones[&"head"].get_global_transform() * band_knot
	var back := -signf(get_global_transform().x.x) * Vector2.RIGHT
	if _band.size() != BAND_SEGMENTS:
		_band.resize(BAND_SEGMENTS)
		_band_prev.resize(BAND_SEGMENTS)
		for i in BAND_SEGMENTS:
			_band[i] = knot + back * BAND_SEGMENT_LENGTH * i
			_band_prev[i] = _band[i]
	var gravity := Vector2(0, 900) + wind
	_band[0] = knot
	for i in range(1, BAND_SEGMENTS):
		var cur := _band[i]
		var vel := (cur - _band_prev[i]) * 0.9
		_band_prev[i] = cur
		_band[i] = cur + vel + (gravity + back * 260.0) * delta * delta
	for _iter in 3:
		_band[0] = knot
		for i in range(1, BAND_SEGMENTS):
			var d := _band[i] - _band[i - 1]
			var len := d.length()
			if len > 0.001:
				_band[i] = _band[i - 1] + d / len * BAND_SEGMENT_LENGTH
	_band_node.queue_redraw()


func _draw_band() -> void:
	if _band.size() < 2 or not look.show_band:
		return
	var inv := _band_node.get_global_transform().affine_inverse()
	var main := PackedVector2Array()
	var second := PackedVector2Array()
	for i in _band.size():
		var p := inv * _band[i]
		main.append(p)
		second.append(p + Vector2(0, 7 + i * 1.5).rotated(-0.25 * i / float(_band.size())))
	VectorDraw.draw_stroke(_band_node, second, ApprenticeLook.BAND_SHADE, 6.0, 2.5)
	VectorDraw.draw_stroke(_band_node, main, ApprenticeLook.BAND, 7.0, 2.5)
