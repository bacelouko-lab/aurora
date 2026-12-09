## Definicao de um monstro: atributos, comportamento e ataque.
## No M3 ganha tabela de loot e EXP.
class_name EnemyData
extends GameData

## RANGED: mantem distancia e atira; FLYER: voa e mergulha; BOSS: padrao de chefe.
enum Behavior { NONE, PATROL_CHASE, RANGED, FLYER, BOSS }

## Visual com arte (ex.: "enemy.slime_drop"); vazio = forma provisoria.
@export var visual_id: StringName = &""
@export var level: int = 1
## EXP base ao morrer (reduzido se o jogador estiver muitos niveis acima).
@export var exp: int = 10
## Tabela de drop (LootTableData); vazio = nao dropa nada.
@export var loot_table_id: StringName = &""
@export var max_hp: float = 120.0
@export var attack: float = 8.0
@export var defense: float = 0.0
@export var move_speed: float = 160.0
@export var behavior: Behavior = Behavior.PATROL_CHASE
@export var aggro_range: float = 520.0
@export var attack_range: float = 110.0
@export var attack_cooldown: float = 1.6
@export var attack_id: StringName = &""
## Super armor durante o proprio ataque (monstros de elite e chefes).
@export var super_armor_when_attacking: bool = false
## Multiplicador de empurrao recebido (pesados voam menos).
@export var knockback_scale: float = 1.0
@export var body_size := Vector2(90, 90)
@export var color := Color(0.55, 0.8, 0.45)
## Regenera a vida cheia depois de alguns segundos sem apanhar (boneco).
@export var regen_when_idle: bool = false
## Resistencia: so reage (atordoado) a cada N golpes; 0 = reage a todos.
@export var poise_hits: int = 0
## Quadros atordoado quando a resistencia quebra.
@export var stagger_frames: int = 90
## Monstro de elite (aparece com destaque; usado pela apresentacao).
@export var elite: bool = false

@export_group("Distancia (RANGED)")
## Velocidade do projetil (x para a frente, y para baixo); zero = ataque corpo a corpo.
@export var projectile_speed := Vector2.ZERO
## Gravidade do projetil (0 = reto).
@export var projectile_gravity: float = 0.0
## Visual do projetil (ex.: "projectile.spore").
@export var projectile_visual: StringName = &""
## Distancia que o atirador tenta manter do jogador.
@export var keep_distance: float = 0.0

@export_group("Voo (FLYER)")
## Altura em que paira acima do jogador ou do ponto inicial.
@export var hover_height: float = 0.0

@export_group("Chefe (BOSS)")
## Ataques extras do chefe, por papel: [onda de fogo, investida, brasas, uivo].
@export var skill_attack_ids: Array[StringName] = []
## Fracao da vida em que comeca a fase 2.
@export var phase2_ratio: float = 0.5
## Monstro invocado no uivo da fase 2 e quantos.
@export var summon_id: StringName = &""
@export var summon_count: int = 0
## Velocidade da onda de fogo no chao e das brasas.
@export var wave_speed: float = 700.0
@export var ember_count: int = 3


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("enemy."):
		errors.append("id de monstro deve comecar com 'enemy.'")
	if max_hp <= 0.0:
		errors.append("max_hp deve ser > 0")
	return errors
