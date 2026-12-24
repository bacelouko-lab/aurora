## HUD: retrato, vida, energia, experiencia, combo e atalhos de equipamento.
class_name Hud
extends Control

const SLOT := Vector2(62, 62)

var hero: Hero
var combo := 0
var _combo_time := 0.0
var _combo_pop := 0.0
var _shown_health := 1.0
var _icons: Array[ItemIcon] = []
var _portrait: PaperDoll
var _skill_icons: Array[SkillIcon] = []
var _keys := Control.new()


func setup(p_hero: Hero) -> void:
	hero = p_hero
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_portrait()
	for i: int in 5:
		var icon := ItemIcon.new()
		icon.size = SLOT
		icon.zoom = 0.62
		add_child(icon)
		_icons.append(icon)
	var weapons := ItemDatabase.by_slot(EquipmentItem.Slot.WEAPON)
	for i: int in mini(3, weapons.size()):
		_icons[i].item = weapons[i]
	for skill: HeroSkill in hero.skills:
		var icon := SkillIcon.new()
		icon.skill = skill
		icon.size = SLOT - Vector2(8, 8)
		add_child(icon)
		_skill_icons.append(icon)
	_keys.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keys.draw.connect(_draw_keys)
	add_child(_keys)
	hero.visual.equipment.equipment_changed.connect(_on_equipment_changed)
	_icons[3].item = hero.visual.equipment.get_equipped(EquipmentItem.Slot.HEAD)
	_icons[4].item = hero.visual.equipment.get_equipped(EquipmentItem.Slot.BACK)


func add_combo() -> void:
	combo += 1
	_combo_time = 2.2
	_combo_pop = 1.0


func _build_portrait() -> void:
	var clip := Control.new()
	clip.clip_contents = true
	clip.position = Vector2(24, 22)
	clip.size = Vector2(84, 84)
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clip)
	_portrait = preload("res://character/paper_doll.tscn").instantiate()
	_portrait.self_driven = true
	_portrait.position = Vector2(41, 168)
	_portrait.scale = Vector2(0.82, 0.82)
	clip.add_child(_portrait)
	for hidden: StringName in [&"LegBack", &"LegFront", &"ArmBack"]:
		_portrait.rig.layer(hidden).visible = false
	_sync_portrait()


## So cabeca e costas: a arma cobriria o rosto no retrato.
func _sync_portrait() -> void:
	for slot: EquipmentItem.Slot in [EquipmentItem.Slot.HEAD, EquipmentItem.Slot.BACK]:
		var item := hero.visual.equipment.get_equipped(slot)
		if item:
			_portrait.equipment.equip(item)
		else:
			_portrait.equipment.unequip(slot)


func _on_equipment_changed(slot: EquipmentItem.Slot, item: EquipmentItem) -> void:
	if slot == EquipmentItem.Slot.HEAD:
		_icons[3].item = item
	elif slot == EquipmentItem.Slot.BACK:
		_icons[4].item = item
	_sync_portrait()


func _process(delta: float) -> void:
	_combo_time -= delta
	_combo_pop = maxf(_combo_pop - delta * 6.0, 0.0)
	if _combo_time <= 0.0:
		combo = 0
	var ratio := float(hero.stats.health) / hero.stats.max_health
	_shown_health = maxf(ratio, move_toward(_shown_health, ratio, delta * 0.45))
	for i: int in 5:
		_icons[i].position = _slot_position(i)
	for i: int in _skill_icons.size():
		_skill_icons[i].position = _slot_position(5 + i) + Vector2(4, 4)
	_update_skills()
	_keys.queue_redraw()
	queue_redraw()


func _slot_position(i: int) -> Vector2:
	return Vector2(size.x * 0.5 - 3.5 * 72.0 + i * 72.0 + 5.0 + (16.0 if i > 2 else 0.0) + (16.0 if i > 4 else 0.0), size.y - 82.0)


