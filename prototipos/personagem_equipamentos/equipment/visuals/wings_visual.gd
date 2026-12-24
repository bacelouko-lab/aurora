## Par de asas de penas. Recolhidas no chao, abertas no ar, batendo no pulo.
class_name WingsVisual
extends EquipmentVisual

var _cache := LitCache.new()
var _time := 0.0
var _open := 0.1
var _flap := 0.0
var _lag := Spring2.new(120.0, 11.0)


func layers() -> Array[StringName]:
	return [&"GearBackFar", &"GearBack"]


func tick(delta: float, motion: RigMotion, _joints: RigJoints) -> void:
	_time += delta
	var speed := absf(motion.velocity.x) / 400.0
	var target := 0.08 + 0.3 * minf(speed, 1.0) if motion.grounded else 0.95
	_open = lerpf(_open, target, 1.0 - exp(-10.0 * delta))
	var rate := 2.2 if motion.grounded else (13.0 if motion.velocity.y < 60.0 else 7.0)
	var amount := 0.05 if motion.grounded else 0.3
	_flap = lerpf(_flap, sin(_time * rate) * amount, 1.0 - exp(-18.0 * delta))
	_lag.update((motion.velocity * Vector2(-0.0005, -0.0004)).limit_length(0.35), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	var far := layer == &"GearBackFar"
	var tint := Color(0.8, 0.84, 0.95) if far else Color.WHITE
	var xf := Transform2D(0.16 if far else 0.0, Vector2(9, -5) if far else Vector2(3, 0))
	_wing(ci, xf, tint, clampf(_open + (0.1 if far else 0.0), 0.0, 1.1), _flap * (0.8 if far else 1.0) + _lag.value.y)


func _wing(ci: CanvasItem, xf: Transform2D, tint: Color, lift: float, swing: float) -> void:
	# Osso da asa: sobe das costas ate o punho e estende para tras.
	var wrist := Vector2.from_angle(lerpf(-2.45, -2.62, lift) + swing) * lerpf(30.0, 50.0, lift)
	var tip := wrist + Vector2.from_angle(lerpf(2.5, 3.35, lift) + swing * 1.4) * lerpf(14.0, 40.0, lift)
	for i: int in 7:
		var u := i / 6.0
		var angle := lerpf(lerpf(1.7, 1.9, lift), lerpf(1.95, 3.3, lift), u) + swing * lerpf(0.5, 1.5, u) + _lag.value.x * u
		var length := lerpf(34.0, lerpf(66.0, 64.0, lift), pow(u, 0.8))
		_feather(ci, xf, tint, _bone(wrist, tip, u), angle, length, 1.0)
	for i: int in 5:
		var u := i / 4.0
		var angle := lerpf(1.8, lerpf(2.1, 3.15, lift), u) + swing
		_feather(ci, xf, tint, _bone(wrist, tip, u), angle, lerpf(20.0, 32.0, u), 0.9)
	var arm := InkArt.new()
	arm.shape(Ink.limb(Vector2.ZERO, wrist, tip, 6.0, 7.6, 4.6), color("feather", Color("fdfdff")), color("shade", Color("b9cdea")), Vector2(2, -4), 2.4)
	arm.draw(ci, xf, tint)


## Uma pena pronta, guardada por faixa de comprimento e de angulo.
func _feather(ci: CanvasItem, xf: Transform2D, tint: Color, from: Vector2, angle: float, length: float, width: float) -> void:
	var size := roundi(length / 4.0)
	var art := _cache.fetch(0, angle, func(target: InkArt, turn: float) -> void:
		target.shape(_plume(size * 4.0), color("feather", Color("fdfdff")), color("shade", Color("b9cdea")), Vector2(3, -3).rotated(turn), 2.3), size)
	art.draw(ci, xf * Transform2D(angle, Vector2(length / (size * 4.0), width), 0.0, from), tint)


func _bone(wrist: Vector2, tip: Vector2, u: float) -> Vector2:
	return (wrist * (u / 0.5)) if u < 0.5 else wrist.lerp(tip, (u - 0.5) / 0.5)


func _plume(length: float) -> PackedVector2Array:
	const WIDTH := 8.6
	return Ink.path("M 0 -3 C %f %f %f %f %f 0 C %f %f %f %f 0 3 Z" % [
		length * 0.35, -WIDTH, length * 0.8, -WIDTH, length, length * 0.85, WIDTH * 0.8, length * 0.35, WIDTH * 0.8])
