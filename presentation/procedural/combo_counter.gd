## Contador de combo no canto da tela: cada golpe do jogador soma, o numero
## "salta" (escala com mola) e some depois de um tempo sem acertar.
class_name ComboCounter
extends CanvasLayer

const RESET_TIME := 1.6

var hits: int = 0

var _timer: float = 0.0
var _box := Control.new()
var _number := UiTheme.label(96, Color(1.0, 0.88, 0.35), 12)
var _caption := UiTheme.label(36, Color.WHITE, 8)


func _ready() -> void:
	layer = 10
	_box.position = Vector2(80, 300)
	_box.modulate.a = 0.0
	add_child(_box)
	_number.position = Vector2.ZERO
	_box.add_child(_number)
	_caption.text = "COMBO"
	_caption.position = Vector2(8, 104)
	_box.add_child(_caption)
	EventBus.hit_landed.connect(_on_hit)


func _on_hit(attacker: Node, _target: Node, _attack: AttackData) -> void:
	if attacker == null or not attacker.is_in_group(&"player"):
		return
	hits += 1
	_timer = RESET_TIME
	EventBus.combo_changed.emit(hits)
	if hits < 2:
		return
	_number.text = str(hits)
	_box.modulate.a = 1.0
	_box.pivot_offset = Vector2(40, 60)
	_box.scale = Vector2(1.45, 1.45)
	_box.rotation = randf_range(-0.08, 0.08)
	var tw := _box.create_tween().set_parallel()
	tw.tween_property(_box, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_box, "rotation", 0.0, 0.22)


func _process(delta: float) -> void:
	if _timer <= 0.0:
		return
	_timer -= delta
	if _timer <= 0.0:
		hits = 0
		var tw := _box.create_tween()
		tw.tween_property(_box, "modulate:a", 0.0, 0.3)
