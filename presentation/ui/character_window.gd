## Janela do personagem (Tab): equipamento, inventario, atributos e skills.
## Pausa o jogo enquanto aberta. Toda mudanca passa pelo GameState (servicos).
class_name CharacterWindow
extends CanvasLayer

const INV_COLUMNS := 8
const SLOT_SIZE := Vector2(92, 64)

var _root := PanelContainer.new()
var _equip_box := VBoxContainer.new()
var _inv_grid := GridContainer.new()
var _attr_box := VBoxContainer.new()
var _skill_box := VBoxContainer.new()
var _derived_label := Label.new()
var _header := Label.new()
var _message := Label.new()
var _first_focus: Control


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_layout()
	GameState.character_changed.connect(_refresh)
	GameState.stats_changed.connect(_refresh)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"inventory") or (visible and event.is_action_pressed(&"menu")):
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		_message.text = ""
		_refresh()
		if _first_focus:
			_first_focus.grab_focus.call_deferred()
	else:
		GameState.save_now()


func _build_layout() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_root.set_anchors_preset(Control.PRESET_CENTER)
	_root.custom_minimum_size = Vector2(1640, 860)
	_root.position = Vector2(-820, -430)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.98)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(18)
	_root.add_theme_stylebox_override("panel", style)
	add_child(_root)
	var outer := VBoxContainer.new()
	_root.add_child(outer)
	_header.add_theme_font_size_override("font_size", 26)
	outer.add_child(_header)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 28)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(cols)
	cols.add_child(_column("UI_EQUIPMENT", _equip_box))
	_inv_grid.columns = INV_COLUMNS
	cols.add_child(_column("UI_INVENTORY", _inv_grid))
	var right := VBoxContainer.new()
	right.add_child(_column("UI_ATTRIBUTES", _attr_box))
	right.add_child(_derived_label)
	right.add_child(_column("UI_SKILLS", _skill_box))
	cols.add_child(right)
	_message.add_theme_color_override("font_color", Color(1, 0.6, 0.4))
	outer.add_child(_message)
	var hint := Label.new()
	hint.text = "Clique no item para equipar/usar; no equipamento para tirar. Tab/Esc fecha."
	hint.modulate = Color(1, 1, 1, 0.6)
	outer.add_child(hint)


func _column(title_key: String, content: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	var title := Label.new()
	title.text = tr(title_key)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	box.add_child(title)
	box.add_child(content)
	return box


func _refresh() -> void:
	if not visible or not GameState.has_character():
		return
	var c := GameState.character
	var need := GameState.progression.exp_to_next(c.level)
	_header.text = "%s  |  %s %d  |  EXP %d / %d  |  %s %d" % [c.name, tr("UI_LEVEL"), c.level, c.exp, need, tr("UI_GOLD"), c.gold]
	_first_focus = null
	_fill_equipment(c)
	_fill_inventory(c)
	_fill_attributes(c)
	_fill_derived()
	_fill_skills(c)


func _clear(box: Node) -> void:
	for child in box.get_children():
		child.queue_free()


func _item_button(item: ItemInstance, empty_text: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = SLOT_SIZE
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 14)
	_style_slot(b, item)
	if item:
		b.text = ItemText.item_name(item)
		b.tooltip_text = ItemText.tooltip(item)
		b.add_theme_color_override("font_color", ItemInstance.RARITY_COLORS[item.rarity])
	else:
		b.text = empty_text
		b.modulate = Color(1, 1, 1, 0.45)
	if _first_focus == null:
		_first_focus = b
	return b


## Fundo de espaco de item: borda na cor da raridade, destaque no foco.
func _style_slot(b: Button, item: ItemInstance) -> void:
	var border: Color = ItemInstance.RARITY_COLORS[item.rarity] if item else Color(0.3, 0.3, 0.36)
	for state: String in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.15, 0.16, 0.21) if state == "normal" else Color(0.22, 0.24, 0.31)
		sb.border_color = Color(1, 0.85, 0.3) if state == "focus" else border.darkened(0.3)
		sb.set_border_width_all(3 if state == "focus" else 2)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(4)
		b.add_theme_stylebox_override(state, sb)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _fill_equipment(c: CharacterData) -> void:
	_clear(_equip_box)
	for slot in Equipment.Slot.size():
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = tr("SLOT_%d" % slot)
		label.custom_minimum_size = Vector2(110, 0)
		row.add_child(label)
		var b := _item_button(c.equipment.get_item(slot as Equipment.Slot), "-")
		b.custom_minimum_size = Vector2(240, 52)
		b.pressed.connect(_on_unequip.bind(slot))
		row.add_child(b)
		_equip_box.add_child(row)


func _fill_inventory(c: CharacterData) -> void:
	_clear(_inv_grid)
	for i in c.inventory.capacity:
		var b := _item_button(c.inventory.slots[i], "")
		b.pressed.connect(_on_inventory_pressed.bind(i))
		_inv_grid.add_child(b)


