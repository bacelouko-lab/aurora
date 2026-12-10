## HUD do combate com a arte do Art Bible: retrato, barras de HP/MP/energia,
## slots de skill, especial e pocoes com recarga, barra de EXP e combo.
## So le o estado do jogador e do personagem; nunca altera regras.
class_name CombatHud
extends CanvasLayer

const HUD := "res://art/ui/hud/"
const ICONS := "res://art/ui/icons/"
const SCALE := 0.6
const COMBO_TIMEOUT_FRAMES := 90
const SLOT_ACTIONS: Array[StringName] = [&"skill_1", &"skill_2", &"skill_3", &"skill_4"]
const PAD_SLOT_TEXT: Array[String] = ["LB+X", "LB+Y", "LB+A", "LB+B"]

## Jogador lido pelo HUD (Player 2D ou Player3D): precisa de hp, mp, energy,
## loadout, special_id, skill_level(), attack_for_slot() e get_cooldown_left().
var player: Node
var _root := Control.new()
var _bars: Array = []          # [TextureProgressBar, Label, pool getter name]
var _skill_slots: Array = []   # Dictionary por slot (4 skills + especial)
var _potion_slots: Array = []
var _exp_fill := NinePatchRect.new()
var _exp_label: Label
var _combo_label: Label
var _combo_hits: int = 0
var _combo_timer: int = 0


func _ready() -> void:
	layer = 10
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_portrait()
	_build_bars()
	_build_slots()
	_build_exp()
	_combo_label = UiTheme.label(60, Color(1, 0.9, 0.4), 12)
	_combo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_combo_label.position = Vector2(-380, 150)
	_root.add_child(_combo_label)
	EventBus.damage_dealt.connect(_on_damage)


func _tex(path: String) -> Texture2D:
	return load(path) as Texture2D


func _sprite_rect(tex: Texture2D, pos: Vector2, scale_f: float = SCALE) -> TextureRect:
	var r := TextureRect.new()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture = tex
	r.position = pos
	r.size = tex.get_size() * scale_f
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return r


# --- Retrato e barras -----------------------------------------------------------

func _build_portrait() -> void:
	var portrait := HudPortrait.new()
	portrait.position = Vector2(28, 22)
	portrait.size = Vector2(168, 168)
	_root.add_child(portrait)
	_root.add_child(_sprite_rect(_tex(HUD + "retrato_moldura.png"), Vector2(28, 22)))


func _build_bars() -> void:
	var specs := [["preenchimento_hp.png", &"hp"], ["preenchimento_mp.png", &"mp"], ["preenchimento_energia.png", &"energy"]]
	for i in specs.size():
		var bar := TextureProgressBar.new()
		# A moldura tem o miolo opaco: vai embaixo, e o preenchimento por cima.
		bar.texture_under = _tex(HUD + "barra_moldura.png")
		bar.texture_progress = _tex(HUD + String(specs[i][0]))
		bar.texture_progress_offset = Vector2(34, 13)
		bar.scale = Vector2(SCALE, SCALE)
		bar.position = Vector2(206, 30 + i * 46)
		bar.max_value = 1000
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(bar)
		var label := UiTheme.label(17, Color.WHITE, 5)
		label.position = bar.position + Vector2(40, 7)
		_root.add_child(label)
		_bars.append([bar, label, specs[i][1]])


# --- Slots ---------------------------------------------------------------------

func _build_slots() -> void:
	var y := -205.0
	var x := -420.0
	for i in 4:
		_skill_slots.append(_make_slot("slot_skill.png", Vector2(x + i * 118, y + 10), false))
	_skill_slots.append(_make_slot("slot_especial.png", Vector2(x + 4 * 118 + 4, y - 20), true))
	for i in 2:
		var slot := _make_slot("slot_pocao.png", Vector2(x + 4 * 118 + 190 + i * 128, y + 18), false)
		var icon: TextureRect = slot["icon"]
		icon.texture = _tex(ICONS + ("pocao_hp.png" if i == 0 else "pocao_mp.png"))
		var mask := ShaderMaterial.new()
		mask.shader = preload("res://presentation/ui/circle_mask.gdshader")
		mask.set_shader_parameter(&"bg_color", Color(0, 0, 0, 0))
		mask.set_shader_parameter(&"radius", 0.48)
		icon.material = mask
		_potion_slots.append(slot)


## Um slot: moldura, icone, sombra de recarga (radial), tecla e texto.
func _make_slot(frame_file: String, offset: Vector2, special: bool) -> Dictionary:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	holder.position = offset
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(holder)
	var frame_tex := _tex(HUD + frame_file)
	var frame_size := frame_tex.get_size() * SCALE
	var inner := frame_size * (0.62 if special else 0.7)
	holder.add_child(_sprite_rect(frame_tex, Vector2.ZERO))
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = inner
	icon.position = (frame_size - inner) / 2.0
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	holder.add_child(icon)
	var cooldown := TextureProgressBar.new()
	cooldown.texture_progress = _tex(HUD + "recarga_sombra.png")
	cooldown.fill_mode = TextureProgressBar.FILL_COUNTER_CLOCKWISE
	cooldown.max_value = 1000
	cooldown.scale = Vector2(inner.x / 168.0, inner.y / 169.0)
	cooldown.position = icon.position
	cooldown.modulate.a = 0.8
	holder.add_child(cooldown)
	var key_bg := _sprite_rect(_tex(HUD + "dica_tecla.png"), Vector2(frame_size.x / 2.0 - 32, frame_size.y - 22), 0.4)
	holder.add_child(key_bg)
	var key := UiTheme.label(16, Color(0.2, 0.15, 0.3), 0)
	key.size = key_bg.size
	key.position = key_bg.position + Vector2(0, 2)
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	holder.add_child(key)
	var text := UiTheme.label(15, Color.WHITE, 5)
	text.position = Vector2(6, 2)
	holder.add_child(text)
	return {"holder": holder, "icon": icon, "cooldown": cooldown, "key": key, "text": text, "special": special}


