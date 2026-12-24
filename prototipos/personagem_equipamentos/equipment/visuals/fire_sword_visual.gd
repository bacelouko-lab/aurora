## Espada larga de fogo: lamina escura com nucleo incandescente, labaredas que
## seguem o vento e fagulhas.
class_name FireSwordVisual
extends EquipmentVisual

const BLADE := "M 14 -9 L 30 -11 L 34 -8 L 84 -12 Q 104 -10 122 1 Q 104 8 84 10 L 34 8 L 30 11 L 14 9 Z"
const CORE := "M 20 -3 L 82 -5 Q 98 -4 110 0.5 Q 98 3 82 4 L 20 3 Z"

var _art: InkArt
var _time := 0.0
var _wind := Spring2.new(90.0, 12.0)


func layers() -> Array[StringName]:
	return [&"GearWeapon"]


func tick(delta: float, motion: RigMotion, joints: RigJoints) -> void:
	_time += delta
	# Fogo sobe; correndo, e empurrado para tras. Convertido ao espaco da lamina.
	var world := Vector2(0, -11) - motion.velocity * 0.016
	_wind.update(world.limit_length(20.0).rotated(-joints.weapon_socket.get_rotation()), delta)


func paint(ci: CanvasItem, _layer: StringName) -> void:
	if _art == null:
		_art = _build()
	var flames := InkArt.new()
	_flames(flames, 1.0, Color("ff6a1f"), 0.0, 1.6)
	_flames(flames, 0.62, Color("ffc23a"), 1.7, 0.0)
	flames.draw(ci)
	_art.draw(ci)
	var embers := InkArt.new()
	for i: int in 5:
		var t := fposmod(_time * 1.3 + i * 0.37, 1.0)
		var base := Vector2(36 + 17 * i, 0)
		var p := base + _wind.value * (0.6 + t * 2.2) + Vector2(sin(_time * 7.0 + i * 2.0) * 3.0, 0)
		embers.fill(Ink.ellipse(p, Vector2.ONE * 2.4 * (1.0 - t), 6), Color("ffd45c"))
	embers.draw(ci)


func _flames(art: InkArt, size: float, color_: Color, seed_: float, outline: float) -> void:
	var shape_ := Ink.path("M 26 -8 L 84 -10 L 112 0 L 84 9 L 26 8 Z")
	for i: int in 6:
		var x := 33.0 + i * 14.0
		var pulse := 0.95 + 0.3 * sin(_time * 12.0 + i * 1.9 + seed_)
		var rise := _wind.value * (2.6 * pulse) * size
		var curl := Vector2(6.0 + 3.0 * sin(_time * 9.0 + i), 0)
		var nodes: Array[Vector3] = [Vector3(x - 10, 0, 0), Vector3(x + rise.x + curl.x, rise.y, -5.0 * size), Vector3(x + 12, 0, 5.0 * size)]
		var tongue := Ink.spiky(nodes)
		if not Geometry2D.triangulate_polygon(tongue).is_empty():
			shape_ = Ink.union(shape_, tongue)
	art.stroke_around(shape_, outline, Color("b8321a"))
	art.fill(shape_, color_)


func _build() -> InkArt:
	var art := InkArt.new()
	var blade := Ink.path(BLADE)
	art.shape(blade, Color("6b4550"), Color("482c39"), Vector2(1, -5))
	art.shape(Ink.path(CORE), Color("ff8a2b"), Color.TRANSPARENT, Vector2.ZERO, 0.0)
	art.fill(Ink.path("M 22 -1 L 82 -2.6 Q 94 -2 103 0.4 Q 94 1.4 82 1.8 L 22 1 Z"), Color("ffe58a"))
	art.shape(Ink.capsule(Vector2(-15, 0), Vector2(10, 0), 3.7, 3.7), Color("54262a"), Color("351619"), Vector2(0, -2))
	art.shape(Ink.path("M -23 0 L -18 -6 L -13 0 L -18 6 Z"), Color("ff7a2a"), Color("c93f1c"), Vector2(2, -2), 2.4)
	art.shape(Ink.path("M 9 -8 C 8 -15 14 -21 23 -22 C 18 -16 19 -10 21 -6 L 21 6 C 19 10 18 16 23 22 C 14 21 8 15 9 8 Z"),
			Color("ffcf56"), Color("d08e27"), Vector2(2, -4), 2.5)
	art.shape(Ink.ellipse(Vector2(14.5, 0), Vector2(3.6, 4.6)), Color("ff4a2a"), Color("b3241d"), Vector2(1, -2), 1.8)
	return art.bake()
