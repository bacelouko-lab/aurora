extends GutTest

var fx: RpgFixtures


func before_each() -> void:
	fx = RpgFixtures.new()


func test_stacks_up_to_max_then_uses_new_slot() -> void:
	var inv := Inventory.new(3)
	var a := ItemInstance.create(&"item.potion")
	a.quantity = 60
	assert_true(inv.add(a, 99))
	var b := ItemInstance.create(&"item.potion")
	b.quantity = 60
	assert_true(inv.add(b, 99))
	assert_eq(inv.count(&"item.potion"), 120)
	assert_eq(inv.free_slots(), 1)
	assert_eq(inv.slots[0].quantity, 99)


func test_add_fails_without_changes_when_full() -> void:
	var inv := Inventory.new(1)
	assert_true(inv.add(ItemInstance.create(&"item.sword")))
	assert_false(inv.add(ItemInstance.create(&"item.vest")))
	var p := ItemInstance.create(&"item.potion")
	p.quantity = 5
	assert_false(inv.add(p, 99))
	assert_eq(inv.count(&"item.potion"), 0)


func test_consume_removes_empty_stack() -> void:
	var inv := Inventory.new(2)
	var p := ItemInstance.create(&"item.potion")
	p.quantity = 1
	inv.add(p, 99)
	assert_true(inv.consume(&"item.potion"))
	assert_eq(inv.free_slots(), 2)
	assert_false(inv.consume(&"item.potion"))


func test_equip_swaps_with_inventory() -> void:
	var c := CharacterData.new()
	var svc := EquipmentService.new(fx.lookup)
	c.inventory.add(ItemInstance.create(&"item.sword"))
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.sword"))
	var old_uid := c.equipment.get_item(Equipment.Slot.WEAPON).uid
	var new_uid := c.inventory.slots[0].uid
	assert_eq(svc.equip_from_inventory(c, 0), EquipmentService.Result.OK)
	assert_eq(c.equipment.get_item(Equipment.Slot.WEAPON).uid, new_uid)
	assert_eq(c.inventory.slots[0].uid, old_uid)


func test_level_requirement() -> void:
	var c := CharacterData.new()
	c.inventory.add(ItemInstance.create(&"item.big_sword"))
	var svc := EquipmentService.new(fx.lookup)
	assert_eq(svc.equip_from_inventory(c, 0), EquipmentService.Result.LEVEL_TOO_LOW)
	c.level = 5
	assert_eq(svc.equip_from_inventory(c, 0), EquipmentService.Result.OK)


func test_rings_fill_both_slots() -> void:
	var c := CharacterData.new()
	var svc := EquipmentService.new(fx.lookup)
	c.inventory.add(ItemInstance.create(&"item.ring"))
	c.inventory.add(ItemInstance.create(&"item.ring"))
	svc.equip_from_inventory(c, 0)
	svc.equip_from_inventory(c, 1)
	assert_not_null(c.equipment.get_item(Equipment.Slot.RING_1))
	assert_not_null(c.equipment.get_item(Equipment.Slot.RING_2))


func test_consumable_cannot_be_equipped_and_potion_is_taken() -> void:
	var c := CharacterData.new()
	var svc := EquipmentService.new(fx.lookup)
	var p := ItemInstance.create(&"item.potion")
	p.quantity = 2
	c.inventory.add(p, 99)
	assert_eq(svc.equip_from_inventory(c, 0), EquipmentService.Result.NOT_EQUIPPABLE)
	assert_eq(svc.take_potion(c, true).id, &"item.potion")
	assert_eq(c.inventory.count(&"item.potion"), 1)
	assert_null(svc.take_potion(c, false))


func test_class_requirement_accepts_previous_class() -> void:
	var def: ItemData = fx.lookup(&"item.vest")
	def.allowed_classes = [&"class.novice"]
	var c := CharacterData.new()
	c.class_id = &"class.swordsman"
	var svc := EquipmentService.new(fx.lookup)
	assert_eq(svc.check(c, ItemInstance.create(&"item.vest")), EquipmentService.Result.OK)


func test_unequip_needs_space() -> void:
	var c := CharacterData.new()
	c.inventory = Inventory.new(0)
	c.equipment.put(Equipment.Slot.ARMOR, ItemInstance.create(&"item.vest"))
	var svc := EquipmentService.new(fx.lookup)
	assert_eq(svc.unequip(c, Equipment.Slot.ARMOR), EquipmentService.Result.INVENTORY_FULL)
