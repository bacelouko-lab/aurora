## Asinhas de morcego: mesma batida das asas de penas, com membrana e dedos.
class_name BatWingsVisual
extends WingsVisual


func _wing(ci: CanvasItem, xf: Transform2D, tint: Color, lift: float, swing: float) -> void:
	var skin := color("membrane", Color("7f92c4"))
	var bone := color("bone", Color("4a5784"))
	var wrist := Vector2.from_angle(lerpf(-2.35, -2.5, lift) + swing) * lerpf(30.0, 42.0, lift)
	var tips: Array[Vector2] = []
	for i: int in 3:
		var angle := lerpf(lerpf(2.75, 2.35, i / 2.0), lerpf(3.35, 2.35, i / 2.0), lift) + swing * (1.5 - i * 0.3) + _lag.value.x * (1.0 - i * 0.3)
		tips.append(wrist + Vector2.from_angle(angle) * lerpf(lerpf(34.0, 44.0, i / 2.0), lerpf(58.0, 50.0, i / 2.0), lift))
	var foot := Vector2(-4, 18)
	var nodes: Array[Vector3] = [Vector3(0, -4, 0), Vector3(wrist.x, wrist.y, 0), Vector3(tips[0].x, tips[0].y, -3),
		Vector3(tips[1].x, tips[1].y, -9), Vector3(tips[2].x, tips[2].y, -8), Vector3(foot.x, foot.y, -8)]
	var membrane := Ink.spiky(nodes)
	var art := InkArt.new()
	art.shape(membrane, skin, skin.darkened(0.24), Vector2(4, -6))
	for tip: Vector2 in tips:
		art.fill(Ink.leaf(wrist, tip, 0.0, 2.6), bone)
	art.shape(Ink.capsule(Vector2.ZERO, wrist, 5.0, 4.6), bone.lightened(0.12), bone.darkened(0.2), Vector2(2, -3), 2.3)
	# Garra no punho.
	var out := wrist.normalized()
	art.shape(Ink.leaf(wrist, wrist + out * 12.0 + Vector2(3, -2), -2.0, 3.6), Color("f2eee8"), Color.TRANSPARENT, Vector2.ZERO, 1.8)
	art.draw(ci, xf, tint)
