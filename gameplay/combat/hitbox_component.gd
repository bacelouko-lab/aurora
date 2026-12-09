## Area de acerto de um ataque. Liga e desliga conforme o AttackData e acerta
## cada hurtbox no maximo [member AttackData.hits] vezes por ataque.
class_name HitboxComponent
extends Area2D

## Liga o desenho das hitboxes (F4 no overlay de debug).
static var debug_draw: bool = false

signal hit_landed(target: HurtboxComponent, info: HitInfo)

var attack: AttackData
var direction: float = 1.0
## Multiplicador de dano do ataque atual (nivel da skill).
var multiplier: float = 1.0
var _active := false
var _hit_counts: Dictionary = {}       # HurtboxComponent -> acertos
var _last_hit_frame: Dictionary = {}   # HurtboxComponent -> quadro do ultimo acerto
var _frames_active: int = 0
var _shape := CollisionShape2D.new()
var _rect := RectangleShape2D.new()


func _ready() -> void:
	monitoring = true
	monitorable = false
	_shape.shape = _rect
	_shape.disabled = true
	add_child(_shape)


## Prepara a hitbox para um novo ataque.
func begin(p_attack: AttackData, p_direction: float, p_multiplier: float = 1.0) -> void:
	attack = p_attack
	direction = p_direction
	multiplier = p_multiplier
	_hit_counts.clear()
	_last_hit_frame.clear()
	_frames_active = 0
	_rect.size = attack.hitbox_size
	_shape.position = Vector2(attack.hitbox_offset.x * direction, attack.hitbox_offset.y)
	set_active(false)


func set_active(value: bool) -> void:
	_active = value
	_shape.set_deferred("disabled", not value)
	queue_redraw()


func is_active() -> bool:
	return _active


func end() -> void:
	set_active(false)
	attack = null


func _physics_process(_delta: float) -> void:
	if not _active or attack == null:
		return
	_frames_active += 1
	var interval := maxi(1, attack.active / attack.hits)
	for area in get_overlapping_areas():
		var hurtbox := area as HurtboxComponent
		if hurtbox == null or hurtbox.owner_actor == owner_actor():
			continue
		var count: int = _hit_counts.get(hurtbox, 0)
		if count >= attack.hits:
			continue
		var last: int = _last_hit_frame.get(hurtbox, -999)
		if _frames_active - last < interval:
			continue
		var info := HitInfo.new()
		info.attacker = owner_actor()
		info.attack = attack
		info.direction = direction
		info.multiplier = multiplier
		if hurtbox.receive_hit(info):
			_hit_counts[hurtbox] = count + 1
			_last_hit_frame[hurtbox] = _frames_active
			hit_landed.emit(hurtbox, info)


func owner_actor() -> Node2D:
	return get_parent() as Node2D


func _process(_delta: float) -> void:
	if debug_draw or _active:
		queue_redraw()


func _draw() -> void:
	if not debug_draw or attack == null:
		return
	var color := Color(1, 0.2, 0.2, 0.45) if _active else Color(1, 1, 1, 0.12)
	draw_rect(Rect2(_shape.position - _rect.size / 2.0, _rect.size), color)
