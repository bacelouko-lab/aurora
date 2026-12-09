extends GutTest

const ROOT := "user://test_saves"
var saves: SaveService


func before_each() -> void:
	saves = SaveService.new(ROOT)
	for i in SaveService.SLOT_COUNT:
		saves.delete_slot(i)


func _sample() -> CharacterData:
	var c := CharacterData.create_new("Teste", &"f", 2, 1)
	c.level = 4
	c.exp = 123
	c.gold = 77
	c.allocated.add_attr(Stats.Attr.DEX, 3)
	c.unspent_stat_points = 2
	c.skill_levels[&"skill.slash"] = 3
	c.loadout[1] = &"skill.slash"
	var sword := ItemInstance.create(&"item.sword", 1, ItemInstance.Rarity.RARE)
	sword.add_affix(&"affix.crit", 0.025)
	sword.add_affix(&"affix.str", 3.0)
	c.equipment.put(Equipment.Slot.WEAPON, sword)
	var p := ItemInstance.create(&"item.potion")
	p.quantity = 12
	c.inventory.add(p, 99)
	return c


func test_round_trip_keeps_everything() -> void:
	var c := _sample()
	assert_eq(saves.save(1, c), OK)
	var res := saves.load_slot(1)
	assert_eq(res["status"], SaveService.LoadStatus.OK)
	var l: CharacterData = res["character"]
	assert_eq(JSON.stringify(l.to_dict(), "", true), JSON.stringify(c.to_dict(), "", true), "mesmo conteudo depois do JSON")
	assert_eq(l.name, "Teste")
	assert_eq(l.body, &"f")
	assert_eq(l.level, 4)
	assert_eq(l.allocated.get_attr(Stats.Attr.DEX), 3)
	assert_eq(l.skill_level(&"skill.slash"), 3)
	assert_eq(l.loadout[1], &"skill.slash")
	var w := l.equipment.get_item(Equipment.Slot.WEAPON)
	assert_eq(w.rarity, ItemInstance.Rarity.RARE)
	assert_eq(w.affixes.size(), 2)
	assert_almost_eq(float(w.affixes[0]["value"]), 0.025, 0.0001)
	assert_eq(l.inventory.count(&"item.potion"), 12)


func test_empty_slot() -> void:
	assert_eq(saves.load_slot(2)["status"], SaveService.LoadStatus.EMPTY)


func test_corrupt_file_falls_back_to_backup() -> void:
	var c := _sample()
	saves.save(0, c)
	c.level = 5
	saves.save(0, c)   # o primeiro vira .bak
	var f := FileAccess.open(saves.slot_path(0), FileAccess.WRITE)
	f.store_string("{ quebrado")
	f.close()
	var res := saves.load_slot(0)
	assert_eq(res["status"], SaveService.LoadStatus.RESTORED_BACKUP)
	assert_eq((res["character"] as CharacterData).level, 4)


func test_edited_file_fails_hash() -> void:
	saves.save(2, _sample())
	var text := FileAccess.get_file_as_string(saves.slot_path(2)).replace("\"gold\": 77", "\"gold\": 99999")
	var f := FileAccess.open(saves.slot_path(2), FileAccess.WRITE)
	f.store_string(text)
	f.close()
	assert_eq(saves.load_slot(2)["status"], SaveService.LoadStatus.CORRUPT)


func test_summary() -> void:
	saves.save(1, _sample())
	assert_eq(saves.summary(1)["level"], 4)
	assert_eq(saves.summary(0), {})
