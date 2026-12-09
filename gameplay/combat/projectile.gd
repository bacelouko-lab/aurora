## Projetil de monstro (esporo, onda de fogo, brasa): anda sozinho, acerta o
## jogador pela HitboxComponent com os atributos de quem atirou e some ao
## acertar, ao tocar o chao ou ao fim do tempo. O visual vem pelo EventBus.
class_name Projectile
extends Node2D

## Visual (ex.: "projectile.spore"), lido pela apresentacao.
var visual_id: StringName = &""
var velocity := Vector2.ZERO
var gravity: float = 0.0
var lifetime: float = 3.0
## Some ao tocar o mundo (camada 1). A onda de fogo desliza no chao e nao some.
var dies_on_world := true
## Continua depois de acertar (onda de fogo).
var pierce := false
var age: float = 0.0
var _stats: DerivedStats
var _hitbox := HitboxComponent.new()
var _attack: AttackData


## Cria e solta o projetil em [param parent].
static func launch(parent: Node, attack: AttackData, stats: DerivedStats, at: Vector2, vel: Vector2, visual: StringName) -> Projectile:
	var p := Projectile.new()
	p._attack = attack
	p._stats = stats
	p.position = at
	p.velocity = vel
	p.visual_id = visual
	parent.add_child(p)
	return p


func _ready() -> void:
	_hitbox.collision_layer = 1 << 5      # enemy_hitbox
	_hitbox.collision_mask = 1 << 6       # player_hurtbox
	add_child(_hitbox)
	_hitbox.begin(_attack, signf(velocity.x) if velocity.x != 0.0 else 1.0)
	_hitbox.set_active(true)
	_hitbox.hit_landed.connect(_on_hit)
	EventBus.projectile_spawned.emit(self)


## Quem atirou: o dano usa estes atributos.
func get_combat_stats() -> DerivedStats:
	return _stats


func direction() -> float:
	return signf(velocity.x) if velocity.x != 0.0 else 1.0


func _physics_process(delta: float) -> void:
	age += delta
	velocity.y += gravity * delta
	position += velocity * delta
	if age >= lifetime or (dies_on_world and _touches_world()):
		finish()


func _touches_world() -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = global_position
	q.collision_mask = 1 << 0
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func _on_hit(_t: HurtboxComponent, _i: HitInfo) -> void:
	if not pierce:
		finish()


func finish() -> void:
	if is_queued_for_deletion():
		return
	EventBus.projectile_ended.emit(visual_id, global_position)
	queue_free()
