## Chapeu pontudo e torto. A ponta dobrada balanca com o movimento.
class_name WizardHatVisual
extends EquipmentVisual

var _sway := Spring2.new(100.0, 7.5)
var _brim: InkArt
var _under: InkArt


func layers() -> Array[StringName]:
	return [&"GearHeadBehind", &"GearHead"]


func tick(delta: float, motion: RigMotion, _joints: RigJoints) -> void:
	_sway.update((motion.velocity * Vector2(-0.035, -0.035)).limit_length(20.0), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	var felt := color("felt", Color("4a63c0"))
	if _brim == null:
		_build(felt)
	if layer == &"GearHeadBehind":
		_under.draw(ci)
		return
	_cone(felt).draw(ci)
	_brim.draw(ci)


func _cone(felt: Color) -> InkArt:
	var s := _sway.value
	var art := InkArt.new()
	var bend := Vector2(-22, -126) + s * 0.45
	var tip := Vector2(-60, -132) + s * Vector2(1.0, 1.3)
	var cone := Ink.path("M -34 -64 C -32 -88 %f %f %f %f C %f %f %f %f %f %f C %f %f %f %f %f %f C 20 -104 34 -84 40 -68 C 18 -54 -14 -54 -34 -64 Z" % [
		bend.x - 8, bend.y + 26, bend.x - 6, bend.y + 14,
		bend.x - 12, bend.y + 8, tip.x + 12, tip.y + 8, tip.x, tip.y,
		tip.x + 16, tip.y - 12, bend.x + 2, bend.y - 16, bend.x + 18, bend.y - 6])
	art.shape(cone, felt, felt.darkened(0.28), Vector2(7, -5))
	art.line(PackedVector2Array([bend + Vector2(-5, 13), bend + Vector2(6, 9)]), felt.darkened(0.4), 2.0)
	art.line(PackedVector2Array([Vector2(8, -98), Vector2(17, -93)]), felt.darkened(0.4), 2.0)
	return art


func _build(felt: Color) -> void:
	_under = InkArt.new().shape(Ink.path("M -56 -52 C -40 -76 44 -80 64 -62 C 42 -50 -34 -42 -56 -52 Z"), felt.darkened(0.5)).bake()
	_brim = InkArt.new()
	var band := Ink.path("M -37 -79 C -14 -66 18 -67 39 -82 L 44 -62 C 18 -50 -18 -50 -38 -62 Z")
	_brim.shape(band, Color("f2eee8"), Color("cfc5b4"), Vector2(3, -4), 2.2)
	var brim := Ink.path("M -66 -48 C -54 -62 -44 -68 -36 -69 C -14 -58 20 -58 41 -71 C 56 -74 70 -69 75 -60 C 60 -57 48 -52 34 -49 C 10 -44 -18 -46 -32 -49 C -46 -52 -56 -48 -66 -48 Z")
	_brim.shape(brim, felt.lightened(0.08), felt.darkened(0.28), Vector2(3, -6))
	_brim.shape(Ink.path("M 9 -80 L 24 -82 L 25 -65 L 10 -63 Z"), Color("e0a84a"), Color("b57e2c"), Vector2(2, -2), 2.0)
	_brim.fill(Ink.path("M 13 -76 L 20.6 -77 L 21 -69.4 L 13.6 -68 Z"), felt.darkened(0.2))
	_brim.bake()
