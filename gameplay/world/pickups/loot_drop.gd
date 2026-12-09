## Item no chao. Mostra o nome na cor da raridade (raro ganha um feixe de luz)
## e e coletado ao encostar no jogador. Ouro e coletado direto para a carteira.
class_name LootDrop
extends Area2D

signal collected(drop: LootDrop)

const PICKUP_DELAY := 0.4
const GRAVITY := 1800.0
const MAGNET_RANGE := 90.0

## Item do drop (null quando for ouro).
var item: ItemInstance
var gold: int = 0
var velocity := Vector2.ZERO
var _age := 0.0
var _landed := false
var _label := Label.new()
var _beam_phase := randf() * TAU


static func make_item(p_item: ItemInstance, at: Vector2) -> LootDrop:
	var d := LootDrop.new()
	d.item = p_item
	d.position = at
	return d


static func make_gold(amount: int, at: Vector2) -> LootDrop:
	var d := LootDrop.new()
	d.gold = amount
	d.position = at
	return d


func _ready() -> void:
	collision_layer = 1 << 8          # pickup
	collision_mask = 1 << 2           # player
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 28.0
	shape.shape = circle
	shape.position = Vector2(0, -16)
	add_child(shape)
	velocity = Vector2(randf_range(-160, 160), randf_range(-620, -480))
	_label.text = _caption()
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", _color())
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.position = Vector2(-120, -64)
	_label.size = Vector2(240, 24)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	body_entered.connect(_on_body)


func _caption() -> String:
	if item == null:
		return "%d %s" % [gold, tr("UI_GOLD")]
	var def := DataRegistry.get_data(item.base_id)
	var text := tr(def.name_key) if def else String(item.base_id)
	if item.quantity > 1:
		text += " x%d" % item.quantity
	return text


func _color() -> Color:
	if item == null:
		return Color(1.0, 0.85, 0.25)
	return ItemInstance.RARITY_COLORS[item.rarity]


func _physics_process(delta: float) -> void:
	_age += delta
	if not _landed:
		velocity.y += GRAVITY * delta
		var space := get_world_2d().direct_space_state
		var q := PhysicsRayQueryParameters2D.create(global_position, global_position + velocity * delta + Vector2(0, 2))
		q.collision_mask = (1 << 0) | (1 << 1)
		var hit := space.intersect_ray(q)
		if hit and velocity.y > 0.0:
			global_position = hit["position"]
			_landed = true
			velocity = Vector2.ZERO
		else:
			position += velocity * delta
	elif _age > PICKUP_DELAY:
		_magnet(delta)
	queue_redraw()


func _magnet(delta: float) -> void:
	var p := get_tree().get_first_node_in_group(&"player") as Node2D
	if p and p.global_position.distance_to(global_position) < MAGNET_RANGE:
		global_position = global_position.move_toward(p.global_position, 600.0 * delta)
		if p.global_position.distance_to(global_position) < 30.0:
			_try_collect()


func _on_body(body: Node2D) -> void:
	if body.is_in_group(&"player") and _age > PICKUP_DELAY:
		_try_collect()


func _try_collect() -> void:
	if is_queued_for_deletion():
		return
	collected.emit(self)


func _draw() -> void:
	var color := _color()
	if item and item.rarity >= ItemInstance.Rarity.RARE:
		var a := 0.25 + 0.15 * sin(_age * 4.0 + _beam_phase)
		draw_rect(Rect2(-10, -420, 20, 410), Color(color, a))
		draw_rect(Rect2(-4, -420, 8, 410), Color(color.lightened(0.4), a + 0.2))
	if item == null:
		draw_circle(Vector2(0, -12), 12.0, Color(1.0, 0.8, 0.2))
		draw_circle(Vector2(-3, -15), 4.0, Color(1, 1, 0.8))
	else:
		var bob := sin(_age * 3.0) * 4.0 if _landed else 0.0
		draw_rect(Rect2(-16, -36 + bob, 32, 32), Color(0.12, 0.12, 0.16))
		draw_rect(Rect2(-16, -36 + bob, 32, 32), color, false, 3.0)
