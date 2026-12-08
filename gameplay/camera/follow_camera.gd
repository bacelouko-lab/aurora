## Camera de side-scroll: segue o alvo com suavizacao, antecipa para o lado
## em que o alvo olha, respeita limites do mapa e treme com EventBus.camera_shake.
class_name FollowCamera
extends Camera2D

@export var look_ahead: float = 140.0
@export var vertical_offset: float = -60.0
@export var follow_speed: float = 8.0

var target: Node2D
var _shake_intensity: float = 0.0
var _shake_frames: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	EventBus.camera_shake.connect(_on_shake)


func set_bounds(rect: Rect2) -> void:
	limit_left = int(rect.position.x)
	limit_top = int(rect.position.y)
	limit_right = int(rect.end.x)
	limit_bottom = int(rect.end.y)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var facing: float = target.get(&"facing") if &"facing" in target else 1.0
	var goal := target.global_position + Vector2(facing * look_ahead, vertical_offset)
	global_position = global_position.lerp(goal, clampf(follow_speed * delta, 0.0, 1.0))
	if _shake_frames > 0:
		_shake_frames -= 1
		var amount := _shake_intensity if Settings.camera_shake else 0.0
		offset = Vector2(_rng.randf_range(-amount, amount), _rng.randf_range(-amount, amount))
	else:
		offset = Vector2.ZERO


func snap_to_target() -> void:
	if target:
		global_position = target.global_position + Vector2(0, vertical_offset)
		reset_smoothing()


func _on_shake(intensity: float, frames: int) -> void:
	if intensity >= _shake_intensity or _shake_frames == 0:
		_shake_intensity = intensity
	_shake_frames = maxi(_shake_frames, frames)
