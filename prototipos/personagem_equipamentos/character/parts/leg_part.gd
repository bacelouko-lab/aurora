## Perna inteira: pele, perna do short e bota (cano, dobra, pe e sola).
class_name LegPart
extends RefCounted

const FOOT := "M -9 -9 C -12 -2 -12 6 -10 12 L 23 12 C 27 5 23 -2 15 -4 C 11 -5 9 -7 9 -10 Z"
const SOLE := "M -14 7.6 L 30 7.6 L 30 16 L -14 16 Z"

## Passo do angulo entre canela e pe guardado em cache (3 graus).
const ANKLE_STEP := PI / 60.0

enum Piece { SHORTS, BOOT, CUFF }

var palette: CharacterPalette
var _cache := LitCache.new()


func _init(p_palette: CharacterPalette) -> void:
	palette = p_palette


func draw(ci: CanvasItem, hip: Vector2, knee: Vector2, ankle: Vector2, foot_rot: float, back: bool) -> void:
	var tint := Color(0.84, 0.8, 0.83) if back else Color.WHITE
	var skin := InkArt.new()
	skin.shape(Ink.limb(hip, knee, ankle, 8.5, 7.6, 7.0), palette.skin, palette.skin_shade, Vector2(3, -3))
	skin.draw(ci, Transform2D.IDENTITY, tint)
	var shin := (ankle - knee).angle()
	var bend := roundi(wrapf(shin - foot_rot, -PI, PI) / ANKLE_STEP)
	_cache.fetch(Piece.BOOT, foot_rot, _boot.bind(bend * ANKLE_STEP), bend).draw(ci, Transform2D(foot_rot, ankle), tint)
	var top := ankle - Vector2.from_angle(shin) * 11.0
	_cache.fetch(Piece.CUFF, shin, _cuff).draw(ci, Transform2D(shin, top), tint)
	var thigh := (knee - hip).angle()
	_cache.fetch(Piece.SHORTS, thigh, _shorts).draw(ci, Transform2D(thigh, hip), tint)


## Eixo x = do quadril para o joelho.
func _shorts(art: InkArt, turn: float) -> void:
	art.shape(Ink.path("M -9 -9 C -13 -4 -13 4 -9 9 L 17 12 L 18 -11 Z"), palette.shorts, palette.shorts_shade, Vector2(4, -3).rotated(turn))
	art.shape(Ink.path("M 13 -11.8 L 18.5 -11.8 Q 20.5 0 18.5 12.4 L 13 12.4 Q 15 0 13 -11.8 Z"),
			palette.trim, palette.trim_shade, Vector2(3, -3).rotated(turn), 2.2)


## No espaco do pe; [param shin] e a direcao da canela vista pelo pe.
func _boot(art: InkArt, turn: float, shin: float) -> void:
	var top := Vector2.from_angle(shin) * -11.0
	var boot := Ink.union(Ink.capsule(top, Vector2.ZERO, 9.4, 9.0), Ink.path(FOOT))
	art.shape(boot, palette.leather, palette.leather_shade, Vector2(4, -4).rotated(turn))
	art.inside(boot, Ink.path(SOLE), palette.belt.darkened(0.15))
	art.line(Ink.path("M 7 -5 Q 11 -1 11 4"), palette.leather_shade.darkened(0.2), 1.6)
	art.line(Ink.path("M -4 -3 L 7 -6"), Ink.OUTLINE, 1.5)


func _cuff(art: InkArt, turn: float) -> void:
	art.shape(Ink.path("M -6 -11.5 L 3 -11 Q 5.5 0 3 11 L -6 11.5 Q -3.5 0 -6 -11.5 Z"),
			palette.leather_light, palette.leather, Vector2(3, -3).rotated(turn), 2.4)
