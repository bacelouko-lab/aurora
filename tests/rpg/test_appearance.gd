extends GutTest
## Aparencia 3D a partir do equipamento e troca de itens na sala de prova.

var fx: RpgFixtures


func before_each() -> void:
	fx = RpgFixtures.new()
	_model(&"model.sword", &"weapon", &"sword")
	_model(&"model.cap", &"head", &"")
	_model(&"model.bag", &"back", &"")
	(fx.defs[&"item.sword"] as ItemData).model_id = &"model.sword"
	var cap := fx._item(&"item.cap", ItemData.Slot.HEAD, 1, {})
	cap.model_id = &"model.cap"
	var bag := fx._item(&"item.bag", ItemData.Slot.BACK, 1, {})
	bag.model_id = &"model.bag"


func _model(id: StringName, socket: StringName, family: StringName) -> void:
	var m := ModelVisualData.new()
	m.id = id
	m.name_key = "X"
	m.socket = socket
	m.scene_path = "res://x.glb"
	m.weapon_family = family
	fx.defs[id] = m


func _character() -> CharacterData:
	return CharacterData.create_new("T", &"m", 1, 0)


func test_appearance_lists_visible_models_only() -> void:
	var c := _character()
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.sword"))
	c.equipment.put(Equipment.Slot.BACK, ItemInstance.create(&"item.bag"))
	c.equipment.put(Equipment.Slot.ARMOR, ItemInstance.create(&"item.vest"))
	var a := Appearance.from_equipment(c.equipment, fx.lookup)
	assert_eq(a.models, {&"weapon": &"model.sword", &"back": &"model.bag"})
	assert_eq(a.weapon_family, &"sword")


func test_item_without_model_is_skipped() -> void:
	var c := _character()
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.big_sword"))
	var a := Appearance.from_equipment(c.equipment, fx.lookup)
	assert_true(a.models.is_empty())
	assert_eq(a.weapon_family, &"")


func test_appearance_round_trips_as_dict() -> void:
	var c := _character()
	c.equipment.put(Equipment.Slot.HEAD, ItemInstance.create(&"item.cap"))
	var a := Appearance.from_equipment(c.equipment, fx.lookup)
	var b := Appearance.from_dict(a.to_dict())
	assert_eq(b.models, a.models)
	assert_eq(b.weapon_family, a.weapon_family)


func test_toggle_equips_then_unequips() -> void:
	var c := _character()
	var svc := EquipmentService.new(fx.lookup)
	c.inventory.add(ItemInstance.create(&"item.cap"))
	assert_eq(svc.toggle_by_base_id(c, &"item.cap"), EquipmentService.Result.OK)
	assert_eq(c.equipment.get_item(Equipment.Slot.HEAD).base_id, &"item.cap")
	assert_eq(svc.toggle_by_base_id(c, &"item.cap"), EquipmentService.Result.OK)
	assert_null(c.equipment.get_item(Equipment.Slot.HEAD))
	assert_eq(c.inventory.count(&"item.cap"), 1)


func test_toggle_weapon_swaps_with_equipped_one() -> void:
	var c := _character()
	var svc := EquipmentService.new(fx.lookup)
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.ring"))
	c.inventory.add(ItemInstance.create(&"item.sword"))
	svc.toggle_by_base_id(c, &"item.sword")
	assert_eq(c.equipment.get_item(Equipment.Slot.WEAPON).base_id, &"item.sword")


func test_toggle_missing_item_reports_no_item() -> void:
	var svc := EquipmentService.new(fx.lookup)
	assert_eq(svc.toggle_by_base_id(_character(), &"item.cap"), EquipmentService.Result.NO_ITEM)


func test_model_visual_validation() -> void:
	var m := ModelVisualData.new()
	m.id = &"model.x"
	m.name_key = "X"
	m.socket = &"weapon"
	m.scene_path = "res://x.glb"
	assert_has(m.validate(), "arma sem weapon_family")
	m.socket = &"feet"
	assert_has(m.validate(), "socket desconhecido: feet")
