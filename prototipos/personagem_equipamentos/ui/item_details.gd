## Ficha do item apontado: nome, raridade, descricao e a diferenca para o que
## esta equipado no mesmo lugar.
class_name ItemDetails
extends Control

const GOOD := Color("2f8f3a")
const BAD := Color("b0453a")
## Campo, rotulo, multiplicador e sufixo.
const STATS: Array[Array] = [
	[&"attack", "Ataque", 1.0, ""], [&"defense", "Defesa", 1.0, ""], [&"move_speed", "Velocidade", 100.0, "%"],
	[&"attack_speed", "Ritmo", 100.0, "%"], [&"glide", "Planar", 100.0, "%"],
]

var item: EquipmentItem
var worn: EquipmentItem
var hint := ""


func show_item(p_item: EquipmentItem, p_worn: EquipmentItem, p_hint: String) -> void:
	item = p_item
	worn = p_worn
	hint = p_hint
	queue_redraw()


func _draw() -> void:
	UiStyle.frame(self, Rect2(Vector2.ZERO, size), Color("fffaf0"), false)
	if item == null:
		_text(Vector2(18, 34), "Passe o mouse em um item para ver os detalhes.", 16, UiStyle.SOFT)
		_text(Vector2(18, 60), "Clique equipa ou guarda. Arraste para trocar de lugar.", 16, UiStyle.SOFT)
		return
	_text(Vector2(18, 32), item.display_name, 22, UiStyle.NAVY)
	var kind := "%s, %s" % [UiStyle.SLOT_NAMES[item.slot], EquipmentItem.RARITY_NAMES[item.rarity].to_lower()]
	var dot := Vector2(size.x - 24, 25)
	draw_circle(dot, 7.5, UiStyle.NAVY)
	draw_circle(dot, 5.0, item.rarity_color())
	_text(Vector2(size.x - 40 - _width(kind, 15), 30), kind, 15, UiStyle.SOFT)
	_text(Vector2(18, 56), item.description, 15, UiStyle.INK)
	_draw_stats(Vector2(18, 82))
	_text(Vector2(18, size.y - 14), hint, 14, UiStyle.SOFT)


func _draw_stats(at: Vector2) -> void:
	for stat: Array in STATS:
		var weapon_only: bool = stat[0] == &"attack_speed"
		if weapon_only and item.slot != EquipmentItem.Slot.WEAPON:
			continue
		var factor: float = stat[2]
		var value := roundi(float(item.get(stat[0])) * factor)
		var other := roundi(float(worn.get(stat[0])) * factor) if worn else (value if weapon_only else 0)
		if value == 0 and other == 0:
			continue
		var text := "%s %d%s" % [stat[1], value, stat[3]]
		_text(at, text, 16, UiStyle.INK)
		at.x += _width(text, 16) + 6
		var change := value - other
		if worn != item and change != 0:
			var delta := "(%+d%s)" % [change, stat[3]]
			_text(at, delta, 16, GOOD if change > 0 else BAD)
			at.x += _width(delta, 16)
		at.x += 18


func _width(text: String, font_size: int) -> float:
	return UiStyle.bold().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _text(at: Vector2, text: String, font_size: int, tone: Color) -> void:
	draw_string(UiStyle.bold(), at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, tone)
