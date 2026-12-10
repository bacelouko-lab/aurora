## Numero de dano que sobe e some, sempre de frente para a camera.
class_name DamageNumber3D
extends Label3D

const LIFE := 0.8

var _age := 0.0
var _rise := 1.4


static func spawn(parent: Node, at: Vector3, amount: int, crit: bool) -> DamageNumber3D:
	var n := DamageNumber3D.new()
	n.text = str(amount)
	n.font_size = 96 if crit else 72
	n.modulate = Color(1.0, 0.82, 0.2) if crit else Color(1.0, 1.0, 1.0)
	n.outline_modulate = Color(0.35, 0.12, 0.05)
	n.outline_size = 22
	n.pixel_size = 0.006
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.no_depth_test = true
	n.render_priority = 10
	n.font = UiTheme.bold()
	parent.add_child(n)
	n.global_position = at + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 0.5), 0.5)
	return n


func _process(delta: float) -> void:
	_age += delta
	var t := _age / LIFE
	if t >= 1.0:
		queue_free()
		return
	position.y += _rise * delta * (1.0 - t)
	var pop := 1.0 + 0.5 * maxf(0.0, 1.0 - t * 6.0)
	scale = Vector3.ONE * pop
	modulate.a = 1.0 - maxf(0.0, t - 0.6) / 0.4
