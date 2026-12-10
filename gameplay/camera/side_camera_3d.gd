## Camera lateral 2.5D: segue o alvo com folga para o lado em que ele olha
## e treme por "trauma" (golpes fortes tremem mais e por mais tempo).
class_name SideCamera3D
extends Camera3D

@export var height: float = 2.1
@export var distance: float = 9.0
@export var look_ahead: float = 1.2
@export var follow_speed: float = 5.0
@export var max_shake: float = 0.18

var target: Node3D
var _trauma := 0.0
var _focus := Vector3.ZERO


func _ready() -> void:
	fov = 30.0
	rotation_degrees.x = -4.0
	if target:
		_focus = target.global_position


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	if target == null:
		return
	var facing := float(target.get(&"facing")) if target.get(&"facing") != null else 1.0
	var want := target.global_position + Vector3(facing * look_ahead, 0, 0)
	_focus = _focus.lerp(want, 1.0 - exp(-follow_speed * delta))
	var shake := _trauma * _trauma * max_shake
	_trauma = maxf(0.0, _trauma - delta * 2.2)
	position = Vector3(_focus.x, height + _focus.y * 0.5, distance) + Vector3(randf_range(-shake, shake), randf_range(-shake, shake), 0)
