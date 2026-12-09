## Rola drops e gera itens com raridade e afixos (GDD, secao 6).
## Deterministico com a mesma semente do SeededRng.
class_name LootService
extends RefCounted


class Drop:
	extends RefCounted
	var gold: int = 0
	var items: Array[ItemInstance] = []


var balance: BalanceData
## Callable(id) -> GameData. Normalmente DataRegistry.get_data.
var lookup: Callable
## Afixos disponiveis (normalmente todos os AffixData do DataRegistry).
var affixes: Array[AffixData] = []


func _init(p_balance: BalanceData, p_lookup: Callable, p_affixes: Array[AffixData]) -> void:
	balance = p_balance
	lookup = p_lookup
	affixes = p_affixes


func roll(table: LootTableData, rng: SeededRng, drop_bonus: float = 0.0) -> Drop:
	var drop := Drop.new()
	if table == null:
		return drop
	if rng.chance(table.gold_chance):
		drop.gold = rng.range_int(table.gold_min, table.gold_max)
	for i in table.item_ids.size():
		if drop.items.size() >= table.max_items:
			break
		if rng.chance(table.chances[i] * (1.0 + drop_bonus)):
			var item := generate_item(table.item_ids[i], rng, drop_bonus)
			if item:
				drop.items.append(item)
	return drop


## Raridade sorteada; a SOR (drop_bonus) desloca chance do Comum para as outras.
func roll_rarity(rng: SeededRng, drop_bonus: float) -> ItemInstance.Rarity:
	var c := balance.rarity_chances
	var rare := c[2] * (1.0 + drop_bonus)
	var uncommon := c[1] * (1.0 + drop_bonus)
	var r := rng.range_float(0.0, 1.0)
	if r < rare:
		return ItemInstance.Rarity.RARE
	if r < rare + uncommon:
		return ItemInstance.Rarity.UNCOMMON
	return ItemInstance.Rarity.COMMON


func generate_item(base_id: StringName, rng: SeededRng, drop_bonus: float = 0.0) -> ItemInstance:
	var def: ItemData = lookup.call(base_id) as ItemData
	if def == null:
		return null
	if def.is_consumable():
		return ItemInstance.create(base_id, def.level)
	var rarity := roll_rarity(rng, drop_bonus)
	var item := ItemInstance.create(base_id, def.level, rarity)
	var count := 0
	match rarity:
		ItemInstance.Rarity.UNCOMMON:
			count = rng.range_int(balance.uncommon_affixes.x, balance.uncommon_affixes.y)
		ItemInstance.Rarity.RARE:
			count = rng.range_int(balance.rare_affixes.x, balance.rare_affixes.y)
	_add_affixes(item, def, count, rng)
	return item


## Sorteia afixos diferentes entre si, permitidos para o slot, pelo peso.
func _add_affixes(item: ItemInstance, def: ItemData, count: int, rng: SeededRng) -> void:
	var pool: Array[AffixData] = []
	for a in affixes:
		if def.slot in a.allowed_slots:
			pool.append(a)
	var scale := balance.rare_affix_value_scale if item.rarity == ItemInstance.Rarity.RARE else 1.0
	for _i in count:
		if pool.is_empty():
			return
		var picked := _weighted_pick(pool, rng)
		pool.erase(picked)
		var r := picked.value_range(item.level)
		var value := rng.range_float(r.x, r.y) * scale
		value = snappedf(value, 0.001) if picked.percent else float(maxi(1, roundi(value)))
		item.add_affix(picked.id, value)


func _weighted_pick(pool: Array[AffixData], rng: SeededRng) -> AffixData:
	var total := 0.0
	for a in pool:
		total += a.weight
	var r := rng.range_float(0.0, total)
	for a in pool:
		r -= a.weight
		if r <= 0.0:
			return a
	return pool.back()
