## Definicoes em memoria para os testes de RPG (sem depender de data/).
class_name RpgFixtures
extends RefCounted

var defs: Dictionary = {}
var balance := BalanceData.new()


func _init() -> void:
	balance.id = &"balance.test"
	_item(&"item.sword", ItemData.Slot.WEAPON, 1, {"attack": 10.0})
	_item(&"item.big_sword", ItemData.Slot.WEAPON, 5, {"attack": 30.0})
	_item(&"item.ring", ItemData.Slot.RING, 1, {"str": 2.0})
	_item(&"item.vest", ItemData.Slot.ARMOR, 1, {"defense": 5.0})
	var potion := _item(&"item.potion", ItemData.Slot.CONSUMABLE, 1, {})
	potion.max_stack = 99
	potion.heal_hp_ratio = 0.3
	var affix := AffixData.new()
	affix.id = &"affix.str"
	affix.stat = &"str"
	affix.allowed_slots = [ItemData.Slot.WEAPON, ItemData.Slot.RING]
	defs[affix.id] = affix
	var affix2 := AffixData.new()
	affix2.id = &"affix.attack"
	affix2.stat = &"attack"
	affix2.allowed_slots = [ItemData.Slot.WEAPON]
	defs[affix2.id] = affix2
	var affix3 := AffixData.new()
	affix3.id = &"affix.crit"
	affix3.stat = &"crit_chance"
	affix3.percent = true
	affix3.min_per_level = 0.003
	affix3.max_per_level = 0.006
	affix3.floor_min = 0.01
	affix3.floor_max = 0.03
	affix3.allowed_slots = [ItemData.Slot.WEAPON]
	defs[affix3.id] = affix3
	var active := SkillData.new()
	active.id = &"skill.slash"
	active.attack_id = &"attack.x"
	active.unlock_level = 1
	defs[active.id] = active
	var late := SkillData.new()
	late.id = &"skill.late"
	late.attack_id = &"attack.y"
	late.unlock_level = 3
	defs[late.id] = late
	var passive := SkillData.new()
	passive.id = &"skill.vigor"
	passive.kind = SkillData.Kind.PASSIVE
	passive.unlock_level = 2
	passive.passive_per_level = {"max_hp": 15.0}
	defs[passive.id] = passive
	var cls := ClassData.new()
	cls.id = &"class.novice"
	cls.skills = [&"skill.slash", &"skill.late", &"skill.vigor"]
	defs[cls.id] = cls
	var cls2 := ClassData.new()
	cls2.id = &"class.swordsman"
	cls2.previous_class = &"class.novice"
	defs[cls2.id] = cls2


func _item(id: StringName, slot: ItemData.Slot, level: int, stats: Dictionary) -> ItemData:
	var it := ItemData.new()
	it.id = id
	it.slot = slot
	it.level = level
	it.base_stats = stats
	defs[id] = it
	return it


func lookup(id: StringName) -> GameData:
	return defs.get(id) as GameData


func affixes() -> Array[AffixData]:
	var out: Array[AffixData] = []
	for d: GameData in defs.values():
		if d is AffixData:
			out.append(d)
	return out
