## Estado da sessao: personagem carregado, servicos de regra e autosave.
## Camada fina: as regras ficam nos servicos de core/services; aqui so se
## liga tudo, recalcula atributos e avisa o resto do jogo pelo EventBus.
extends Node

signal character_loaded
## Atributos derivados recalculados (equipamento, pontos, nivel, passivas).
signal stats_changed
## Inventario, equipamento, pontos ou skills mudaram (para a UI).
signal character_changed

const AUTOSAVE_SECONDS := 60.0
const BALANCE_ID := &"balance.main"

var current_slot: int = -1
var character: CharacterData
var derived := DerivedStats.new()
var balance: BalanceData
var progression: ProgressionService
var economy := EconomyService.new()
var loot: LootService
var equipment: EquipmentService
var saves := SaveService.new()
## Reset de pontos so e permitido na cidade (fora de instancias).
var in_town: bool = true
## Desliga o save em disco (testes).
var persistence_enabled: bool = true

var _dirty := false
var _autosave_left := AUTOSAVE_SECONDS


func _ready() -> void:
	setup_services()
	economy.gold_changed.connect(_on_gold_changed)


func setup_services() -> void:
	balance = DataRegistry.get_data(BALANCE_ID) as BalanceData
	if balance == null:
		push_error("[GameState] %s nao encontrado; usando padrao" % BALANCE_ID)
		balance = BalanceData.new()
	progression = ProgressionService.new(balance)
	progression.exp_changed.connect(_on_exp_changed)
	progression.leveled_up.connect(_on_level_up)
	var affixes: Array[AffixData] = []
	for a: GameData in DataRegistry.all_of(AffixData):
		affixes.append(a as AffixData)
	loot = LootService.new(balance, lookup, affixes)
	equipment = EquipmentService.new(lookup)


func lookup(id: StringName) -> GameData:
	return DataRegistry.get_data(id)


func has_character() -> bool:
	return character != null


## Carrega o slot; se estiver vazio, cria o personagem padrao.
func load_or_create(slot: int) -> void:
	current_slot = slot
	var res := saves.load_slot(slot) if persistence_enabled else {"character": null}
	var c: CharacterData = res["character"]
	var created := c == null
	if created:
		c = create_default_character()
	set_character(c)
	if created:
		save_now()


func create_default_character() -> CharacterData:
	var c := CharacterData.create_new("Aprendiz", &"m", 1, 0)
	progression.unlock_skills(c, lookup(c.class_id) as ClassData, lookup)
	c.loadout[0] = &"skill.rising_slash"
	c.special = &"skill.fury_blade"
	c.equipment.put(Equipment.Slot.WEAPON, ItemInstance.create(&"item.dagger_beginner"))
	c.equipment.put(Equipment.Slot.HEAD, ItemInstance.create(&"item.headband_beginner"))
	c.inventory.add(ItemInstance.create(&"item.sword_wood"))
	var potions := ItemInstance.create(&"item.potion_hp_small")
	potions.quantity = 5
	c.inventory.add(potions, 99)
	return c


func set_character(c: CharacterData) -> void:
	character = c
	c.equipment.changed.connect(func(_s: Equipment.Slot) -> void: notify_changed())
	c.inventory.changed.connect(notify_changed)
	recompute()
	character_loaded.emit()


func recompute() -> void:
	if character:
		derived = StatFormula.compute(character, balance, lookup)
	stats_changed.emit()


## Chame depois de qualquer mudanca no personagem.
func notify_changed() -> void:
	_dirty = true
	recompute()
	character_changed.emit()


# --- Atalhos de regra usados pela tela (cada um passa por um servico) ---

func grant_exp(amount: int, monster_level: int, source: StringName) -> void:
	if character == null:
		return
	var scaled := progression.scaled_exp(amount, monster_level, character.level)
	if progression.grant_exp(character, scaled, source) > 0:
		progression.unlock_skills(character, lookup(character.class_id) as ClassData, lookup)
		notify_changed()
		save_now()
	else:
		_dirty = true


func on_player_died() -> int:
	var lost := progression.apply_death_penalty(character)
	_dirty = true
	return lost


func allocate_stat(attr: Stats.Attr) -> bool:
	var ok := progression.allocate_stat(character, attr)
	if ok:
		notify_changed()
	return ok


func reset_points() -> bool:
	var ok := progression.reset_stats(character, in_town)
	if ok:
		progression.reset_skills(character, in_town, lookup)
		notify_changed()
	return ok


func upgrade_skill(skill_id: StringName) -> bool:
	var ok := progression.upgrade_skill(character, lookup(skill_id) as SkillData)
	if ok:
		notify_changed()
	return ok


func set_loadout(index: int, skill_id: StringName) -> void:
	for i in character.loadout.size():
		if character.loadout[i] == skill_id:
			character.loadout[i] = &""
	character.loadout[index] = skill_id
	notify_changed()


func pick_up(item: ItemInstance) -> bool:
	var def: ItemData = lookup(item.base_id) as ItemData
	var ok := character.inventory.add(item, def.max_stack if def else 1)
	if ok:
		EventBus.item_picked.emit(item.base_id)
	return ok


func save_now() -> void:
	if character == null or current_slot < 0 or not persistence_enabled:
		return
	var err := saves.save(current_slot, character)
	if err != OK:
		push_error("[GameState] falha ao salvar: %s" % error_string(err))
	_dirty = false
	_autosave_left = AUTOSAVE_SECONDS


func _process(delta: float) -> void:
	if not _dirty:
		return
	_autosave_left -= delta
	if _autosave_left <= 0.0:
		save_now()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _dirty:
			save_now()


func _on_exp_changed(amount: int, source: StringName) -> void:
	EventBus.exp_gained.emit(amount, source)


func _on_level_up(new_level: int) -> void:
	EventBus.level_up.emit(new_level)


func _on_gold_changed(total: int, delta: int, source: StringName) -> void:
	_dirty = true
	EventBus.gold_changed.emit(total, delta, source)


# --- Mapas (historia) ---

func is_map_unlocked(map_id: StringName) -> bool:
	return character != null and map_id in character.unlocked_maps


func unlock_map(map_id: StringName) -> void:
	if character == null or map_id in character.unlocked_maps:
		return
	character.unlocked_maps.append(map_id)
	EventBus.map_unlocked.emit(map_id)
	_dirty = true


func reset() -> void:
	current_slot = -1
	character = null
	derived = DerivedStats.new()
