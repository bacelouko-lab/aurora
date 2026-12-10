## Poeira no chao (corrida, pulo, aterrissagem). Some sozinha.
class_name Dust3D
extends CPUParticles3D


static func spawn(parent: Node, at: Vector3, amount: int, spread_x: float) -> Dust3D:
	var d := Dust3D.new()
	d.amount = amount
	d.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	d.emission_box_extents = Vector3(spread_x, 0.02, 0.1)
	parent.add_child(d)
	d.global_position = at
	return d


func _ready() -> void:
	one_shot = true
	explosiveness = 0.9
	lifetime = 0.45
	direction = Vector3(0, 1, 0)
	spread = 70.0
	initial_velocity_min = 0.4
	initial_velocity_max = 1.4
	gravity = Vector3(0, 0.6, 0)
	damping_min = 2.0
	damping_max = 3.0
	scale_amount_min = 0.6
	scale_amount_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.0))
	scale_amount_curve = curve
	var q := QuadMesh.new()
	q.size = Vector2(0.28, 0.28)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = HitSpark3D._radial(Color(0.93, 0.86, 0.72, 0.8))
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = mat
	mesh = q
	emitting = true
	finished.connect(queue_free)
