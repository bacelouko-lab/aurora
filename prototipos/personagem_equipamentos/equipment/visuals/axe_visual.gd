## Machadinha: o fio fica do lado que desce primeiro no golpe.
class_name AxeVisual
extends EquipmentVisual

var _art: InkArt


func layers() -> Array[StringName]:
	return [&"GearWeapon"]


func paint(ci: CanvasItem, _layer: StringName) -> void:
	if _art == null:
		_art = _build()
	_art.draw(ci)


func _build() -> InkArt:
	var art := InkArt.new()
	var wood := color("wood", Color("9a6238"))
	var steel := color("steel", Color("dfe8ef"))
	var shade := color("steel_shade", Color("98abbd"))
	art.shape(Ink.path("M -20 -4.6 L -14 -3.6 L 70 -4 Q 74 0 70 4 L -14 3.6 L -20 4.6 Q -23 0 -20 -4.6 Z"), wood, wood.darkened(0.3), Vector2(0, -3))
	# Contrapeso curto do outro lado.
	art.shape(Ink.path("M 49 -5 L 53 -14 L 63 -14 L 66 -5 Z"), shade, shade.darkened(0.2), Vector2(2, -2), 2.3)
	var head := Ink.path("M 48 -6 L 67 -6 C 68 6 72 14 82 21 C 72 32 46 33 33 23 C 42 15 47 6 48 -6 Z")
	art.shape(head, shade, shade.darkened(0.18), Vector2(4, -5))
	art.inside(head, Ink.path("M 90 14 C 74 25 44 26 28 17 L 24 40 L 90 40 Z"), steel)
	art.fill(Ink.leaf(Vector2(42, 25.5), Vector2(73, 24.5), 3.0, 1.4), Color.WHITE)
	art.shape(Ink.ellipse(Vector2(57.5, 0), Vector2(3.0, 3.0), 12), Color("e0a84a"), Color.TRANSPARENT, Vector2.ZERO, 1.6)
	for x: float in [14.0, 20.0, 26.0]:
		art.line(PackedVector2Array([Vector2(x, -4), Vector2(x + 3, 4)]), Color("5e3219"), 2.4)
	return art.bake()
