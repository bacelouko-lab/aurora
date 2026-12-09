## Numeros de dano flutuantes. Escuta EventBus.damage_dealt; nao conhece regras.
class_name DamageNumbers
extends Node2D

const LIFETIME := 0.7


func _ready() -> void:
	EventBus.damage_dealt.connect(_on_damage)


func _on_damage(attacker: Node, target: Node, amount: int, is_crit: bool) -> void:
	var t := target as Node2D
	if t == null:
		return
	var label := Label.new()
	label.text = str(amount) + ("!" if is_crit else "")
	var from_player := attacker != null and attacker.is_in_group(&"player")
	var color := Color(1, 0.85, 0.2) if is_crit else (Color.WHITE if from_player else Color(1, 0.35, 0.35))
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", UiTheme.OUTLINE)
	# Art Bible: fonte arredondada e grossa, contorno escuro de 3 px de cada lado.
	label.add_theme_font_override("font", UiTheme.bold())
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_font_size_override("font_size", 46 if is_crit else 34)
	label.position = t.global_position + Vector2(randf_range(-30, 10), -150)
	label.z_index = 50
	add_child(label)
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 80.0, LIFETIME).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, LIFETIME).set_delay(LIFETIME * 0.5)
	tween.chain().tween_callback(label.queue_free)
