## Dados de quadro (frame data) de um ataque ou skill.
## Todo ataque do jogo e descrito aqui, nunca no codigo: quando a hitbox liga,
## quando pode ser cancelado, o que acontece no alvo e quanto custa.
## Tempos em quadros de fisica (60 por segundo).
class_name AttackData
extends GameData

enum Kind { AUTO, SKILL, SPECIAL, ENEMY }
enum DamageType { PHYSICAL, MAGIC }
enum Reaction { HITSTUN, KNOCKBACK, LAUNCH, KNOCKDOWN }

@export var kind: Kind = Kind.AUTO
@export_group("Tempo (quadros)")
@export var startup: int = 6
@export var active: int = 4
@export var recovery: int = 12
## Quadro (contado do inicio) a partir do qual o ataque pode ser cancelado.
@export var cancel_from: int = 12
@export_group("Hitbox")
@export var hitbox_size := Vector2(110, 70)
## Posicao do centro da hitbox, com o personagem virado para a direita.
@export var hitbox_offset := Vector2(70, -60)
## Quantos acertos o ataque da no mesmo alvo durante os quadros ativos.
@export var hits: int = 1
@export_group("Efeito")
@export var damage_type: DamageType = DamageType.PHYSICAL
@export var damage_scale: float = 1.0
@export var reaction: Reaction = Reaction.HITSTUN
@export var hitstun: int = 18
## Forca aplicada no alvo (x para frente do atacante, y negativo = para cima).
@export var push := Vector2(120, 0)
@export var hitstop: int = 4
@export var energy_gain: float = 4.0
@export_group("Movimento do atacante")
## Velocidade aplicada ao atacante durante o ataque (avanco).
@export var lunge := Vector2.ZERO
@export var usable_in_air: bool = false
@export_group("Custo")
@export var mp_cost: float = 0.0
@export var energy_cost: float = 0.0
@export var cooldown: float = 0.0


func total_frames() -> int:
	return startup + active + recovery


func is_active_frame(frame: int) -> bool:
	return frame >= startup and frame < startup + active


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("attack."):
		errors.append("id de ataque deve comecar com 'attack.'")
	if startup < 0 or active < 1 or recovery < 0:
		errors.append("tempos invalidos (startup >= 0, active >= 1, recovery >= 0)")
	if cancel_from > total_frames():
		errors.append("cancel_from maior que a duracao do ataque")
	if hits < 1:
		errors.append("hits deve ser >= 1")
	return errors
