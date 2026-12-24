## Cores, fonte e caixas usadas por HUD e inventario.
class_name UiStyle
extends RefCounted

const INK := Color("3b2418")
const PAPER := Color("f2eee8")
const PAPER_DARK := Color("ddd6ca")
const NAVY := Color("2b3990")
const GOLD := Color("e0a84a")
const SOFT := Color("6d6a86")
const SLOT_NAMES: Array[String] = ["Arma", "Cabeça", "Costas"]

static var _bold: Font


static func bold() -> Font:
	if _bold == null:
		var font := FontVariation.new()
		font.base_font = ThemeDB.fallback_font
		font.variation_embolden = 0.9
		_bold = font
	return _bold


static func box(color: Color, border: Color = INK, width: int = 3, radius: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(10)
	return style


## Caixa padrao do Art Bible: creme, borda azul-marinho e cantos dourados.
static func frame(ci: CanvasItem, rect: Rect2, fill: Color, gold: bool, width: int = 3, radius: int = 12) -> void:
	ci.draw_style_box(box(fill, NAVY, width, radius), rect)
	if not gold:
		return
	var inner := rect.grow(-width * 0.5)
	for corner: int in 4:
		var side := Vector2(1 if corner in [1, 2] else -1, 1 if corner >= 2 else -1)
		var middle := inner.get_center() + side * (inner.size * 0.5 - Vector2(radius, radius))
		var start := PI + corner * PI * 0.5
		ci.draw_arc(middle, radius, start - 0.25, start + PI * 0.5 + 0.25, 12, NAVY, width + 4.0, true)
		ci.draw_arc(middle, radius, start - 0.12, start + PI * 0.5 + 0.12, 12, GOLD, width + 0.5, true)


static func label(text: String, size: int, color: Color = INK, outline: int = 0) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override(&"font", bold())
	node.add_theme_font_size_override(&"font_size", size)
	node.add_theme_color_override(&"font_color", color)
	node.add_theme_color_override(&"font_outline_color", INK)
	node.add_theme_constant_override(&"outline_size", outline)
	return node
