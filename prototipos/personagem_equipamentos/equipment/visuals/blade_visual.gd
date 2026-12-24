## Lamina reta configuravel por dados: serve para adaga, espada curta e
## qualquer outra arma de mao reta. Eixo x = direcao da lamina, origem = punho.
class_name BladeVisual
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
	var length: float = params.get("length", 60.0)
	var half: float = params.get("half_width", 6.0)
	var guard: float = params.get("guard", 13.0)
	var steel := color("steel", Color("e4edf5"))
	var steel_shade := color("steel_shade", Color("9db1c4"))
	var metal := color("metal", Color("ffcf56"))
	var tip := length - half * 2.2
	var blade := Ink.path("M 12 %f L %f %f Q %f %f %f 0 Q %f %f %f %f L 12 %f Z" % [
		-half, tip, -half * 0.92, length - half * 0.7, -half * 0.7, length,
		length - half * 0.7, half * 0.7, tip, half * 0.92, half])
	art.shape(blade, steel)
	art.inside(blade, PackedVector2Array([Vector2(0, 0), Vector2(length + 5, 0), Vector2(length + 5, 30), Vector2(0, 30)]), steel_shade)
	art.fill(Ink.leaf(Vector2(18, -half * 0.55), Vector2(tip, -half * 0.5), 0.0, half * 0.28), color("shine", Color.WHITE))
	art.line(PackedVector2Array([Vector2(16, 0), Vector2(tip - 2, 0)]), steel_shade.darkened(0.25), 1.4)
	_hilt(art, guard, metal)
	return art.bake()


func _hilt(art: InkArt, guard: float, metal: Color) -> void:
	var grip := color("grip", Color("7a3f22"))
	art.shape(Ink.capsule(Vector2(-13, 0), Vector2(10, 0), 3.4, 3.4), grip, grip.darkened(0.3), Vector2(0, -2))
	art.shape(Ink.ellipse(Vector2(-16, 0), Vector2(4.6, 4.8)), metal, metal.darkened(0.28), Vector2(2, -2), 2.4)
	art.shape(Ink.path("M 9.5 %f Q 13 %f 15 %f Q 17 0 15 %f Q 13 %f 9.5 %f Q 11 0 9.5 %f Z" % [
		-guard + 2, -guard - 2, -guard, guard, guard + 2, guard - 2, -guard + 2]), metal, metal.darkened(0.28), Vector2(1, -5), 2.4)
	if params.has("gem"):
		art.shape(Ink.ellipse(Vector2(13, 0), Vector2(2.8, 3.6)), color("gem", Color.RED), Color.TRANSPARENT, Vector2.ZERO, 1.6)
