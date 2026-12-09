## HUD do combate: HP, MP, energia, skills com recarga e contador de combo.
## So le o estado do jogador; nunca altera regras.
class_name CombatHud
extends CanvasLayer

const COMBO_TIMEOUT_FRAMES := 90
const SLOT_ACTIONS: Array[StringName] = [&"skill_1", &"skill_2", &"skill_3", &"skill_4"]
const PAD_SLOT_TEXT: Array[String] = ["LB+X", "LB+Y", "LB+A", "LB+B"]

var player: Player
var _draw_root := Control.new()
var _combo_label := Label.new()
var _combo_hits: int = 0
var _combo_timer: int = 0
var _font: Font


func _ready() -> void:
	layer = 10
	_draw_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_draw_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_root.draw.connect(_draw_hud)
	add_child(_draw_root)
	_combo_label.add_theme_font_size_override("font_size", 56)
	_combo_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_combo_label.add_theme_constant_override("outline_size", 10)
	_combo_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_combo_label.position = Vector2(-360, 140)
	add_child(_combo_label)
	_font = ThemeDB.fallback_font
	EventBus.damage_dealt.connect(_on_damage)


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
	_draw_root.queue_redraw()


func _draw_hud() -> void:
	if player == null:
		return
	var origin := Vector2(40, _draw_root.size.y - 170)
	_bar(origin, player.hp, Color(0.85, 0.25, 0.25), "HP")
	_bar(origin + Vector2(0, 36), player.mp, Color(0.25, 0.45, 0.95), "MP")
	_bar(origin + Vector2(0, 72), player.energy, Color(1.0, 0.8, 0.15), "Energia")
	var slots_x := origin.x + 480
	for i in 4:
		_slot(Vector2(slots_x + i * 96, origin.y), player.loadout[i], _slot_key(i))
	_slot(Vector2(slots_x + 4 * 96 + 24, origin.y), player.special_id, InputRouter.get_prompt(&"special"), true)


func _bar(pos: Vector2, pool: ResourcePool, color: Color, label: String) -> void:
	var size := Vector2(400, 26)
	_draw_root.draw_rect(Rect2(pos, size), Color(0, 0, 0, 0.6))
	_draw_root.draw_rect(Rect2(pos, Vector2(size.x * pool.ratio(), size.y)), color)
	var text := "%s %d/%d" % [label, roundi(pool.current), roundi(pool.maximum)]
	_draw_root.draw_string(_font, pos + Vector2(10, 20), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)


func _slot(pos: Vector2, id: StringName, key: String, special: bool = false) -> void:
	var size := Vector2(84, 84)
	var rect := Rect2(pos, size)
	_draw_root.draw_rect(rect, Color(0, 0, 0, 0.6))
	if id == &"":
		_draw_root.draw_rect(rect, Color(1, 1, 1, 0.2), false, 2.0)
		return
	var data := player.attack_for_slot(id)
	var ready := true
	if special:
		ready = player.energy.is_full()
	elif data and data.cooldown > 0.0:
		var left := player.get_cooldown_left(id)
		var ratio := clampf(left / data.cooldown, 0.0, 1.0)
		_draw_root.draw_rect(Rect2(pos, Vector2(size.x, size.y * ratio)), Color(0, 0, 0, 0.6))
		ready = left <= 0.0
	var border := Color(1, 0.85, 0.2) if special and ready else (Color(0.9, 0.9, 0.9) if ready else Color(0.4, 0.4, 0.4))
	_draw_root.draw_rect(rect, border, false, 3.0)
	var def := DataRegistry.get_data(id)
	var short_name := tr(def.name_key) if def else String(id)
	_draw_root.draw_string(_font, pos + Vector2(6, 30), short_name, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 13)
	var lv := player.skill_level(id)
	if lv > 0 and def is SkillData:
		_draw_root.draw_string(_font, pos + Vector2(6, 52), "Nv %d" % lv, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 13)
	_draw_root.draw_string(_font, pos + Vector2(6, 78), key, HORIZONTAL_ALIGNMENT_LEFT, size.x - 8, 16)


func _slot_key(i: int) -> String:
	if InputRouter.current_device == InputRouter.Device.GAMEPAD:
		return PAD_SLOT_TEXT[i]
	return InputRouter.get_prompt(SLOT_ACTIONS[i])