func _draw() -> void:
	var stats := hero.stats
	UiStyle.frame(self, Rect2(20, 18, 92, 92), Color("bfe3ec"), true, 4, 14)
	_bar(Rect2(122, 24, 272, 24), float(stats.health) / stats.max_health, _shown_health, Color("f0524a"), "%d / %d" % [stats.health, stats.max_health])
	_bar(Rect2(122, 54, 222, 18), stats.energy / stats.max_energy, 0.0, Color("3f9df0"), "%d / %d" % [int(stats.energy), int(stats.max_energy)])
	_bar(Rect2(122, 78, 222, 11), float(stats.experience) / stats.experience_needed(), 0.0, Color("ffcf56"), "")
	_text(Vector2(122, 108), "Nível %d     EXP %d / %d" % [stats.level, stats.experience, stats.experience_needed()], 14, Color.WHITE)
	_draw_slots()
	_text(Vector2(24, size.y - 42), "A/D andar   W pular   Z atacar   Shift dash", 15, Color.WHITE)
	_text(Vector2(24, size.y - 18), "X e C habilidades   I inventário", 15, Color.WHITE)
	if combo >= 2:
		var pop := 1.0 + _combo_pop * 0.35
		draw_set_transform(Vector2(size.x - 170, 130), -0.08, Vector2(pop, pop))
		_text(Vector2(0, 0), str(combo), 62, Color("ffcf3a"))
		_text(Vector2(8 + 36.0 * str(combo).length(), 0), "HITS!", 26, Color.WHITE)
		draw_set_transform(Vector2.ZERO)


func _draw_slots() -> void:
	var weapon := hero.visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	for i: int in 5:
		var rect := Rect2(_slot_position(i), SLOT)
		var active := i < 3 and _icons[i].item == weapon
		UiStyle.frame(self, rect.grow(3.0) if active else rect, Color("fff6d8") if active else (UiStyle.PAPER if i > 2 else UiStyle.PAPER_DARK), active)
		_text(rect.position + Vector2(-2, 10), str(i + 1), 17, Color.WHITE)
	for i: int in _skill_icons.size():
		var rect := Rect2(_slot_position(5 + i), SLOT)
		UiStyle.frame(self, rect, UiStyle.PAPER, _skill_icons[i].cooldown <= 0.0)


## Letra da tecla por cima do icone.
func _draw_keys() -> void:
	for i: int in _skill_icons.size():
		var at := _slot_position(5 + i) + Vector2(-2, 10)
		_keys.draw_string_outline(UiStyle.bold(), at, _skill_icons[i].skill.key_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, UiStyle.INK)
		_keys.draw_string(UiStyle.bold(), at, _skill_icons[i].skill.key_hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color.WHITE)


func _update_skills() -> void:
	for icon: SkillIcon in _skill_icons:
		var left := hero.cooldown_left(icon.skill)
		var usable := hero.stats.energy >= icon.skill.energy_cost
		if left <= 0.0 and icon.cooldown <= 0.0 and usable == icon.usable:
			continue
		icon.seconds = left
		icon.cooldown = left / icon.skill.cooldown
		icon.usable = usable
		icon.queue_redraw()


func _bar(rect: Rect2, ratio: float, ghost: float, tone: Color, text: String) -> void:
	var radius := int(rect.size.y * 0.5)
	draw_style_box(UiStyle.box(Color("3a3f63"), UiStyle.NAVY, 3, radius), rect.grow(3))
	for part: Array in [[ghost, Color("ffe0a0")], [ratio, tone]]:
		var amount: float = clampf(part[0], 0.0, 1.0)
		if amount > 0.02:
			draw_style_box(UiStyle.box(part[1], Color.TRANSPARENT, 0, radius), Rect2(rect.position, Vector2(rect.size.x * amount, rect.size.y)))
	if ratio > 0.05:
		draw_rect(Rect2(rect.position + Vector2(radius * 0.7, 2), Vector2(maxf(rect.size.x * ratio - radius * 1.4, 0.0), rect.size.y * 0.24)), Color(1, 1, 1, 0.35))
	if not text.is_empty():
		var font_size := int(rect.size.y * 0.68)
		var width := UiStyle.bold().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_text(rect.position + Vector2((rect.size.x - width) * 0.5, rect.size.y * 0.76), text, font_size, Color.WHITE)


func _text(at: Vector2, text: String, font_size: int, tone: Color) -> void:
	draw_string_outline(UiStyle.bold(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, maxi(5, font_size / 5), UiStyle.INK)
	draw_string(UiStyle.bold(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tone)