func _fill_attributes(c: CharacterData) -> void:
	_clear(_attr_box)
	var total := StatFormula.total_primary(c, GameState.balance, GameState.lookup)
	var top := HBoxContainer.new()
	var pts := Label.new()
	pts.text = "%s: %d" % [tr("UI_POINTS"), c.unspent_stat_points]
	pts.custom_minimum_size = Vector2(180, 0)
	top.add_child(pts)
	var reset := Button.new()
	reset.text = tr("UI_RESET")
	reset.tooltip_text = "Devolve os pontos de atributo e de skill. Gratis, so na cidade."
	reset.pressed.connect(_on_reset)
	top.add_child(reset)
	_attr_box.add_child(top)
	for i in Stats.KEYS.size():
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s  %d  (+%d)" % [tr("STAT_" + String(Stats.KEYS[i]).to_upper()), total.values[i], c.allocated.values[i]]
		label.custom_minimum_size = Vector2(180, 0)
		row.add_child(label)
		var plus := Button.new()
		plus.text = "+"
		plus.custom_minimum_size = Vector2(44, 36)
		plus.disabled = c.unspent_stat_points <= 0
		plus.pressed.connect(_on_add_stat.bind(i))
		row.add_child(plus)
		_attr_box.add_child(row)


func _fill_derived() -> void:
	var d := GameState.derived
	_derived_label.text = "HP %d  MP %d  Ataque %d  Defesa %d\nCritico %.1f%%  Esquiva %.1f%%  Vel. %.0f%%  Drop +%.1f%%" % [
		d.max_hp, d.max_mp, d.attack, d.defense, d.crit_chance * 100, d.flee * 100, d.move_speed * 100, d.drop_bonus * 100]
	_derived_label.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))


func _fill_skills(c: CharacterData) -> void:
	_clear(_skill_box)
	var pts := Label.new()
	pts.text = "%s: %d" % [tr("UI_POINTS"), c.unspent_skill_points]
	_skill_box.add_child(pts)
	var cls := GameState.lookup(c.class_id) as ClassData
	if cls == null:
		return
	for id in cls.skills:
		var skill := GameState.lookup(id) as SkillData
		if skill:
			_skill_box.add_child(_skill_row(c, skill))
	var preview := Label.new()
	preview.text = tr("CLASS_SWORDSMAN_PREVIEW") + " - nivel 10"
	preview.modulate = Color(1, 1, 1, 0.4)
	_skill_box.add_child(preview)


func _skill_row(c: CharacterData, skill: SkillData) -> HBoxContainer:
	var row := HBoxContainer.new()
	var lv := c.skill_level(skill.id)
	var unlocked := c.skill_levels.has(skill.id)
	var label := Label.new()
	label.text = "%s  %s" % [tr(skill.name_key), ("Nv %d/%d" % [lv, skill.max_level]) if unlocked else "(nivel %d)" % skill.unlock_level]
	label.tooltip_text = tr(skill.description_key)
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	label.custom_minimum_size = Vector2(260, 0)
	label.modulate = Color.WHITE if unlocked else Color(1, 1, 1, 0.4)
	row.add_child(label)
	var up := Button.new()
	up.text = "+"
	up.disabled = not GameState.progression.can_upgrade_skill(c, skill)
	up.pressed.connect(func() -> void: GameState.upgrade_skill(skill.id))
	row.add_child(up)
	if skill.kind == SkillData.Kind.ACTIVE and lv > 0:
		for slot in 4:
			var b := Button.new()
			b.text = InputRouter.get_prompt(CombatHud.SLOT_ACTIONS[slot])
			b.toggle_mode = true
			b.button_pressed = c.loadout[slot] == skill.id
			b.tooltip_text = "Colocar no atalho %d" % (slot + 1)
			b.pressed.connect(func() -> void: GameState.set_loadout(slot, skill.id))
			row.add_child(b)
	return row


func _on_inventory_pressed(index: int) -> void:
	var c := GameState.character
	var item := c.inventory.slots[index]
	if item == null:
		return
	var def := DataRegistry.get_item(item.base_id)
	if def and def.is_consumable():
		_message.text = "Use as pocoes no jogo (teclas 1 e 2)."
		return
	var res := GameState.equipment.equip_from_inventory(c, index)
	_show_result(res)


func _on_unequip(slot: int) -> void:
	_show_result(GameState.equipment.unequip(GameState.character, slot as Equipment.Slot))


func _on_add_stat(attr: int) -> void:
	GameState.allocate_stat(attr as Stats.Attr)


func _on_reset() -> void:
	if not GameState.reset_points():
		_message.text = tr("UI_RESET_TOWN_ONLY")


func _show_result(res: EquipmentService.Result) -> void:
	match res:
		EquipmentService.Result.OK: _message.text = ""
		EquipmentService.Result.LEVEL_TOO_LOW: _message.text = tr("UI_LEVEL_TOO_LOW")
		EquipmentService.Result.INVENTORY_FULL: _message.text = tr("UI_INVENTORY_FULL")
		EquipmentService.Result.WRONG_CLASS: _message.text = "Classe nao pode usar"
		_: _message.text = ""
