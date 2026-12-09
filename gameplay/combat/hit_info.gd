## Tudo que o alvo precisa saber sobre um golpe recebido.
class_name HitInfo
extends RefCounted

var attacker: Node2D
var attack: AttackData
## Direcao horizontal do golpe: 1 = para a direita, -1 = para a esquerda.
var direction: float = 1.0
## Multiplicador de dano (nivel da skill).
var multiplier: float = 1.0
var damage: int = 0
var is_crit: bool = false


func pushed() -> Vector2:
	return Vector2(attack.push.x * direction, attack.push.y)
