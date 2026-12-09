## Definicao de um monstro: atributos, comportamento e ataque.
## No M3 ganha tabela de loot e EXP.
class_name EnemyData
extends GameData

enum Behavior { NONE, PATROL_CHASE }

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


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("enemy."):
		errors.append("id de monstro deve comecar com 'enemy.'")
	if max_hp <= 0.0:
		errors.append("max_hp deve ser > 0")
	return errors
