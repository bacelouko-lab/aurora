## Espada de cristal facetado com brilhos que piscam ao longo da lamina.
class_name CrystalSwordVisual
extends EquipmentVisual

const BLADE := "M 13 -6 L 26 -9 L 40 -7 L 74 -9 L 100 0 L 78 8 L 44 7 L 30 9 L 13 6 Z"

var _art: InkArt
var _time := 0.0


func layers() -> Array[StringName]:
	return [&"GearWeapon"]


func tick(delta: float, _motion: RigMotion, _joints: RigJoints) -> void:
	_time += delta


func paint(ci: CanvasItem, _layer: StringName) -> void:
	if _art == null:
		_art = _build()
	_art.draw(ci)
	var glints := InkArt.new()
	for i: int in 3:
		var t := fposmod(_time * 0.9 + i * 0.34, 1.0)
		var size := sin(t * PI) * 7.0
		if size > 0.6:
			glints.fill(_glint(Vector2(34 + i * 24, -3 + (i % 2) * 6), size), Color.WHITE)
	glints.draw(ci)


func _glint(at: Vector2, size: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k: int in 8:
		pts.append(at + Vector2.from_angle(TAU * k / 8.0) * (size if k % 2 == 0 else size * 0.24))
	return pts


func _build() -> InkArt:
	var art := InkArt.new()
	var base := color("crystal", Color("8fe3ff"))
	var shade := color("crystal_shade", Color("4fb2ea"))
	var blade := Ink.path(BLADE)
	art.shape(blade, base)
	art.inside(blade, Ink.path("M 13 1 L 30 0 L 44 2 L 76 0 L 102 0 L 80 14 L 13 14 Z"), shade)
	art.inside(blade, Ink.path("M 26 -9 L 40 -7 L 34 0 L 24 0 Z"), Color("d6f7ff"))
	art.inside(blade, Ink.path("M 58 -9 L 74 -9 L 84 -3 L 62 0 Z"), Color("d6f7ff"))
	art.inside(blade, Ink.path("M 44 2 L 60 1 L 54 8 L 44 7 Z"), Color("3a94d6"))
	var gold := Color("e0a84a")
	art.shape(Ink.capsule(Vector2(-13, 0), Vector2(10, 0), 3.5, 3.5), Color("2b3990"), Color("1f2a6e"), Vector2(0, -2))
	art.shape(Ink.path("M 8 -4 L 14 -15 L 19 -7 L 17 0 L 19 7 L 14 15 L 8 4 Z"), gold, gold.darkened(0.25), Vector2(2, -4), 2.4)
	art.shape(Ink.path("M -23 0 L -18 -5.5 L -13 0 L -18 5.5 Z"), base, shade, Vector2(1, -3), 2.3)
	art.shape(Ink.path("M 9.5 0 L 13.5 -4.5 L 17 0 L 13.5 4.5 Z"), Color("d6f7ff"), shade, Vector2(1, -2), 1.5)
	return art.bake()
