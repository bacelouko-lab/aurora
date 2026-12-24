## Uma Gotinha dormindo na cabeca: gelatina que amassa e estica, com folha.
class_name SlimeCapVisual
extends EquipmentVisual

var _jelly := Spring2.new(150.0, 7.0)
var _time := 0.0


func layers() -> Array[StringName]:
	return [&"GearHead"]


func tick(delta: float, motion: RigMotion, joints: RigJoints) -> void:
	_time += delta
	var bounce := joints.hip.y - RigJoints.HIP_REST.y
	_jelly.update(Vector2(-motion.velocity.x * 0.022, -motion.velocity.y * 0.018 + bounce * 0.8).limit_length(13.0), delta)


func paint(ci: CanvasItem, _layer: StringName) -> void:
	var art := InkArt.new()
	var tone := color("jelly", Color("55d2a0"))
	var s := _jelly.value
	var top := Vector2(s.x * 1.3, -112.0 + s.y + sin(_time * 2.4) * 1.4)
	_leaf(art, top)
	var body := Ink.path("M -47 -46 C -58 -52 -52 -78 %f %f C %f %f %f %f %f %f C 56 -82 62 -58 51 -50 C 44 -44 36 -54 26 -50 C 16 -45 8 -53 -4 -49 C -14 -45 -22 -51 -30 -47 C -36 -44 -42 -43 -47 -46 Z" % [
		top.x - 28, top.y + 13, top.x - 12, top.y - 4, top.x + 14, top.y - 4, top.x + 30, top.y + 12])
	art.shape(body, tone, tone.darkened(0.25), Vector2(5, -8))
	var shine := top + Vector2(-20, 17)
	art.inside(body, Ink.leaf(shine + Vector2(-9, 7), shine + Vector2(12, -7), -4.0, 4.0), Color(1, 1, 1, 0.8))
	# Olhinhos fechados e bochechas.
	var face := Vector2(s.x * 0.6, s.y * 0.4)
	for x: float in [4.0, 27.0]:
		art.line(Transform2D(0.0, face) * Ink.path("M %f -77 Q %f -71 %f -77" % [x - 5, x, x + 5]), Ink.OUTLINE, 2.4)
	for x: float in [-4.0, 35.0]:
		art.fill(Ink.ellipse(face + Vector2(x, -69), Vector2(3.8, 2.2), 10), Color(1.0, 0.5, 0.5, 0.6))
	art.line(Transform2D(0.0, face) * Ink.path("M 12 -69 Q 15.5 -66 19 -69"), Ink.OUTLINE, 1.9)
	art.draw(ci)


func _leaf(art: InkArt, top: Vector2) -> void:
	var swing := Vector2(_jelly.value.x * 0.9, _jelly.value.y * 0.5)
	var base := top + Vector2(1, 4)
	var knot := base + Vector2(0, -11) + swing * 0.3
	art.line(PackedVector2Array([base, knot]), Ink.OUTLINE, 5.4)
	var green := Color("7ccb5e")
	art.shape(Ink.leaf(knot, knot + Vector2(-24, -9) + swing, 4.0, 9.0), green, green.darkened(0.25), Vector2(2, -4), 2.3)
	art.shape(Ink.leaf(knot, knot + Vector2(17, -13) + swing, -3.0, 7.0), green.lightened(0.12), green.darkened(0.2), Vector2(2, -4), 2.3)
