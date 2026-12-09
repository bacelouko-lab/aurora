## Quando um monstro morre: concede EXP e rola o loot (pelos servicos do
## GameState) e solta os drops no chao. Coleta passa pelo GameState.
class_name RewardSpawner
extends Node2D

var _rng := SeededRng.new()
var _last_full_warning: int = -10000


func _ready() -> void:
	EventBus.actor_died.connect(_on_actor_died)


func _on_actor_died(actor: Node) -> void:
	var enemy := actor as Enemy
	if enemy == null or enemy.data == null or not GameState.has_character():
		return
	var d := enemy.data
	if d.exp > 0:
		GameState.grant_exp(d.exp, d.level, StringName("kill." + String(d.id)))
	if d.loot_table_id == &"":
		return
	var table := DataRegistry.get_data(d.loot_table_id) as LootTableData
	var drop := GameState.loot.roll(table, _rng, GameState.derived.drop_bonus)
	var at := enemy.global_position + Vector2(0, -40)
	if drop.gold > 0:
		spawn_gold(drop.gold, at)
	for item in drop.items:
		spawn_item(item, at)


func spawn_item(item: ItemInstance, at: Vector2) -> void:
	_add(LootDrop.make_item(item, at))


func spawn_gold(amount: int, at: Vector2) -> void:
	_add(LootDrop.make_gold(amount, at))


func _add(d: LootDrop) -> void:
	d.collected.connect(_on_collected)
	add_child.call_deferred(d)
	if d.item:
		EventBus.item_dropped.emit(d.item.base_id, d.position)


func _on_collected(d: LootDrop) -> void:
	if d.item == null:
		GameState.economy.add_gold(GameState.character, d.gold, &"pickup.gold")
		d.queue_free()
	elif GameState.pick_up(d.item):
		EventBus.toast.emit("+ " + tr(DataRegistry.get_data(d.item.base_id).name_key), ItemInstance.RARITY_COLORS[d.item.rarity])
		d.queue_free()
	elif Time.get_ticks_msec() - _last_full_warning > 2000:
		_last_full_warning = Time.get_ticks_msec()
		EventBus.toast.emit(tr("UI_INVENTORY_FULL"), Color(1, 0.4, 0.4))
