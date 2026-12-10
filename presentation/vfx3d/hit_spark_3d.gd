## Impacto do golpe: clarao, corte cruzado e faiscas. Some sozinho.
class_name HitSpark3D
extends Node3D

const LIFE := 0.28

var strength: float = 1.0
var _age := 0.0
var _flash: MeshInstance3D
var _slash: MeshInstance3D


static func spawn(parent: Node, at: Vector3, p_strength: float, dir: float) -> HitSpark3D:
	var fx := HitSpark3D.new()
	fx.strength = p_strength
	parent.add_child(fx)
	fx.global_position = at
	fx.rotation_degrees.z = -25.0 * dir
	return fx


func _ready() -> void:
	_flash = _quad(Vector2(0.9, 0.9) * strength, _radial(Color(1.0, 0.95, 0.75)))
	_slash = _quad(Vector2(1.9, 0.16) * strength, _radial(Color(1.0, 1.0, 1.0)))
	add_child(_particles())


func _process(delta: float) -> void:
	_age += delta
	var t := _age / LIFE
	if t >= 1.0:
		queue_free()
		return
	_flash.scale = Vector3.ONE * (0.6 + t * 0.8)
	(_flash.material_override as StandardMaterial3D).albedo_color.a = 1.0 - t
	_slash.scale = Vector3(1.0 + t * 0.6, 1.0 - t, 1.0)
	(_slash.material_override as StandardMaterial3D).albedo_color.a = 1.0 - t


func _quad(size: Vector2, tex: Texture2D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_texture = tex
	mat.no_depth_test = true
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _particles() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = int(14 * strength)
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.0 * strength
	p.gravity = Vector3(0, -12, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	p.particle_flag_align_y = true
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.035, 0.22)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = Color(1.0, 0.85, 0.45)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mesh.material = mat
	p.mesh = mesh
	p.finished.connect(p.queue_free)
	return p


static func _radial(color: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, color)
	g.set_color(1, Color(color.r, color.g, color.b, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	return tex
