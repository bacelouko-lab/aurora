## Base dos monstros de quatro patas (Lobo de Slime, Alfa, lobinhos): patas
## que andam em pares cruzados, rabo abanando, cabeca que respira, mandibula
## que abre na mordida e olhos por estado. Pecas ausentes sao ignoradas.
## Nomes das pecas: leg_ff, leg_bf (patas de longe), tail, torso, leg_fn,
## leg_bn (patas de perto), mane, jaw, head, eyes.
class_name QuadrupedVisual
extends PartMonsterVisual

## Graus de abertura da patas ao andar e do rabo.
var leg_swing := 18.0
var tail_wag := 8.0
var step_rate := 11.0


func _animate(state: int, _delta: float) -> void:
	_animate_legs(state)
	_pose(&"tail", sin(_time * 4.0) * tail_wag + (12.0 if state == Enemy.State.ATTACK else 0.0))
	var breathe := sin(_time * 2.4)
	_pose(&"torso", 0.0, Vector2(0, breathe * 3.0))
	_pose(&"mane", breathe * 2.0, Vector2(0, breathe * 4.0))
	_animate_head(state, breathe)
	_set_tex(&"eyes", _eyes_file(state))


func _animate_legs(state: int) -> void:
	var c := sin(_time * step_rate) if _moving() else 0.0
	var a := leg_swing
	if state == Enemy.State.ATTACK and not enemy.is_telegraphing() and enemy.current_attack() and enemy.current_attack().lunge.x > 0.0:
		# Salto: patas da frente esticam para a frente (arte olha para a esquerda).
		_pose(&"leg_fn", 40.0)
		_pose(&"leg_ff", 30.0)
		_pose(&"leg_bn", -35.0)
		_pose(&"leg_bf", -28.0)
		return
	_pose(&"leg_fn", c * a, Vector2(0, -maxf(0.0, c) * 10.0))
	_pose(&"leg_bf", c * a, Vector2(0, -maxf(0.0, c) * 10.0))
	_pose(&"leg_ff", -c * a, Vector2(0, -maxf(0.0, -c) * 10.0))
	_pose(&"leg_bn", -c * a, Vector2(0, -maxf(0.0, -c) * 10.0))


func _animate_head(state: int, breathe: float) -> void:
	var head_rot := breathe * 2.0
	var head_off := Vector2.ZERO
	var jaw := 0.0
	# Angulos na arte virada para a esquerda: positivo levanta o focinho e
	# negativo na mandibula abre a boca.
	if enemy.is_telegraphing():
		head_rot = -8.0
		head_off = Vector2(10, 14)       # abaixa e prepara
	elif state == Enemy.State.ATTACK:
		head_rot = 6.0
		head_off = Vector2(-16, -6)
		jaw = -32.0
	elif state == Enemy.State.HITSTUN:
		head_rot = -6.0
		jaw = -14.0
	elif state in [Enemy.State.KNOCKDOWN, Enemy.State.DEAD]:
		head_rot = -18.0
		head_off = Vector2(0, 30)
	_pose(&"head", head_rot, head_off)
	_pose(&"jaw", jaw, head_off)


func _eyes_file(state: int) -> String:
	return _eyes_for(state, "olhos_bravos", "olhos_fechados", "olhos_tontos")
