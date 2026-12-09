## Recursos visuais comuns da interface (fonte do Art Bible: arredondada e grossa).
class_name UiTheme
extends RefCounted

const FONT_PATH := "res://art/fonts/Fredoka.ttf"
const OUTLINE := Color(0.10, 0.07, 0.14)

static var _bold: FontVariation


## Fredoka (OFL) no peso negrito.
static func bold() -> Font:
	if _bold == null:
		_bold = FontVariation.new()
		_bold.base_font = load(FONT_PATH) as FontFile
		_bold.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 650}
	return _bold


## Label com a fonte do jogo e contorno escuro.
static func label(size: int, color: Color = Color.WHITE, outline: int = 6) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", bold())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", OUTLINE)
	l.add_theme_constant_override("outline_size", outline)
	return l