func _build_exp() -> void:
	var frame := NinePatchRect.new()
	frame.texture = _tex(HUD + "barra_exp_moldura.png")
	frame.patch_margin_left = 40
	frame.patch_margin_right = 40
	frame.patch_margin_top = 20
	frame.patch_margin_bottom = 20
	frame.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	frame.offset_top = -44
	frame.offset_bottom = -8
	frame.offset_left = 30
	frame.offset_right = -30
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_exp_fill.texture = _tex(HUD + "preenchimento_exp.png")
	_exp_fill.patch_margin_left = 12
	_exp_fill.patch_margin_right = 12
	_exp_fill.position = Vector2(34, 9)
	_exp_fill.size = Vector2(10, 18)
	frame.add_child(_exp_fill)
	_root.add_child(frame)
	_exp_label = UiTheme.label(15, Color.WHITE, 5)
	_exp_label.set_anchors_preset(Control.PRESET_CENTER)
	_exp_label.position = Vector2(-80, -12)
	frame.add_child(_exp_label)


# --- Atualizacao ---------------------------------------------------------------

func _on_damage(attacker: Node, _target: Node, _amount: int, _crit: bool) -> void:
	if attacker != null and attacker.is_in_group(&"player"):
		_combo_hits += 1
		_combo_timer = COMBO_TIMEOUT_FRAMES
		EventBus.combo_changed.emit(_combo_hits)


func _physics_process(_delta: float) -> void:
	if _combo_timer > 0:
		_combo_timer -= 1
		if _combo_timer == 0:
			_combo_hits = 0
			EventBus.combo_changed.emit(0)
	_combo_label.text = "%d HITS" % _combo_hits if _combo_hits >= 2 else ""
	_combo_label.modulate.a = clampf(_combo_timer / 30.0, 0.0, 1.0)


func _process(_delta: float) -> void:
	if player == null:
		return
	for b: Array in _bars:
		var pool: ResourcePool = player.get(b[2])
		(b[0] as TextureProgressBar).value = pool.ratio() * 1000.0
		(b[1] as Label).text = "%d / %d" % [roundi(pool.current), roundi(pool.maximum)] if b[2] != &"energy" else ""
	for i in 4:
		var loadout: Array[StringName] = player.get(&"loadout")
		_update_skill_slot(_skill_slots[i], loadout[i], _slot_key(i))
	_update_skill_slot(_skill_slots[4], player.get(&"special_id") as StringName, InputRouter.get_prompt(&"special"))
	_update_potions()
	_update_exp()


func _update_skill_slot(slot: Dictionary, id: StringName, key: String) -> void:
	var icon: TextureRect = slot["icon"]
	var cd: TextureProgressBar = slot["cooldown"]
	_set_key(slot, key)
	var def := DataRegistry.get_data(id) if id != &"" else null
	var skill := def as SkillData
	icon.texture = skill.icon if skill else null
	var text: Label = slot["text"]
	var lv: int = player.call(&"skill_level", id)
	text.text = "" if skill == null or lv <= 0 else "Nv %d" % lv
	var ratio := 0.0
	if slot["special"]:
		ratio = 1.0 - (player.get(&"energy") as ResourcePool).ratio()
	else:
		var data := player.call(&"attack_for_slot", id) as AttackData
		if data and data.cooldown > 0.0:
			ratio = clampf((player.call(&"get_cooldown_left", id) as float) / data.cooldown, 0.0, 1.0)
	cd.value = ratio * 1000.0
	icon.modulate = Color.WHITE if ratio <= 0.0 else Color(0.75, 0.75, 0.75)


func _update_potions() -> void:
	var c := GameState.character
	var ids := [&"item.potion_hp_small", &"item.potion_mp_small"]
	var actions := [&"potion_hp", &"potion_mp"]
	for i in 2:
		var slot: Dictionary = _potion_slots[i]
		var n := c.inventory.count(ids[i]) if c else 0
		(slot["text"] as Label).text = "x%d" % n
		_set_key(slot, InputRouter.get_prompt(actions[i]))
		(slot["icon"] as TextureRect).modulate = Color.WHITE if n > 0 else Color(0.4, 0.4, 0.4)
		(slot["cooldown"] as TextureProgressBar).value = clampf((player.call(&"get_cooldown_left", &"potion") as float) / Player.POTION_COOLDOWN, 0.0, 1.0) * 1000.0


func _update_exp() -> void:
	var c := GameState.character
	if c == null:
		return
	var need := GameState.progression.exp_to_next(c.level)
	var ratio := float(c.exp) / need if need > 0 else 1.0
	var full := (_exp_fill.get_parent() as Control).size.x - 68.0
	_exp_fill.size.x = maxf(24.0, full * ratio)
	_exp_fill.visible = ratio > 0.0
	_exp_label.text = "EXP %d / %d  (%.1f%%)" % [c.exp, need, ratio * 100.0]


func _slot_key(i: int) -> String:
	if InputRouter.current_device == InputRouter.Device.GAMEPAD:
		return PAD_SLOT_TEXT[i]
	return InputRouter.get_prompt(SLOT_ACTIONS[i])


## Tecla no rotulo do slot; nomes longos (ex.: "Semicolon") em letra menor.
func _set_key(slot: Dictionary, key: String) -> void:
	var l: Label = slot["key"]
	l.text = key
	l.add_theme_font_size_override("font_size", 16 if key.length() <= 3 else 10)
