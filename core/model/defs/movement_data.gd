## Parametros de movimento de um personagem (velocidades, pulo, dash, esquiva).
## Velocidades em pixels por segundo; tempos em quadros (60 por segundo).
class_name MovementData
extends GameData

@export_group("Andar e pular")
@export var run_speed: float = 420.0
@export var acceleration: float = 3600.0
@export var friction: float = 4200.0
@export var air_control: float = 0.8
@export var jump_velocity: float = 980.0
## Soltar o pulo cedo corta a subida para esta fracao da velocidade (pulo curto).
@export var min_jump_ratio: float = 0.45
@export var gravity: float = 2600.0
@export var max_fall_speed: float = 1500.0
## Quadros apos sair da plataforma em que ainda da para pular.
@export var coyote_frames: int = 6
@export_group("Dash")
@export var dash_speed: float = 1150.0
@export var dash_frames: int = 12
@export var dash_cooldown: float = 0.8
## Quadro do dash a partir do qual qualquer acao pode cancelar.
@export var dash_cancel_from: int = 6
@export_group("Esquiva")
@export var dodge_speed: float = 760.0
@export var dodge_frames: int = 20
@export var dodge_iframes: int = 15
@export var dodge_cooldown: float = 2.0
@export var dodge_energy_cost: float = 25.0
@export var dodge_cancel_from: int = 14
@export_group("Combate")
## Quadros em que um input fica guardado esperando a janela de cancel.
@export var input_buffer_frames: int = 6


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("movement."):
		errors.append("id de movimento deve comecar com 'movement.'")
	if dodge_iframes > dodge_frames:
		errors.append("dodge_iframes maior que dodge_frames")
	return errors
