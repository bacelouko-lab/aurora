## Portal para outra cena. Mostra o aviso quando o jogador esta perto e leva
## para [member target_scene] quando ele aperta interagir.
class_name Portal
extends Area2D

@export var target_scene: StringName = &""
@export var caption: String = ""

var _label := Label.new()
var _player_inside := false
var _time := 0.0


func _ready() -> void:
	add_to_group(&"portal")
	collision_layer = 1 << 8      # pickup/interativos
	collision_mask = 1 << 2       # player
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(120, 200)
	shape.shape = rect
	shape.position = Vector2(0, -100)
	add_child(shape)
	_label.add_theme_font_size_override("font_size", 22)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_label.position = Vector2(-160, -260)
	_label.size = Vector2(320, 30)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	body_entered.connect(func(b: Node2D) -> void: if b.is_in_group(&"player"): _player_inside = true)
	body_exited.connect(func(b: Node2D) -> void: if b.is_in_group(&"player"): _player_inside = false)


func is_player_inside() -> bool:
	return _player_inside


func enter() -> void:
	GameState.save_now()
	SceneRouter.go_to.call_deferred(target_scene)


func _process(delta: float) -> void:
	_time += delta
	_label.text = caption + ("\n[%s] %s" % [InputRouter.get_prompt(&"interact"), tr("UI_PORTAL_ENTER")] if _player_inside else "")
	queue_redraw()


func _draw() -> void:
	# Portal provisorio: um arco de luz pulsando.
	var a := 0.35 + 0.15 * sin(_time * 3.0)
	draw_rect(Rect2(-50, -190, 100, 190), Color(0.55, 0.85, 1.0, a))
	draw_rect(Rect2(-50, -190, 100, 190), Color(0.85, 0.95, 1.0, a + 0.3), false, 4.0)
