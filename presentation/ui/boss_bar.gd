## Barra de vida do chefe no alto da tela: aparece quando o chefe ve o
## jogador, troca de cor na fase 2 e some quando ele morre.
class_name BossBar
extends CanvasLayer

const WIDTH := 640.0
const PHASE2_COLOR := Color(1.0, 0.55, 0.15)
const PHASE1_COLOR := Color(0.35, 0.75, 1.0)

var _boss: Enemy
var _panel := Control.new()
var _name := Label.new()
var _back := ColorRect.new()
var _fill := ColorRect.new()
var _shown_ratio := 1.0


func _ready() -> void:
	layer = 5
	_panel.visible = false
	add_child(_panel)
	_back.color = Color(0.08, 0.06, 0.12, 0.85)
	_back.size = Vector2(WIDTH + 8, 26)
	_panel.add_child(_back)
	_fill.color = PHASE1_COLOR
	_fill.position = Vector2(4, 4)
	_fill.size = Vector2(WIDTH, 18)
	_panel.add_child(_fill)
	_name.add_theme_font_size_override("font_size", 26)
	_name.add_theme_color_override("font_outline_color", Color.BLACK)
	_name.add_theme_constant_override("outline_size", 6)
	_name.position = Vector2(0, -36)
	_panel.add_child(_name)
	EventBus.boss_engaged.connect(_on_engaged)
	EventBus.boss_phase_changed.connect(_on_phase)


func _on_engaged(boss: Node) -> void:
	_boss = boss as Enemy
	if _boss == null:
		return
	_name.text = tr(_boss.data.name_key)
	_fill.color = PHASE1_COLOR
	_panel.visible = true


func _on_phase(_boss_node: Node, phase: int) -> void:
	_fill.color = PHASE2_COLOR if phase >= 2 else PHASE1_COLOR


func _process(delta: float) -> void:
	if not _panel.visible:
		return
	if _boss == null or not is_instance_valid(_boss) or _boss.is_dead():
		_panel.visible = false
		return
	var vp := get_viewport().get_visible_rect().size
	_panel.position = Vector2((vp.x - WIDTH) / 2.0, 130)
	_shown_ratio = lerpf(_shown_ratio, _boss.hp.ratio(), clampf(8.0 * delta, 0.0, 1.0))
	_fill.size.x = WIDTH * _shown_ratio
