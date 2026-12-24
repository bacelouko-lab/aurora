## Aljava de couro inclinada nas costas, com flechas que chacoalham.
class_name QuiverVisual
extends EquipmentVisual

const TOP := Vector2(-25, -14)
const BOTTOM := Vector2(-6, 34)

var _rattle := Spring2.new(240.0, 10.0)
var _case: InkArt
var _strap: InkArt
var _arrow: InkArt


func layers() -> Array[StringName]:
	return [&"GearBack", &"GearTorso"]


func icon_layers() -> Array[StringName]:
	return [&"GearBack"]


func tick(delta: float, motion: RigMotion, joints: RigJoints) -> void:
	_rattle.update(Vector2(0, -motion.velocity.y * 0.008 + (joints.hip.y - RigJoints.HIP_REST.y) * 0.9).limit_length(6.0), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	if _case == null:
		_build()
	if layer == &"GearTorso":
		_strap.draw(ci)
		return
	var axis := (TOP - BOTTOM).normalized()
	for i: int in 3:
		var shift := axis * (_rattle.value.y * (0.6 + i * 0.3) - (4.0 if i == 1 else 9.0))
		var at := TOP + axis.orthogonal() * (i - 1) * 6.5 + shift
		_arrow.draw(ci, Transform2D(axis.angle() + (i - 1) * 0.1, at))
	_case.draw(ci)


func _build() -> void:
	var leather := color("leather", Color("a7632f"))
	var dark := Color("5e3219")
	var gold := Color("e0a84a")
	var xf := Transform2D((BOTTOM - TOP).angle(), TOP)
	_case = InkArt.new()
	var body := xf * Ink.path("M 0 -12 L 48 -8.5 C 55 -7 55 7 48 8.5 L 0 12 Q 4 0 0 -12 Z")
	_case.shape(body, leather, leather.darkened(0.3), Vector2(5, -5))
	_case.shape(xf * Ink.path("M -3 -13 L 7 -12.5 Q 10.5 0 7 12.5 L -3 13 Q 1 0 -3 -13 Z"), leather.lightened(0.18), leather, Vector2(3, -3), 2.4)
	_case.shape(xf * Ink.path("M 34 -10.5 L 40 -10 Q 42.5 0 40 10 L 34 10.5 Q 37 0 34 -10.5 Z"), dark, Color.TRANSPARENT, Vector2.ZERO, 1.8)
	_case.shape(xf * Ink.path("M 16 -3 L 21 -7 L 26 -3 L 26 3 L 21 7 L 16 3 Z"), gold, gold.darkened(0.25), Vector2(2, -2), 1.8)
	_case.bake()
	# Flecha apontando para +x: haste e tres penas.
	_arrow = InkArt.new()
	_arrow.shape(Ink.capsule(Vector2(-14, 0), Vector2(26, 0), 1.6, 1.6), Color("d9a566"), Color.TRANSPARENT, Vector2.ZERO, 1.8)
	_arrow.shape(Ink.path("M 10 0 L 15 -6.5 L 28 -6.5 L 25 0 L 28 6.5 L 15 6.5 Z"), color("fletching", Color("f2eee8")), Color("c8303a"), Vector2(-7, 0), 2.1)
	_arrow.line(PackedVector2Array([Vector2(11, 0), Vector2(26, 0)]), Ink.OUTLINE, 1.5)
	_arrow.bake()
	_strap = InkArt.new()
	var strap := Ink.path("M -3 -14 C 6 -8 20 4 27 18")
	_strap.line(strap, Ink.OUTLINE, 9.0)
	_strap.line(strap, dark.lightened(0.12), 4.8)
	_strap.shape(Ink.path("M 8 -6 L 15 0 L 11 6 L 4 0 Z"), gold, gold.darkened(0.25), Vector2(2, -2), 1.8)
	_strap.bake()
