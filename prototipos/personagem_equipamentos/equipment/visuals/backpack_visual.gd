## Mochila de aventureiro com saco de dormir. A bolsa fica atras do corpo e as
## alcas passam por cima do tronco, embaixo do braco da frente.
class_name BackpackVisual
extends EquipmentVisual

var _bounce := Spring2.new(260.0, 12.0)
var _bag: InkArt
var _straps: InkArt


func layers() -> Array[StringName]:
	return [&"GearBack", &"GearTorso"]


func tick(delta: float, motion: RigMotion, joints: RigJoints) -> void:
	var target := Vector2(0, -motion.velocity.y * 0.006 + joints.hip.y - RigJoints.HIP_REST.y)
	_bounce.update(target.limit_length(6.0), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	if _bag == null:
		_build()
	if layer == &"GearBack":
		_bag.draw(ci, Transform2D(_bounce.value.y * -0.012, Vector2(0, _bounce.value.y * 0.6)))
	else:
		_straps.draw(ci, Transform2D(0.0, Vector2(7, -3)))


func _build() -> void:
	var leather := color("leather", Color("a45c30"))
	var shade := leather.darkened(0.3)
	var gold := Color("ffcf56")
	_bag = InkArt.new()
	_bag.shape(Ink.path("M 4 -8 L -24 -10 C -36 -8 -39 2 -38 16 C -38 30 -34 37 -26 38 L 4 38 Z"), leather, shade, Vector2(6, -5))
	_bag.shape(Ink.path("M -26 14 C -36 14 -45 16 -46 24 C -46 34 -40 37 -32 37 L -22 36 Z"), leather.lightened(0.08), shade, Vector2(3, -4), 2.4)
	_bag.line(Ink.path("M -45 22 Q -34 26 -24 22"), Ink.OUTLINE, 1.8)
	_bag.shape(Ink.path("M 4 -12 L -24 -13 C -38 -11 -42 -2 -41 8 Q -22 16 4 10 Z"), leather.lightened(0.1), shade, Vector2(5, -5))
	_bag.shape(Ink.path("M -26 2 L -19 2 L -19 22 L -26 21 Z"), Color("5d2f1b"), Color.TRANSPARENT, Vector2.ZERO, 1.8)
	_bag.shape(Ink.path("M -28.5 9 L -16.5 9.5 L -16.5 18 L -28.5 17.5 Z"), gold, gold.darkened(0.25), Vector2(2, -2), 1.9)
	var roll := color("roll", Color("5f8fb0"))
	_bag.shape(Ink.capsule(Vector2(-26, -21), Vector2(2, -21), 10, 10), roll, roll.darkened(0.25), Vector2(2, -5))
	_bag.shape(Ink.ellipse(Vector2(-28, -21), Vector2(9, 10)), roll.lightened(0.35), roll.lightened(0.1), Vector2(2, -3), 2.2)
	_bag.line(Ink.path("M -28 -20 C -25 -20 -25 -25 -29 -25 C -34 -24 -34 -16 -28 -15 C -23 -15 -22 -19 -22 -22"), roll.darkened(0.35), 1.7)
	_bag.shape(Ink.path("M -13 -32 L -7 -32 L -7 -10 L -13 -10 Z"), Color("5d2f1b"), Color.TRANSPARENT, Vector2.ZERO, 1.8)
	_bag.bake()
	_straps = InkArt.new()
	var strap := Ink.path("M 1 -14 C 13 -13 17 -5 15 4 C 13 13 5 19 -5 21")
	_straps.line(strap, Ink.OUTLINE, 10.0)
	_straps.line(strap, leather, 5.4)
	_straps.shape(Ink.path("M 10.5 1 L 19 2 L 18 9 L 9.5 8 Z"), gold, gold.darkened(0.25), Vector2(2, -2), 1.8)
	_straps.bake()
