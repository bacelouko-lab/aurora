class_name TwoBoneIk
extends RefCounted
## IK analitico de dois ossos (lei dos cossenos). Recebe a raiz, o alvo e os
## comprimentos e devolve o angulo absoluto de cada segmento. [param bend]
## escolhe o lado da dobra: -1 gira a junta no sentido anti-horario da linha
## raiz-alvo (joelho para a frente quando a perna aponta para baixo e o
## personagem olha para a direita), +1 no horario (cotovelo para tras).


## Devolve [angulo do segmento 1, angulo do segmento 2] em radianos.
static func solve(root: Vector2, target: Vector2, l1: float, l2: float, bend: float) -> PackedFloat32Array:
	var to_target := target - root
	var dist := clampf(to_target.length(), absf(l1 - l2) + 0.001, l1 + l2 - 0.001)
	var base := to_target.angle()
	var cos_a := clampf((l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist), -1.0, 1.0)
	var a1 := base + signf(bend) * acos(cos_a)
	var joint := root + Vector2.from_angle(a1) * l1
	var reach := root + to_target.normalized() * dist
	var a2 := (reach - joint).angle()
	return PackedFloat32Array([a1, a2])


## Posicao da junta do meio para os angulos dados (usado nos testes e no debug).
static func joint_position(root: Vector2, a1: float, l1: float) -> Vector2:
	return root + Vector2.from_angle(a1) * l1
