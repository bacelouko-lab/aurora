## Tela de inventario: o personagem ao vivo com os 3 espacos do corpo a
## esquerda, a bolsa de 20 espacos e a ficha do item a direita.
class_name InventoryPanel
extends Control

signal toggled(is_open: bool)

const PANEL := Vector2(1112, 628)
const CELL := Vector2(98, 92)
const COLUMNS := 5
const GRID := Vector2(552, 74)
const STAGE := Rect2(28, 74, 330, 392)

var hero: Hero
var bag_cells: Array[BagCell] = []
var body_cells: Array[BagCell] = []
var _preview: PaperDoll
var _stats_label: Label
var _count_label: Label
var _details := ItemDetails.new()
var _panel := Control.new()
var _hovered: BagCell


func setup(p_hero: Hero) -> void:
	hero = p_hero
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0.07, 0.09, 0.2, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	_panel.custom_minimum_size = PANEL
	_panel.draw.connect(func() -> void: UiStyle.frame(_panel, Rect2(Vector2.ZERO, PANEL), UiStyle.PAPER, true, 5, 22))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(_panel)
	add_child(center)
	_build_character()
	_build_bag()
	hero.bag.changed.connect(refresh)
	refresh()


func toggle() -> void:
	visible = not visible
	_hovered = null
	refresh()
	toggled.emit(visible)


func refresh() -> void:
	var equipment := hero.visual.equipment
	_preview.equipment.copy_from(equipment)
	for cell: BagCell in bag_cells:
		cell.show_item(hero.bag.item_at(cell.index))
	for cell: BagCell in body_cells:
		cell.show_item(equipment.get_equipped(cell.slot))
	_count_label.text = "Bolsa  %d / %d" % [hero.bag.count(), HeroBag.CAPACITY]
	_stats_label.text = "Ataque  %d\nDefesa  %d\nVelocidade  +%d%%" % [
		hero.stats.base_attack + int(equipment.total(&"attack")), int(equipment.total(&"defense")), roundi(equipment.total(&"move_speed") * 100.0)]
	_show_details()


func _build_character() -> void:
	_place(UiStyle.label("Inventário", 30, UiStyle.NAVY), Vector2(28, 20))
	var stage := Control.new()
	stage.clip_contents = true
	stage.position = STAGE.position
	stage.size = STAGE.size
	stage.draw.connect(func() -> void:
		stage.draw_style_box(UiStyle.box(Color("bfe3ec"), UiStyle.NAVY, 4, 16), Rect2(Vector2.ZERO, STAGE.size))
		stage.draw_colored_polygon(Ink.ellipse(Vector2(165, 350), Vector2(116, 20)), Color("7ed05c"))
		stage.draw_colored_polygon(Ink.ellipse(Vector2(165, 348), Vector2(76, 11)), Color("54a94c")))
	_preview = preload("res://character/paper_doll.tscn").instantiate()
	_preview.self_driven = true
	_preview.position = Vector2(160, 348)
	_preview.scale = Vector2(1.32, 1.32)
	stage.add_child(_preview)
	_panel.add_child(stage)
	for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
		var at := Vector2(382, STAGE.position.y + 26 + slot * 128)
		_place(UiStyle.label(UiStyle.SLOT_NAMES[slot], 17, UiStyle.NAVY), at - Vector2(0, 27))
		var cell := _make_cell(-1, slot, at, Vector2(112, 92))
		body_cells.append(cell)
	_stats_label = UiStyle.label("", 18, UiStyle.INK)
	_place(_stats_label, Vector2(34, 486))
	var help := UiStyle.label("I, Tab ou Esc fecha", 14, UiStyle.SOFT)
	_place(help, Vector2(34, 582))


func _build_bag() -> void:
	_count_label = UiStyle.label("", 20, UiStyle.NAVY)
	_place(_count_label, GRID - Vector2(0, 40))
	for i: int in HeroBag.CAPACITY:
		var at := GRID + Vector2(i % COLUMNS, i / COLUMNS) * (CELL + Vector2(10, 9))
		bag_cells.append(_make_cell(i, EquipmentItem.Slot.WEAPON, at, CELL))
	var sort := Button.new()
	sort.text = "Organizar"
	sort.focus_mode = Control.FOCUS_NONE
	sort.add_theme_font_override(&"font", UiStyle.bold())
	sort.add_theme_font_size_override(&"font_size", 16)
	for state: StringName in [&"normal", &"hover", &"pressed"]:
		var style := UiStyle.box(UiStyle.GOLD.lightened(0.25) if state == &"hover" else UiStyle.GOLD, UiStyle.NAVY, 3, 10)
		style.set_content_margin_all(5)
		sort.add_theme_stylebox_override(state, style)
	for tone: StringName in [&"font_color", &"font_hover_color", &"font_pressed_color"]:
		sort.add_theme_color_override(tone, UiStyle.NAVY)
	sort.size = Vector2(120, 34)
	sort.pressed.connect(func() -> void: hero.bag.sort())
	_place(sort, GRID + Vector2(410, -44))
	_details.size = Vector2(530, 122)
	_place(_details, Vector2(GRID.x, PANEL.y - 146))


func _make_cell(index: int, slot: EquipmentItem.Slot, at: Vector2, cell_size: Vector2) -> BagCell:
	var cell := BagCell.new().setup(index, slot, cell_size)
	cell.clicked.connect(_on_clicked)
	cell.dropped.connect(_on_dropped)
	cell.hovered.connect(func(over: BagCell) -> void:
		_hovered = over
		_show_details())
	_place(cell, at)
	return cell


func _place(node: Control, at: Vector2) -> void:
	node.position = at
	_panel.add_child(node)


func _show_details() -> void:
	var item := _hovered.icon.item if _hovered else null
	var worn := hero.visual.equipment.get_equipped(item.slot) if item else null
	var hint := "Clique para equipar."
	if _hovered and _hovered.is_body():
		hint = "Equipado. Clique para guardar na bolsa." if not hero.bag.is_full() else "Bolsa cheia: troque por outro item."
	_details.show_item(item, worn, hint)


func _on_clicked(cell: BagCell) -> void:
	if cell.is_body():
		hero.bag.unequip(cell.slot)
	else:
		hero.bag.equip_from(cell.index)


func _on_dropped(from: BagCell, to: BagCell) -> void:
	if to.is_body():
		if not from.is_body():
			hero.bag.equip_from(from.index)
	elif not from.is_body():
		hero.bag.move(from.index, to.index)
	elif to.icon.item and to.icon.item.slot == from.slot:
		hero.bag.equip_from(to.index)
	else:
		hero.bag.unequip(from.slot, to.index)
