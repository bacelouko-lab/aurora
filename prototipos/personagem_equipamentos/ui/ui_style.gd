## Cores, fonte e caixas usadas por HUD e inventario.
class_name UiStyle
extends RefCounted

const INK := Color("2d1712")
const PAPER := Color("fbeecf")
const PAPER_DARK := Color("ecd6a6")
const WOOD := Color("8a5230")
const GOLD := Color("ffcf56")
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


static func label(text: String, size: int, color: Color = INK, outline: int = 0) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override(&"font", bold())
	node.add_theme_font_size_override(&"font_size", size)
	node.add_theme_color_override(&"font_color", color)
	node.add_theme_color_override(&"font_outline_color", INK)
	node.add_theme_constant_override(&"outline_size", outline)
	return node
