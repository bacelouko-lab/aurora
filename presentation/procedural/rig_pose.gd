## Uma pose do boneco: angulos das juntas em graus e o deslocamento do quadril.
## Convencao (personagem olhando para a direita):
## - ombro e quadril (perna): 0 = pendurado para baixo, positivo = para a frente
##   (90 = horizontal a frente, 180 = para cima);
## - cotovelo: positivo dobra o antebraco para a frente; joelho: positivo dobra
##   o pe para tras; pulso: positivo gira a espada para a frente;
## - tronco, cabeca e rot (corpo todo): positivo inclina para a frente;
## - sq: esticar (+) ou achatar (-) o corpo (squash and stretch).
class_name RigPose
extends RefCounted

const KEYS: Array[StringName] = [
	&"x", &"y", &"rot", &"torso", &"head",
	&"sh_f", &"el_f", &"wr_f", &"sh_b", &"el_b",
	&"hip_f", &"kn_f", &"hip_b", &"kn_b", &"sq",
]

var v: Dictionary[StringName, float] = {}


func _init(values: Dictionary = {}) -> void:
	for k in KEYS:
		v[k] = float(values.get(k, 0.0))


func get_value(key: StringName) -> float:
	return v.get(key, 0.0)


func copy() -> RigPose:
	return RigPose.new(v)


## Mistura [param a] e [param b] (t = 0 da a, t = 1 da b).
static func lerp_pose(a: RigPose, b: RigPose, t: float) -> RigPose:
	var out := RigPose.new()
	for k in KEYS:
		out.v[k] = lerpf(a.v[k], b.v[k], t)
	return out


## Aproxima esta pose de [param target] com suavizacao exponencial
## ([param rate] por segundo; maior = mais rapido).
func approach(target: RigPose, rate: float, delta: float) -> void:
	var t := 1.0 - exp(-rate * delta)
	for k in KEYS:
		v[k] = lerpf(v[k], target.v[k], t)


## Soma deslocamentos (respiracao, balanco, tremor) por cima da pose.
func add(offsets: Dictionary) -> RigPose:
	var out := copy()
	for k: StringName in offsets:
		out.v[k] = out.v.get(k, 0.0) + float(offsets[k])
	return out
