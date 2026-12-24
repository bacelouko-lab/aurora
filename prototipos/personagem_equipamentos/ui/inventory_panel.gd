## Tela de equipamentos: previa ao vivo do personagem a esquerda, itens por
## slot a direita. Clicar equipa; clicar em "Sem item" desequipa.
class_name InventoryPanel
extends Control

signal toggled(is_open: bool)

const CARD := Vector2(132, 126)

var hero: Hero
var _preview: PaperDoll
var _cards: Array[Dictionary] = []
var _stats_label: Label
var _hint: Label


func setup(p_hero: Hero) -> void:
	hero = p_hero
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0.12, 0.07, 0.05, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	var style := UiStyle.box(UiStyle.PAPER, UiStyle.INK, 5, 20)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override(&"panel", style)
	center.add_child(panel)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 24)
	panel.add_child(columns)
	columns.add_child(_build_preview())
	columns.add_child(_build_items())
	hero.visual.equipment.equipment_changed.connect(func(_s: EquipmentItem.Slot, _i: EquipmentItem) -> void: refresh())
	refresh()


func toggle() -> void:
	visible = not visible
	refresh()
	toggled.emit(visible)


func refresh() -> void:
	var equipment := hero.visual.equipment
	_preview.equipment.copy_from(equipment)
	for card: Dictionary in _cards:
		var item: EquipmentItem = card["item"]
		var slot: EquipmentItem.Slot = card["slot"]
		var selected := equipment.get_equipped(slot) == item
		var button: Button = card["button"]
		var base := Color("fff8e4") if selected else UiStyle.PAPER_DARK
		var border := Color("e0952b") if selected else UiStyle.WOOD
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
			button.add_theme_stylebox_override(state, UiStyle.box(base.lightened(0.25) if state == &"hover" else base, border, 5 if selected else 3))
	_stats_label.text = "Ataque  %d\nDefesa  %d\nVelocidade  +%d%%" % [
		hero.stats.base_attack + int(equipment.total(&"attack")), int(equipment.total(&"defense")), roundi(equipment.total(&"move_speed") * 100.0)]


func _build_preview() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 12)
	box.add_child(UiStyle.label("Equipamentos", 30))
	var stage := Panel.new()
	stage.custom_minimum_size = Vector2(320, 380)
	stage.clip_contents = true
	stage.add_theme_stylebox_override(&"panel", UiStyle.box(Color("bfe3ec"), UiStyle.INK, 4, 16))
	stage.draw.connect(func() -> void:
		stage.draw_colored_polygon(Ink.ellipse(Vector2(160, 338), Vector2(112, 20)), Color("7ed05c"))
		stage.draw_colored_polygon(Ink.ellipse(Vector2(160, 336), Vector2(74, 11)), Color("54a94c")))
	_preview = preload("res://character/paper_doll.tscn").instantiate()
	_preview.self_driven = true
	_preview.position = Vector2(156, 336)
	_preview.scale = Vector2(1.32, 1.32)
	stage.add_child(_preview)
	box.add_child(stage)
	_stats_label = UiStyle.label("", 18, UiStyle.WOOD.darkened(0.2))
	box.add_child(_stats_label)
	return box


func _build_items() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
		box.add_child(UiStyle.label(UiStyle.SLOT_NAMES[slot], 20, UiStyle.WOOD))
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 10)
		box.add_child(row)
		if slot != EquipmentItem.Slot.WEAPON:
			row.add_child(_build_card(slot, null))
		for item: EquipmentItem in ItemDatabase.by_slot(slot):
			row.add_child(_build_card(slot, item))
	_hint = UiStyle.label("Clique em um item para equipar.  I, Tab ou Esc fecha.", 16, UiStyle.WOOD)
	box.add_child(_hint)
	return box


func _build_card(slot: EquipmentItem.Slot, item: EquipmentItem) -> Button:
	var button := Button.new()
	button.custom_minimum_size = CARD
	button.focus_mode = Control.FOCUS_NONE
	button.name = String(item.id).validate_node_name() if item else "vazio_%d" % slot
	button.pressed.connect(_choose.bind(slot, item))
	button.mouse_entered.connect(func() -> void:
		_hint.text = item.description if item else "Deixa este slot vazio.")
	var icon := ItemIcon.new()
	icon.position = Vector2(CARD.x * 0.5 - 40, 4)
	icon.size = Vector2(80, 80)
	icon.zoom = 1.02
	icon.item = item
	button.add_child(icon)
	var title := UiStyle.label(item.display_name if item else "Sem item", 13)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_constant_override(&"line_spacing", -4)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(8, CARD.y - 42)
	title.size = Vector2(CARD.x - 16, 36)
	button.add_child(title)
	_cards.append({"button": button, "item": item, "slot": slot})
	return button


func _choose(slot: EquipmentItem.Slot, item: EquipmentItem) -> void:
	if item:
		hero.visual.equipment.equip(item)
	else:
		hero.visual.equipment.unequip(slot)
