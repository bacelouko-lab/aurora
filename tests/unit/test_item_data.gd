extends GutTest


func _item(id: StringName, key: String = "KEY") -> ItemData:
	var item := ItemData.new()
	item.id = id
	item.name_key = key
	return item


func test_valid_item_has_no_errors() -> void:
	assert_eq(_item(&"item.ok").validate().size(), 0)


func test_id_without_type_prefix_is_invalid() -> void:
	assert_gt(_item(&"sword").validate().size(), 0)


func test_item_id_must_start_with_item() -> void:
	assert_gt(_item(&"skill.slash").validate().size(), 0)


func test_empty_name_key_is_invalid() -> void:
	assert_gt(_item(&"item.ok", "").validate().size(), 0)


func test_visible_slots() -> void:
	var item := _item(&"item.x")
	for slot: ItemData.Slot in [ItemData.Slot.WEAPON, ItemData.Slot.HEAD, ItemData.Slot.BACK]:
		item.slot = slot
		assert_true(item.is_visible_slot())
	item.slot = ItemData.Slot.BOOTS
	assert_false(item.is_visible_slot())
