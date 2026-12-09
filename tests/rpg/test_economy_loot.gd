extends GutTest

var fx: RpgFixtures


func before_each() -> void:
	fx = RpgFixtures.new()


func test_gold_records_source() -> void:
	var c := CharacterData.new()
	var eco := EconomyService.new()
	eco.add_gold(c, 50, &"drop.enemy.test")
	assert_false(eco.spend_gold(c, 80, &"shop"))
	assert_true(eco.spend_gold(c, 30, &"shop"))
	assert_eq(c.gold, 20)
	assert_eq(eco.ledger.size(), 2)
	assert_eq(eco.ledger[0]["source"], "drop.enemy.test")
	assert_eq(eco.ledger[1]["delta"], -30)


func _table() -> LootTableData:
	var t := LootTableData.new()
	t.id = &"loot.test"
	t.gold_chance = 1.0
	t.gold_min = 5
	t.gold_max = 5
	t.item_ids = [&"item.sword", &"item.potion"]
	t.chances = PackedFloat32Array([1.0, 1.0])
	return t


func test_roll_is_deterministic_with_seed() -> void:
	var loot := LootService.new(fx.balance, fx.lookup, fx.affixes())
	var a := loot.roll(_table(), SeededRng.new(42))
	var b := loot.roll(_table(), SeededRng.new(42))
	assert_eq(a.gold, 5)
	assert_eq(a.items.size(), 2)
	assert_eq(a.items[0].rarity, b.items[0].rarity)
	assert_eq(a.items[0].affixes.size(), b.items[0].affixes.size())


func test_affix_count_matches_rarity() -> void:
	var loot := LootService.new(fx.balance, fx.lookup, fx.affixes())
	var rng := SeededRng.new(7)
	var seen := {}
	for i in 400:
		var item := loot.generate_item(&"item.sword", rng)
		seen[item.rarity] = true
		match item.rarity:
			ItemInstance.Rarity.COMMON: assert_eq(item.affixes.size(), 0)
			ItemInstance.Rarity.UNCOMMON: assert_between(item.affixes.size(), 1, 2)
			ItemInstance.Rarity.RARE: assert_eq(item.affixes.size(), 3, "so ha 3 afixos de arma no teste")
	assert_true(seen.has(ItemInstance.Rarity.RARE), "400 rolagens devem ter algum raro")


func test_affixes_respect_slot_and_are_unique() -> void:
	var loot := LootService.new(fx.balance, fx.lookup, fx.affixes())
	var rng := SeededRng.new(3)
	for i in 200:
		var item := loot.generate_item(&"item.ring", rng)
		var ids := {}
		for a in item.affixes:
			assert_eq(a["id"], &"affix.str", "anel so aceita affix.str no teste")
			assert_false(ids.has(a["id"]))
			ids[a["id"]] = true


func test_drop_bonus_raises_rarity() -> void:
	var loot := LootService.new(fx.balance, fx.lookup, fx.affixes())
	var plain := 0
	var lucky := 0
	var r1 := SeededRng.new(11)
	var r2 := SeededRng.new(11)
	for i in 2000:
		if loot.roll_rarity(r1, 0.0) != ItemInstance.Rarity.COMMON:
			plain += 1
		if loot.roll_rarity(r2, 1.0) != ItemInstance.Rarity.COMMON:
			lucky += 1
	assert_gt(lucky, plain)


func test_consumables_have_no_rarity() -> void:
	var loot := LootService.new(fx.balance, fx.lookup, fx.affixes())
	var rng := SeededRng.new(5)
	for i in 50:
		var p := loot.generate_item(&"item.potion", rng, 5.0)
		assert_eq(p.rarity, ItemInstance.Rarity.COMMON)
		assert_eq(p.affixes.size(), 0)


func test_affix_values_scale_with_item_level() -> void:
	var a: AffixData = fx.lookup(&"affix.str")
	assert_eq(a.value_range(1), Vector2(1, 2))
	assert_eq(a.value_range(20), Vector2(6, 12))
