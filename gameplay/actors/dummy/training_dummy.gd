## Boneco de dano da sala de testes. No M1 ganha Hurtbox e passa a mostrar
## dano por golpe, DPS e o ultimo combo recebido.
class_name TrainingDummy
extends Node2D

@export var size := Vector2(80, 160)

var total_damage: int = 0
var _label: Label


func _ready() -> void:
	var body := ColorRect.new()
	body.size = size
	body.position = Vector2(-size.x / 2.0, -size.y)
	body.color = Color(0.85, 0.65, 0.35)
	add_child(body)
	_label = Label.new()
	_label.position = Vector2(-size.x, -size.y - 40)
	_label.add_theme_font_size_override("font_size", 18)
	add_child(_label)
	_refresh()


func receive_damage(amount: int) -> void:
	total_damage += amount
	_refresh()


func _refresh() -> void:
	_label.text = "Boneco | dano total: %d" % total_damage
