## Bastao de madeira engrossando para a ponta, com faixas de couro e no.
class_name ClubVisual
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
	var wood := color("wood", Color("b67d49"))
	var shade := wood.darkened(0.28)
	var leather := color("leather", Color("6f3a20"))
	var body := Ink.path("M -18 -3.6 L 12 -4 C 34 -5 46 -9 66 -10 C 80 -11 85 -6 84 1 C 84 8 78 11 66 10 C 46 9 34 5 12 4 L -18 3.6 C -22 2 -22 -2 -18 -3.6 Z")
	art.shape(body, wood, shade, Vector2(1, -5))
	art.fill(Ink.leaf(Vector2(24, -3), Vector2(74, -6), -1.0, 1.6), wood.lightened(0.3))
	art.line(Ink.path("M 58 2 C 62 -2 70 -2 72 2 C 70 6 62 6 58 2"), shade.darkened(0.2), 1.5)
	for x: float in [16.0, 23.0]:
		art.shape(Ink.path("M %f -5.6 L %f -5.8 L %f 5.8 L %f 5.6 Z" % [x, x + 4.6, x + 5.6, x + 1.0]), leather, leather.darkened(0.3), Vector2(0, -3), 1.6)
	var band := Ink.path("M 44 -9.6 L 51 -10.4 L 52 10.4 L 45 9.6 Z")
	art.shape(band, color("metal", Color("b8a390")), Color("857563"), Vector2(0, -5), 1.9)
	art.fill(Ink.ellipse(Vector2(48, 0), Vector2(1.8, 2.2), 10), Color("5a4b3f"))
	return art.bake()
