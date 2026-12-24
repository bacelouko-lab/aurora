## Gorro de couro arredondado, com barra dobrada, costuras e aba de orelha.
class_name LeatherCapVisual
extends EquipmentVisual

var _art: InkArt


func layers() -> Array[StringName]:
	return [&"GearHead"]


func paint(ci: CanvasItem, _layer: StringName) -> void:
	if _art == null:
		_art = _build()
	_art.draw(ci)


func _build() -> InkArt:
	var art := InkArt.new()
	var leather := color("leather", Color("a7632f"))
	var shade := leather.darkened(0.28)
	var fur := color("fur", Color("f1e0bb"))
	art.shape(Ink.path("M -36 -56 C -40 -40 -38 -24 -30 -17 C -22 -18 -15 -26 -13 -36 L -12 -54 Z"), leather.darkened(0.08), shade, Vector2(4, -4))
	art.shape(Ink.path("M -30 -19 C -34 -10 -31 -6 -28 -2 L -25 -4 C -28 -9 -28 -14 -25 -19 Z"), Color("5e3219"), Color.TRANSPARENT, Vector2.ZERO, 1.7)
	var dome := Ink.path("M -46 -56 C -48 -88 -24 -106 3 -106 C 32 -106 50 -86 48 -60 C 20 -50 -20 -48 -46 -56 Z")
	art.shape(dome, leather, shade, Vector2(8, -7))
	art.line(Ink.path("M 6 -105 C -2 -92 -4 -74 -2 -58"), shade.darkened(0.15), 2.0)
	for i: int in 5:
		var y := -98.0 + i * 8.5
		var x := 2.5 - i * 1.5
		art.line(PackedVector2Array([Vector2(x - 3.5, y), Vector2(x + 3.5, y - 1)]), Color("f0cd96"), 1.5)
	art.inside(dome, Ink.leaf(Vector2(12, -96), Vector2(36, -78), -5.0, 3.5), leather.lightened(0.3))
	var brim := Ink.path("M -50 -62 C -22 -54 22 -56 50 -68 C 55 -64 55 -56 51 -52 C 24 -40 -20 -40 -48 -47 C -53 -51 -53 -58 -50 -62 Z")
	art.shape(brim, fur, fur.darkened(0.18), Vector2(3, -6))
	for x: float in [-34.0, -16.0, 4.0, 24.0, 40.0]:
		var y := -51.0 - x * x * 0.0012 - x * 0.06
		art.line(Ink.path("M %f %f Q %f %f %f %f" % [x, y - 4, x + 3, y, x + 1, y + 3]), fur.darkened(0.25), 1.6)
	return art.bake()
