## Boneco de treino 3D feito de primitivas com o mesmo toon do personagem.
## Leva golpes (grupo "hurtable3d"), pisca, balanca e mostra o empurrao.
## Numeros de vida e defesa vem de enemy.training_dummy.
class_name TrainingDummy3D
extends Node3D

signal hit(result: DamageFormula.Result)

const DATA_ID := &"enemy.training_dummy"
const WIDTH := 0.7
const HEIGHT := 1.6
const SPRING := 160.0
const DAMPING := 9.0

var stats := DerivedStats.new()
var _pivot := Node3D.new()
var _mats: Array[ShaderMaterial] = []
var _tilt := 0.0
var _tilt_vel := 0.0
var _slide := 0.0
var _slide_vel := 0.0
var _flash := 0.0
var _knockback_scale := 1.0


func _ready() -> void:
	add_to_group(&"hurtable3d")
	var data := DataRegistry.get_data(DATA_ID) as EnemyData
	if data:
		stats.max_hp = data.max_hp
		stats.defense = data.defense
		_knockback_scale = data.knockback_scale
	add_child(_pivot)
	_build()


func _build() -> void:
	var wood := Color(0.55, 0.34, 0.18)
	var straw := Color(0.93, 0.78, 0.45)
	var rope := Color(0.72, 0.45, 0.25)
	_part(_cyl(0.07, 1.0), Vector3(0, 0.5, 0), Vector3.ZERO, wood)
	_part(_cyl(0.32, 0.1), Vector3(0, 0.05, 0), Vector3.ZERO, wood, self)
	_part(_capsule(0.27, 0.75), Vector3(0, 1.0, 0), Vector3.ZERO, straw)
	_part(_cyl(0.28, 0.06), Vector3(0, 0.82, 0), Vector3.ZERO, rope)
	_part(_cyl(0.28, 0.06), Vector3(0, 1.18, 0), Vector3.ZERO, rope)
	_part(_cyl(0.05, 0.9), Vector3(0, 1.12, 0), Vector3(0, 0, 90), wood)
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.4
	_part(head, Vector3(0, 1.55, 0), Vector3.ZERO, straw)


func _part(mesh: Mesh, pos: Vector3, rot: Vector3, color: Color, parent: Node3D = null) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.position = pos
	m.rotation_degrees = rot
	var mat := ToonMaterials.make_color(color, 1.0)
	m.material_override = mat
	_mats.append(mat)
	(parent if parent else _pivot).add_child(m)


static func _cyl(radius: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	return c


static func _capsule(radius: float, height: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = radius
	c.height = height
	return c


## Corpo no plano X/Y, em metros (para as hitboxes).
func body_rect() -> Rect2:
	return Rect2(position.x - WIDTH * 0.5, position.y, WIDTH, HEIGHT)


func take_hit(attack: AttackData, dir: float, result: DamageFormula.Result, ppm: float) -> void:
	var push := attack.push.x / ppm * _knockback_scale
	_tilt_vel += -dir * (1.6 + push * 0.8)
	_slide_vel += dir * push * 1.5
	_flash = 1.0
	hit.emit(result)


func _process(delta: float) -> void:
	_tilt_vel += (-SPRING * _tilt - DAMPING * _tilt_vel) * delta
	_tilt += _tilt_vel * delta
	_slide_vel += (-SPRING * 0.25 * _slide - DAMPING * _slide_vel) * delta
	_slide += _slide_vel * delta
	_pivot.rotation.z = clampf(_tilt, -0.45, 0.45)
	_pivot.position.x = _slide
	_flash = maxf(0.0, _flash - delta * 8.0)
	for m: ShaderMaterial in _mats:
		m.set_shader_parameter(&"flash", _flash)
