## Chapeu de couro com pena. A pena balanca; a aba cobre a raiz do cabelo.
class_name LeatherHatVisual
extends EquipmentVisual

var _sway := Spring2.new(110.0, 8.0)
var _art: InkArt
var _under: InkArt


func layers() -> Array[StringName]:
	return [&"GearHeadBehind", &"GearHead"]


func tick(delta: float, motion: RigMotion, _joints: RigJoints) -> void:
	_sway.update((motion.velocity * Vector2(-0.028, -0.03)).limit_length(18.0), delta)


func paint(ci: CanvasItem, layer: StringName) -> void:
	var felt := color("felt", Color("a9612f"))
	if layer == &"GearHeadBehind":
		if _under == null:
			_under = InkArt.new().shape(Ink.path("M -52 -54 C -40 -74 40 -80 60 -62 C 40 -52 -30 -44 -52 -54 Z"), felt.darkened(0.5)).bake()
		_under.draw(ci)
		return
	if _art == null:
		_art = _build(felt)
	_feather(ci)
	_art.draw(ci)


func _build(felt: Color) -> InkArt:
	var art := InkArt.new()
	var shade := felt.darkened(0.28)
	var crown := Ink.path("M -34 -66 C -36 -88 -32 -108 -18 -113 C -8 -116 -2 -107 6 -109 C 16 -113 28 -110 32 -98 C 36 -88 38 -78 40 -68 C 20 -56 -14 -56 -34 -66 Z")
	art.shape(crown, felt, shade, Vector2(7, -5))
	art.line(Ink.path("M 6 -108 C 2 -100 4 -94 8 -88"), shade.darkened(0.2), 2.0)
	art.inside(crown, Ink.path("M -40 -79 C -14 -66 20 -66 44 -81 L 46 -62 L -40 -58 Z"), Ink.OUTLINE)
	art.inside(crown, Ink.path("M -40 -76.5 C -14 -63.5 20 -63.5 44 -78.5 L 46 -62 L -40 -58 Z"), color("band", Color("5d2f1b")))
	var brim := Ink.path("M -61 -47 C -50 -62 -40 -69 -32 -70 C -14 -60 20 -60 39 -72 C 52 -73 64 -68 69 -59 C 56 -57 46 -52 34 -50 C 10 -46 -16 -48 -30 -51 C -42 -53 -52 -47 -61 -47 Z")
	art.shape(brim, felt.lightened(0.07), shade, Vector2(3, -6))
	art.shape(Ink.path("M 10 -76 L 23 -78 L 24 -66 L 11 -64.5 Z"), Color("ffcf56"), Color("d08e27"), Vector2(2, -2), 2.0)
	art.fill(Ink.path("M 13.5 -72.6 L 20 -73.6 L 20.4 -69.4 L 14 -68.4 Z"), Color("5d2f1b"))
	return art.bake()


func _feather(ci: CanvasItem) -> void:
	var s := _sway.value
	var root := Vector2(-22, -68)
	var tip := Vector2(-66, -116) + s
	var mid := Vector2(-52, -78) + s * 0.4
	var vane := PackedVector2Array()
	for i: int in 13:
		var t := i / 12.0
		var p := root.lerp(mid, t).lerp(mid.lerp(tip, t), t)
		var n := (mid.lerp(tip, t) - root.lerp(mid, t)).orthogonal().normalized()
		var w := sin(PI * pow(t, 0.75)) * 9.5
		vane.append(p + n * w)
		vane.insert(0, p - n * w * 0.8)
	var art := InkArt.new()
	var tone := color("feather", Color("fff3d6"))
	art.shape(vane, tone, tone.darkened(0.2), Vector2(3, -4))
	art.line(PackedVector2Array([root, root.lerp(mid, 0.5).lerp(mid.lerp(tip, 0.5), 0.5), mid.lerp(tip, 0.6)]), tone.darkened(0.42), 1.8)
	art.draw(ci)
