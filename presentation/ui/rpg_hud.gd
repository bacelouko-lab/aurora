## HUD de RPG: nivel, barra de EXP, ouro, pocoes, avisos curtos e o efeito
## de subir de nivel. So le o GameState e o EventBus.
class_name RpgHud
extends CanvasLayer

const TOAST_SECONDS := 2.5

var _draw_root := Control.new()
var _toasts := VBoxContainer.new()
var _level_up := Label.new()
var _font: Font


func _ready() -> void:
	layer = 11
	_font = ThemeDB.fallback_font
	_draw_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_draw_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_root.draw.connect(_draw_hud)
	add_child(_draw_root)
	_toasts.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_toasts.position = Vector2(-460, -120)
	_toasts.custom_minimum_size = Vector2(420, 0)
	add_child(_toasts)
	_level_up.text = tr("UI_LEVEL_UP")
	_level_up.add_theme_font_size_override("font_size", 72)
	_level_up.add_theme_color_override("font_color", Color(1, 0.9, 0.35))
	_level_up.add_theme_color_override("font_outline_color", Color(0.3, 0.15, 0))
	_level_up.add_theme_constant_override("outline_size", 14)
	_level_up.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_level_up.position = Vector2(-300, 180)
	_level_up.modulate.a = 0.0
	add_child(_level_up)
	EventBus.toast.connect(show_toast)
	EventBus.level_up.connect(_on_level_up)
	EventBus.gold_changed.connect(func(_t: int, delta: int, _s: StringName) -> void:
		if delta > 0: show_toast("+%d %s" % [delta, tr("UI_GOLD")], Color(1, 0.85, 0.3)))
	EventBus.player_died.connect(func(lost: int) -> void:
		show_toast("Voce caiu! -%d EXP" % lost if lost > 0 else "Voce caiu! (sem penalidade ate o nivel 10)", Color(1, 0.4, 0.4)))


func _process(_delta: float) -> void:
	_draw_root.queue_redraw()


func show_toast(text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_font_size_override("font_size", 22)
	_toasts.add_child(l)
	if _toasts.get_child_count() > 6:
		_toasts.get_child(0).queue_free()
	var tw := l.create_tween()
	tw.tween_interval(TOAST_SECONDS)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)


func _on_level_up(new_level: int) -> void:
	_level_up.text = "%s  %s %d" % [tr("UI_LEVEL_UP"), tr("UI_LEVEL"), new_level]
	_level_up.modulate.a = 1.0
	_level_up.scale = Vector2(0.6, 0.6)
	var tw := _level_up.create_tween().set_parallel()
	tw.tween_property(_level_up, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_level_up, "modulate:a", 0.0, 0.8).set_delay(1.6)
	show_toast("+%d pontos de atributo, +%d de skill (Tab)" % [GameState.balance.stat_points_per_level, GameState.balance.skill_points_per_level], Color(0.6, 1, 0.6))


func _draw_hud() -> void:
	if not GameState.has_character():
		return
	var c := GameState.character
	var w := _draw_root.size.x
	var h := _draw_root.size.y
	var need := GameState.progression.exp_to_next(c.level)
	var ratio := float(c.exp) / need if need > 0 else 1.0
	var bar := Rect2(0, h - 14, w, 14)
	_draw_root.draw_rect(bar, Color(0, 0, 0, 0.7))
	_draw_root.draw_rect(Rect2(bar.position, Vector2(w * ratio, bar.size.y)), Color(0.45, 0.85, 1.0))
	_draw_root.draw_string(_font, Vector2(w * 0.5 - 140, h - 20), "EXP %d / %d  (%.1f%%)" % [c.exp, need, ratio * 100.0], HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	# Acima das barras de HP/MP (canto inferior esquerdo), longe do overlay de debug.
	var y := h - 290
	_draw_root.draw_string(_font, Vector2(40, y), "%s %d  %s" % [tr("UI_LEVEL"), c.level, c.name], HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	_draw_root.draw_string(_font, Vector2(40, y + 34), "%s: %d" % [tr("UI_GOLD"), c.gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.85, 0.3))
	var hp_pots := c.inventory.count(&"item.potion_hp_small")
	var mp_pots := c.inventory.count(&"item.potion_mp_small")
	_draw_root.draw_string(_font, Vector2(40, y + 64), "Pocoes: [1] HP x%d   [2] MP x%d" % [hp_pots, mp_pots], HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	if c.unspent_stat_points > 0 or c.unspent_skill_points > 0:
		_draw_root.draw_string(_font, Vector2(40, y + 94), "Pontos para distribuir! (Tab)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.6, 1, 0.6))
