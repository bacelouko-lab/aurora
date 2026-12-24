## Um golpe: quadros-chave, janela de acerto e impulso.
class_name AttackMove
extends RefCounted

var id: StringName
## Cada chave: [tempo, DollPose, expoente da curva ate ela].
var keys: Array[Array] = []
var duration := 0.4
var hit_start := 0.13
var hit_end := 0.18
## A partir daqui o proximo golpe pode comecar.
var chain_time := 0.22
var lunge := 220.0
var damage := 1.0
var knockback := Vector2(180, -120)
var hit_stop := 0.05
var shake := 3.0
## Area de acerto relativa ao personagem: x e multiplicado pelo alcance.
var arc_top := -150.0
var arc_bottom := 0.0
## Alcance minimo, mesmo com arma curta ou sem arma.
var min_reach := 0.0
## Desenha o rastro da lamina?
var trail := true


func sample(time: float) -> DollPose:
	var first: DollPose = keys[0][1]
	if time <= float(keys[0][0]):
		return first
	for i: int in range(1, keys.size()):
		var t0: float = keys[i - 1][0]
		var t1: float = keys[i][0]
		if time <= t1:
			var u := (time - t0) / (t1 - t0)
			return DollPose.blend(keys[i - 1][1], keys[i][1], ease(u, keys[i][2]))
	return keys[-1][1]


func is_active(time: float) -> bool:
	return time >= hit_start and time <= hit_end
