## Uma pose do personagem, em numeros. O animador so produz poses; o esqueleto
## so consome poses. Angulos em graus (0 = para a frente, 90 = para baixo).
class_name DollPose
extends RefCounted

## Deslocamento do quadril em relacao ao repouso.
var hip := Vector2.ZERO
## Inclinacao do tronco e da cabeca.
var lean := 0.0
var head := 0.0
var head_offset := Vector2.ZERO
## Maos relativas aos respectivos ombros.
var hand_f := Vector2(-3, 38)
var hand_b := Vector2(6, 36)
## Direcao da lamina.
var weapon := 28.0
## Tornozelos no espaco do personagem (chao = y -12) e giro dos pes.
var foot_f := Vector2(-15, -12)
var foot_b := Vector2(15, -12)
var foot_f_rot := 0.0
var foot_b_rot := 0.0
## Squash and stretch: positivo estica, negativo amassa.
var stretch := 0.0
## Giro do corpo inteiro.
var spin := 0.0


static func make(values: Dictionary) -> DollPose:
	var pose := DollPose.new()
	for key: String in values:
		pose.set(key, values[key])
	return pose


static func blend(a: DollPose, b: DollPose, t: float) -> DollPose:
	var p := DollPose.new()
	p.hip = a.hip.lerp(b.hip, t)
	p.lean = lerpf(a.lean, b.lean, t)
	p.head = lerpf(a.head, b.head, t)
	p.head_offset = a.head_offset.lerp(b.head_offset, t)
	p.hand_f = _blend_hand(a.hand_f, b.hand_f, t)
	p.hand_b = _blend_hand(a.hand_b, b.hand_b, t)
	p.weapon = lerpf(a.weapon, b.weapon, t)
	p.foot_f = a.foot_f.lerp(b.foot_f, t)
	p.foot_b = a.foot_b.lerp(b.foot_b, t)
	p.foot_f_rot = lerpf(a.foot_f_rot, b.foot_f_rot, t)
	p.foot_b_rot = lerpf(a.foot_b_rot, b.foot_b_rot, t)
	p.stretch = lerpf(a.stretch, b.stretch, t)
	p.spin = lerpf(a.spin, b.spin, t)
	return p


## Igual a blend, mas a arma vai pelo caminho mais curto (troca de estado).
static func crossfade(a: DollPose, b: DollPose, t: float) -> DollPose:
	var p := blend(a, b, t)
	p.weapon = rad_to_deg(lerp_angle(deg_to_rad(a.weapon), deg_to_rad(b.weapon), t))
	return p


## A mao percorre um arco em volta do ombro em vez de cortar em linha reta.
static func _blend_hand(a: Vector2, b: Vector2, t: float) -> Vector2:
	var straight := a.lerp(b, t)
	var radius := lerpf(a.length(), b.length(), t)
	if straight.length() < 4.0:
		return straight
	return straight.lerp(straight.normalized() * radius, 0.75)
