## Visual do Aprendiz desenhado por codigo. Modelo: "Aprendiz de Fantasia em
## Traje Azul e Dourado" (proporcao de anime, ~5,5 cabecas): cabelo castanho
## bagunçado com sombra arroxeada, tunica creme com paineis azul-marinho e
## debrum dourado, gola alta, cordao cruzado, capuz nas costas, cinto com
## fivela dourada e bolsa, mangas dobradas, braceletes e luvas sem dedos,
## calca larga marrom e botas altas com dobra debruada e fivelas.
## Cada funcao paint_* desenha uma peca no espaco local do osso dela,
## com o personagem olhando para a direita.
class_name ApprenticeLook
extends RefCounted

enum Face { NORMAL, FIERCE, HURT, BLINK }

const SKIN := Color(0.98, 0.86, 0.75)
const SKIN_SHADE := Color(0.9, 0.7, 0.6)
const HAIR := Color(0.37, 0.21, 0.15)
const HAIR_SHADE := Color(0.26, 0.14, 0.2)
const HAIR_LIGHT := Color(0.56, 0.34, 0.22)
const HAIR_BACK := Color(0.2, 0.11, 0.15)
const EYE := Color(0.45, 0.26, 0.13)
const CREAM := Color(0.94, 0.9, 0.83)
const CREAM_SHADE := Color(0.8, 0.73, 0.64)
const CREAM_LIGHT := Color(1.0, 0.98, 0.94)
const NAVY := Color(0.24, 0.23, 0.44)
const NAVY_SHADE := Color(0.16, 0.15, 0.31)
const GOLD := Color(0.88, 0.71, 0.41)
const GOLD_SHADE := Color(0.68, 0.5, 0.25)
const LEATHER := Color(0.37, 0.23, 0.16)
const LEATHER_SHADE := Color(0.26, 0.15, 0.1)
const LEATHER_LIGHT := Color(0.5, 0.32, 0.22)
const PANTS := Color(0.31, 0.2, 0.16)
const PANTS_SHADE := Color(0.22, 0.13, 0.1)
const PANTS_LIGHT := Color(0.4, 0.27, 0.21)
const BOOT := Color(0.37, 0.24, 0.17)
const BOOT_SHADE := Color(0.26, 0.16, 0.11)
const BOOT_LIGHT := Color(0.49, 0.33, 0.24)
const LACE := Color(0.62, 0.45, 0.3)
const BLADE := Color(0.86, 0.9, 0.96)
const BLADE_SHADE := Color(0.6, 0.67, 0.77)

const UPPER_ARM := 30.0
const FOREARM := 27.0
const THIGH := 46.0
const SHIN := 44.0
const TORSO := 58.0
## Altura do tornozelo (origem do pe) acima da sola.
const ANKLE := 11.0
const HEAD_CENTER := Vector2(2, -26)
const SWORD_LENGTH := 96.0
const LINE := 2.2

var face: Face = Face.NORMAL
## Atraso do cabelo (mola): as pontas dos fios se deslocam por isto.
var hair_lag := Vector2.ZERO
## Aba de tras da tunica (fisica de pano). Fantasmas do dash nao a desenham.
var show_cloth := true

var _hair_front: Array[PackedVector2Array] = []
var _hair_back := PackedVector2Array()


func _init() -> void:
	_build_hair()


static func trim(n: CanvasItem, pts: PackedVector2Array, width: float = 2.2) -> void:
	VectorDraw.draw_stroke(n, pts, GOLD, width, 1.0)


static func diamond(n: CanvasItem, c: Vector2, r: Vector2, color: Color = GOLD) -> void:
	var pts := PackedVector2Array([c + Vector2(0, -r.y), c + Vector2(r.x, 0), c + Vector2(0, r.y), c + Vector2(-r.x, 0)])
	VectorDraw.draw_shape(n, pts, color, Color.TRANSPARENT, 1.0)


static func buckle(n: CanvasItem, rect: Rect2) -> void:
	n.draw_rect(rect.grow(1.2), VectorDraw.OUTLINE)
	n.draw_rect(rect, GOLD)
	n.draw_rect(rect.grow(-rect.size.x * 0.25), LEATHER_SHADE)
	n.draw_line(rect.get_center() + Vector2(0, -rect.size.y * 0.25), rect.get_center() + Vector2(0, rect.size.y * 0.25), GOLD_SHADE, 1.2)


# --- Bracos ------------------------------------------------------------------

func paint_upper_arm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(0, 14), Vector2(0, UPPER_ARM), 5.5, 5.2), SKIN, SKIN_SHADE, LINE)
	# Manga larga de linho, franzida no ombro.
	var sleeve := VectorDraw.smooth(PackedVector2Array([
		Vector2(-9, -7), Vector2(9, -8), Vector2(11, 6), Vector2(10, 19), Vector2(-9, 20), Vector2(-11, 6)]), 2)
	VectorDraw.draw_shape(n, sleeve, CREAM, CREAM_SHADE, LINE, CREAM_LIGHT, 4.0)
	n.draw_line(Vector2(-3, 2), Vector2(-4, 14), CREAM_SHADE, 1.4, true)
	n.draw_line(Vector2(4, 3), Vector2(5, 13), CREAM_SHADE, 1.2, true)
	# Barra dobrada com debrum dourado e losango.
	var cuff := VectorDraw.smooth(PackedVector2Array([Vector2(-10, 15), Vector2(10, 14), Vector2(10.5, 24), Vector2(-10, 25)]), 1)
	VectorDraw.draw_shape(n, cuff, CREAM_LIGHT, CREAM_SHADE, LINE, Color.TRANSPARENT, 3.0)
	trim(n, PackedVector2Array([Vector2(-9.5, 24.5), Vector2(10, 23.5)]), 1.8)
	diamond(n, Vector2(3, 19.5), Vector2(2.2, 3.2))


func paint_forearm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, FOREARM), 5.2, 4.6), SKIN, SKIN_SHADE, LINE)
	# Bracelete de couro com correia e fivela.
	var bracer := VectorDraw.smooth(PackedVector2Array([Vector2(-6.5, 12), Vector2(6.5, 11), Vector2(7.5, 27), Vector2(-7.5, 27)]), 1)
	VectorDraw.draw_shape(n, bracer, LEATHER, LEATHER_SHADE, LINE, LEATHER_LIGHT, 3.0)
	n.draw_rect(Rect2(Vector2(-7.5, 16), Vector2(15, 4)), LEATHER_SHADE)
	buckle(n, Rect2(Vector2(1.5, 15), Vector2(5, 6)))


## Luva sem dedos fechada (segurando o cabo ou em punho).
func paint_hand(n: Node2D) -> void:
	var fingers := VectorDraw.smooth(PackedVector2Array([Vector2(-1, 6), Vector2(8, 5), Vector2(9, 13), Vector2(1, 15)]), 1)
	VectorDraw.draw_shape(n, fingers, SKIN, SKIN_SHADE, LINE, Color.TRANSPARENT, 2.0)
	var glove := VectorDraw.smooth(PackedVector2Array([Vector2(-6, -1), Vector2(6, -1), Vector2(8, 8), Vector2(3, 14), Vector2(-6, 11)]), 2)
	VectorDraw.draw_shape(n, glove, LEATHER, LEATHER_SHADE, LINE, LEATHER_LIGHT, 3.0)
	n.draw_line(Vector2(2, 8), Vector2(8, 8), LEATHER_SHADE, 1.2, true)
	n.draw_line(Vector2(7, 9), Vector2(8.5, 12), VectorDraw.OUTLINE, 1.0, true)


# --- Pernas ------------------------------------------------------------------

## Calca larga (bufante): coxa.
func paint_thigh(n: Node2D) -> void:
	var leg := VectorDraw.smooth(PackedVector2Array([
		Vector2(-12, -8), Vector2(12, -8), Vector2(15, 14), Vector2(14, 34), Vector2(10, 50),
		Vector2(-10, 50), Vector2(-14, 32), Vector2(-14, 12)]), 2)
	VectorDraw.draw_shape(n, leg, PANTS, PANTS_SHADE, LINE, PANTS_LIGHT, 6.0)
	# Dobras do tecido.
	n.draw_polyline(PackedVector2Array([Vector2(6, 10), Vector2(2, 22), Vector2(4, 32)]), PANTS_SHADE, 1.8, true)
	n.draw_polyline(PackedVector2Array([Vector2(-6, 26), Vector2(-2, 38), Vector2(-5, 46)]), PANTS_SHADE, 1.6, true)


## Joelho com a calca bufando sobre a bota, dobra debruada e cano da bota.
func paint_shin(n: Node2D) -> void:
	var shaft := VectorDraw.smooth(PackedVector2Array([Vector2(-8, 10), Vector2(8, 10), Vector2(8, SHIN + 3), Vector2(-8, SHIN + 3)]), 1)
	VectorDraw.draw_shape(n, shaft, BOOT, BOOT_SHADE, LINE, BOOT_LIGHT, 4.0)
	n.draw_line(Vector2(4, 24), Vector2(4, SHIN), BOOT_LIGHT, 1.4, true)
	var puff := VectorDraw.smooth(PackedVector2Array([
		Vector2(-11, -8), Vector2(11, -8), Vector2(13, 4), Vector2(11, 13), Vector2(-11, 14), Vector2(-13, 4)]), 2)
	VectorDraw.draw_shape(n, puff, PANTS, PANTS_SHADE, LINE, PANTS_LIGHT, 4.0)
	# Emenda com a coxa: tampa o contorno interno para a calca parecer uma peca so.
	VectorDraw.fill(n, VectorDraw.capsule(Vector2(0, -9), Vector2(0, 3), 10.0, 10.0), PANTS)
	n.draw_polyline(PackedVector2Array([Vector2(-6, 2), Vector2(0, 8), Vector2(6, 4)]), PANTS_SHADE, 1.6, true)
	_paint_boot_cuff(n)


func _paint_boot_cuff(n: Node2D) -> void:
	var cuff := PackedVector2Array([
		Vector2(-11, 10), Vector2(11, 9), Vector2(12, 23), Vector2(8, 23), Vector2(5.5, 16),
		Vector2(3, 23), Vector2(-11, 24)])
	VectorDraw.draw_shape(n, cuff, BOOT_LIGHT, BOOT, LINE, Color.TRANSPARENT, 3.0)
	trim(n, PackedVector2Array([Vector2(-10.5, 23.5), Vector2(3, 22.5), Vector2(5.5, 16.5), Vector2(8, 22.5), Vector2(11.5, 22.5)]), 2.0)
	trim(n, PackedVector2Array([Vector2(-10.5, 10.5), Vector2(10.5, 9.5)]), 1.6)


func paint_foot(n: Node2D) -> void:
	var boot := VectorDraw.smooth(PackedVector2Array([
		Vector2(-9, -12), Vector2(8, -12), Vector2(11, -4), Vector2(20, -1), Vector2(24, 5),
		Vector2(23, ANKLE - 2), Vector2(-10, ANKLE - 2), Vector2(-11, 0)]), 2)
	VectorDraw.draw_shape(n, boot, BOOT, BOOT_SHADE, LINE, BOOT_LIGHT, 4.0)
	# Biqueira, sola com vira dourada e correia do tornozelo.
	n.draw_arc(Vector2(16, 6), 7.0, PI + 0.4, TAU - 0.2, 8, BOOT_SHADE, 1.4, true)
	var sole := PackedVector2Array([Vector2(-11, ANKLE - 3), Vector2(24, ANKLE - 3), Vector2(23, ANKLE), Vector2(-10, ANKLE)])
	VectorDraw.draw_shape(n, sole, GOLD, Color.TRANSPARENT, 1.6)
	n.draw_line(Vector2(-6, ANKLE - 1.5), Vector2(20, ANKLE - 1.5), GOLD_SHADE, 1.2)
	var strap := PackedVector2Array([Vector2(-10, -9), Vector2(10, -9), Vector2(11, -3), Vector2(-10, -3)])
	VectorDraw.draw_shape(n, strap, LEATHER_SHADE, Color.TRANSPARENT, 1.4)
	buckle(n, Rect2(Vector2(3, -10.5), Vector2(6, 8)))


## Fundilho da calca entre as pernas (quase todo coberto pela tunica).
func paint_shorts(n: Node2D) -> void:
	var shape := VectorDraw.smooth(PackedVector2Array([
		Vector2(-14, -10), Vector2(14, -10), Vector2(16, 10), Vector2(2, 16), Vector2(0, 10), Vector2(-2, 16), Vector2(-16, 10)]), 2)
	VectorDraw.draw_shape(n, shape, PANTS, PANTS_SHADE, LINE, Color.TRANSPARENT, 5.0)


# --- Tronco ------------------------------------------------------------------

func paint_torso(n: Node2D) -> void:
	_paint_hood(n)
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(2, -52), Vector2(3, -66), 5.0, 4.6), SKIN, SKIN_SHADE, LINE)
	_paint_skirt(n)
	var body := VectorDraw.smooth(PackedVector2Array([
		Vector2(-11, -57), Vector2(-14, -42), Vector2(-11, -24), Vector2(-12, -6), Vector2(13, -6),
		Vector2(12, -22), Vector2(15, -40), Vector2(12, -55), Vector2(4, -58)]), 2)
	VectorDraw.draw_shape(n, body, CREAM, CREAM_SHADE, LINE, CREAM_LIGHT, 6.0)
	_paint_vest(n)
	_paint_collar(n)
	_paint_belt(n)


## Capuz caido nas costas, embolado atras da gola.
func _paint_hood(n: Node2D) -> void:
	var hood := VectorDraw.smooth(PackedVector2Array([
		Vector2(-6, -66), Vector2(-15, -62), Vector2(-19, -52), Vector2(-15, -42), Vector2(-6, -46), Vector2(0, -58)]), 2)
	VectorDraw.draw_shape(n, hood, CREAM, CREAM_SHADE, LINE, CREAM_LIGHT, 4.0)
	n.draw_polyline(PackedVector2Array([Vector2(-14, -56), Vector2(-9, -51), Vector2(-8, -45)]), CREAM_SHADE, 1.6, true)


## Saia da tunica abaixo do cinto: frente creme em ponta, laterais azuis,
## debrum dourado e losangos.
func _paint_skirt(n: Node2D) -> void:
	var skirt := PackedVector2Array([
		Vector2(-13, -10), Vector2(14, -10), Vector2(17, 8), Vector2(19, 22), Vector2(12, 18),
		Vector2(5.5, 26), Vector2(-1, 18), Vector2(-13, 21), Vector2(-15, 6)])
	VectorDraw.draw_shape(n, skirt, CREAM, CREAM_SHADE, LINE, Color.TRANSPARENT, 5.0)
	var side := PackedVector2Array([Vector2(-13, -8), Vector2(-3, -8), Vector2(-1, 18), Vector2(-13, 21), Vector2(-15, 6)])
	VectorDraw.draw_shape(n, side, NAVY, NAVY_SHADE, 0.0, Color.TRANSPARENT, 4.0)
	var far := PackedVector2Array([Vector2(11, -8), Vector2(14, -8), Vector2(17, 8), Vector2(19, 22), Vector2(12, 18)])
	VectorDraw.draw_shape(n, far, NAVY, NAVY_SHADE, 0.0, Color.TRANSPARENT, 3.0)
	trim(n, PackedVector2Array([Vector2(-14, 20.5), Vector2(-1, 17.5), Vector2(5.5, 25), Vector2(12, 17.5), Vector2(18.5, 21.5)]), 2.4)
	trim(n, PackedVector2Array([Vector2(-3, -6), Vector2(-1, 17)]), 1.8)
	trim(n, PackedVector2Array([Vector2(11, -6), Vector2(12, 17)]), 1.6)
	diamond(n, Vector2(5.5, 18), Vector2(2.4, 3.6))
	diamond(n, Vector2(-8, 13), Vector2(1.8, 2.8))


## Paineis azul-marinho do colete com debrum dourado e o peito amarrado.
func _paint_vest(n: Node2D) -> void:
	var near := VectorDraw.smooth(PackedVector2Array([Vector2(-6, -55), Vector2(2, -57), Vector2(3, -6), Vector2(-7, -6)]), 1)
	VectorDraw.draw_shape(n, near, NAVY, NAVY_SHADE, 0.0, Color(0.34, 0.33, 0.58), 4.0)
	trim(n, PackedVector2Array([Vector2(2.5, -56), Vector2(3, -6)]), 2.0)
	trim(n, PackedVector2Array([Vector2(-6.5, -54), Vector2(-7, -6)]), 1.6)
	var far := VectorDraw.smooth(PackedVector2Array([Vector2(11, -55), Vector2(13, -54), Vector2(14, -6), Vector2(11, -6)]), 1)
	VectorDraw.draw_shape(n, far, NAVY, NAVY_SHADE, 0.0)
	trim(n, PackedVector2Array([Vector2(10.5, -54), Vector2(11, -6)]), 1.6)
	# Decote em V com cordao cruzado e pingente.
	var v_neck := PackedVector2Array([Vector2(3.5, -57), Vector2(10.5, -57), Vector2(7, -44)])
	n.draw_colored_polygon(v_neck, SKIN_SHADE)
	n.draw_polyline(v_neck, VectorDraw.OUTLINE, 1.4, true)
	for i in 4:
		var y := -54.0 + i * 4.0
		n.draw_line(Vector2(4.5, y), Vector2(9.5, y + 3.0), LACE, 1.4, true)
		n.draw_line(Vector2(9.5, y), Vector2(4.5, y + 3.0), LACE, 1.4, true)
	n.draw_line(Vector2(7, -58), Vector2(7, -42), VectorDraw.OUTLINE, 0.8, true)
	diamond(n, Vector2(7, -39), Vector2(2.2, 3.2), Color(0.85, 0.86, 0.9))


## Gola alta azul debruada, aberta na frente.
func _paint_collar(n: Node2D) -> void:
	var back := PackedVector2Array([Vector2(-6, -55), Vector2(-5, -67), Vector2(1, -68), Vector2(3.5, -57)])
	VectorDraw.draw_shape(n, back, NAVY, NAVY_SHADE, LINE, Color.TRANSPARENT, 2.0)
	trim(n, PackedVector2Array([Vector2(-5, -67), Vector2(1, -68), Vector2(3.5, -57)]), 1.6)
	var front := PackedVector2Array([Vector2(10.5, -57), Vector2(12, -66), Vector2(15, -64), Vector2(13, -55)])
	VectorDraw.draw_shape(n, front, NAVY, NAVY_SHADE, LINE)
	trim(n, PackedVector2Array([Vector2(10.5, -57), Vector2(12, -66), Vector2(15, -64)]), 1.4)
	diamond(n, Vector2(-1.5, -62), Vector2(1.4, 2.2))


## Cinto largo com fivela dourada e bolsa de couro pendurada.
func _paint_belt(n: Node2D) -> void:
	var belt := PackedVector2Array([Vector2(-13, -14), Vector2(15, -12), Vector2(15, -4), Vector2(-13, -6)])
	VectorDraw.draw_shape(n, belt, LEATHER, LEATHER_SHADE, LINE, LEATHER_LIGHT, 2.5)
	n.draw_line(Vector2(-12, -10), Vector2(14, -8), LEATHER_SHADE, 1.0, true)
	buckle(n, Rect2(Vector2(5, -14), Vector2(9, 10)))
	# Bolsa no quadril.
	var pouch := VectorDraw.smooth(PackedVector2Array([Vector2(-13, -6), Vector2(-2, -6), Vector2(-2, 7), Vector2(-12, 8)]), 1)
	VectorDraw.draw_shape(n, pouch, LEATHER, LEATHER_SHADE, LINE, LEATHER_LIGHT, 3.0)
	var flap := VectorDraw.smooth(PackedVector2Array([Vector2(-13.5, -7), Vector2(-1.5, -7), Vector2(-2, 0), Vector2(-7.5, 2), Vector2(-13, 0)]), 1)
	VectorDraw.draw_shape(n, flap, LEATHER_LIGHT, LEATHER, LINE, Color.TRANSPARENT, 2.0)
	diamond(n, Vector2(-7.5, 1.5), Vector2(1.6, 2.4))


## Aba de tras da tunica: faixa de pano pelos pontos da corda (espaco local).
static func paint_cloth(n: CanvasItem, pts: PackedVector2Array) -> void:
	if pts.size() < 2:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in pts.size():
		var a := pts[maxi(i - 1, 0)]
		var b := pts[mini(i + 1, pts.size() - 1)]
		var normal := (b - a).normalized().orthogonal()
		var half := lerpf(7.0, 9.0, float(i) / float(pts.size() - 1))
		left.append(pts[i] + normal * half)
		right.append(pts[i] - normal * half)
	right.reverse()
	var shape := left + right
	VectorDraw.draw_shape(n, shape, NAVY, NAVY_SHADE, LINE, Color.TRANSPARENT, 4.0)
	trim(n, PackedVector2Array([left[left.size() - 1], right[0]]), 2.4)


# --- Cabeca ------------------------------------------------------------------

func paint_head(n: Node2D) -> void:
	_paint_hair_back(n)
	var head := VectorDraw.smooth(PackedVector2Array([
		Vector2(-15, -34), Vector2(-8, -43), Vector2(6, -45), Vector2(16, -38), Vector2(19, -28),
		Vector2(19, -19), Vector2(15, -10), Vector2(9, -4), Vector2(4, -5), Vector2(-3, -10),
		Vector2(-8, -13), Vector2(-14, -20), Vector2(-16, -27)]), 2)
	VectorDraw.draw_shape(n, head, SKIN, SKIN_SHADE, LINE, Color.TRANSPARENT, 3.0)
	# Orelha do lado visivel.
	VectorDraw.draw_shape(n, VectorDraw.ellipse(Vector2(-5, -22), Vector2(3.2, 4.6), 12), SKIN, SKIN_SHADE, 1.6)
	n.draw_arc(Vector2(-5, -22), 1.8, -1.2, 1.4, 6, SKIN_SHADE.darkened(0.25), 1.0, true)
	_paint_face(n)
	_paint_hair_front(n)
	_paint_brows(n)


func _paint_face(n: Node2D) -> void:
	n.draw_circle(Vector2(12, -15), 3.0, Color(1.0, 0.6, 0.55, 0.22))
	n.draw_line(Vector2(18.5, -19), Vector2(17.6, -16.5), SKIN_SHADE.darkened(0.25), 1.1, true)
	match face:
		Face.HURT:
			_paint_squint(n, Vector2(7, -23), 3.6)
			_paint_squint(n, Vector2(15.5, -23), 2.4)
			n.draw_polyline(PackedVector2Array([Vector2(11, -11), Vector2(13, -12.5), Vector2(15, -11), Vector2(16.5, -12)]), VectorDraw.OUTLINE, 1.3, true)
		Face.BLINK:
			n.draw_arc(Vector2(7, -24), 3.6, 0.35, PI - 0.35, 8, VectorDraw.OUTLINE, 1.6, true)
			n.draw_arc(Vector2(15.5, -24), 2.4, 0.35, PI - 0.35, 6, VectorDraw.OUTLINE, 1.4, true)
			n.draw_line(Vector2(12.5, -11), Vector2(16, -11.4), VectorDraw.OUTLINE, 1.2, true)
		_:
			_paint_eye(n, Vector2(7, -23), 1.0)
			_paint_eye(n, Vector2(15.6, -23), 0.66)
			if face == Face.FIERCE:
				var mouth := PackedVector2Array([Vector2(11.5, -12), Vector2(16.5, -12.5), Vector2(15.5, -9.5), Vector2(12.5, -9.5)])
				n.draw_colored_polygon(mouth, Color(0.45, 0.15, 0.15))
				n.draw_polyline(mouth + PackedVector2Array([mouth[0]]), VectorDraw.OUTLINE, 1.1, true)
				n.draw_line(Vector2(12, -11.6), Vector2(16, -12), Color.WHITE, 1.0)
			else:
				n.draw_line(Vector2(12.5, -11), Vector2(16, -11.4), VectorDraw.OUTLINE, 1.2, true)


## Olho de anime: branco, iris castanha grande, pupila, brilhos e
## palpebra de cima grossa. [param sx] estreita o olho do fundo.
func _paint_eye(n: Node2D, c: Vector2, sx: float) -> void:
	var white := VectorDraw.ellipse(c, Vector2(3.6 * sx, 4.0), 16)
	n.draw_colored_polygon(white, Color.WHITE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.5 * sx, 0.5), Vector2(2.7 * sx, 3.5), 16), EYE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.5 * sx, 1.4), Vector2(2.2 * sx, 2.2), 12), EYE.lightened(0.25))
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.6 * sx, 0.0), Vector2(1.3 * sx, 2.0), 12), EYE.darkened(0.6))
	n.draw_circle(c + Vector2(-0.6 * sx, -1.4), 0.95, Color.WHITE)
	n.draw_circle(c + Vector2(1.2 * sx, 1.8), 0.5, Color(1, 1, 1, 0.8))
	var lid := PackedVector2Array([c + Vector2(-4.0 * sx, -1.2), c + Vector2(-1.5 * sx, -4.2), c + Vector2(2.5 * sx, -4.4), c + Vector2(4.2 * sx, -2.6)])
	n.draw_polyline(lid, VectorDraw.OUTLINE, 1.9, true)
	n.draw_line(c + Vector2(-1.5 * sx, 4.0), c + Vector2(2.5 * sx, 3.8), SKIN_SHADE.darkened(0.3), 0.9, true)


## Sobrancelhas grossas e serias, por cima da franja (bravo = mais baixas).
func _paint_brows(n: Node2D) -> void:
	if face == Face.BLINK:
		return
	var drop := 1.8 if face == Face.FIERCE else 0.0
	if face == Face.HURT:
		drop = -1.5
	n.draw_line(Vector2(3, -29.5), Vector2(10.5, -27.5 + drop), HAIR_SHADE, 1.8, true)
	n.draw_line(Vector2(13.5, -27.5 + drop), Vector2(18, -29), HAIR_SHADE, 1.5, true)


func _paint_squint(n: Node2D, c: Vector2, w: float) -> void:
	n.draw_polyline(PackedVector2Array([c + Vector2(-w, -2.2), c + Vector2(w * 0.6, 0), c + Vector2(-w, 2.2)]), VectorDraw.OUTLINE, 1.6, true)


func _paint_hair_back(n: Node2D) -> void:
	VectorDraw.draw_shape(n, _lagged(_hair_back, 1.3), HAIR_BACK, Color.TRANSPARENT, LINE)


func _paint_hair_front(n: Node2D) -> void:
	for lock in _hair_front:
		VectorDraw.draw_shape(n, _lagged(lock, 1.0), HAIR, HAIR_SHADE, LINE, HAIR_LIGHT, 3.0)


## Pontas do cabelo seguem a mola: quanto mais longe do centro, mais atrasam.
func _lagged(pts: PackedVector2Array, amount: float) -> PackedVector2Array:
	if hair_lag == Vector2.ZERO:
		return pts
	var out := PackedVector2Array()
	out.resize(pts.size())
	for i in pts.size():
		var d := (pts[i] - HEAD_CENTER).length() / 30.0
		out[i] = pts[i] + hair_lag * 0.6 * clampf(d * d, 0.0, 1.6) * amount
	return out


# --- Cabelo gerado -----------------------------------------------------------

func _build_hair() -> void:
	_hair_back = _spiky_arc(HEAD_CENTER + Vector2(-2, 0), 19.0, 24.5, 110.0, 320.0, 6)
	var cap := VectorDraw.smooth(PackedVector2Array([
		Vector2(-17, -28), Vector2(-14, -44), Vector2(0, -52), Vector2(14, -49), Vector2(21, -38),
		Vector2(20, -30), Vector2(12, -36), Vector2(4, -33), Vector2(-4, -37), Vector2(-9, -27)]), 2)
	_hair_front.clear()
	# Espetos de tras e de cima primeiro; franja e costeletas por ultimo.
	var locks: Array = [
		[Vector2(-15, -22), 112.0, 13.0, 9.0], [Vector2(-17, -32), 148.0, 13.0, 10.0],
		[Vector2(-12, -42), 192.0, 13.0, 11.0], [Vector2(-3, -48), 226.0, 11.0, 10.0],
		[Vector2(7, -50), 260.0, 9.0, 9.0], [Vector2(15, -46), 298.0, 8.0, 8.0],
		[Vector2(-10, -30), 105.0, 16.0, 9.0],
	]
	for l: Array in locks:
		_hair_front.append(_lock(l[0], l[1], l[2], l[3]))
	_hair_front.append(cap)
	var fringe: Array = [
		[Vector2(-3, -40), 100.0, 21.0, 8.0], [Vector2(2, -44), 92.0, 19.0, 9.0],
		[Vector2(8, -45), 78.0, 19.0, 10.0], [Vector2(14, -43), 62.0, 17.0, 9.0],
		[Vector2(19, -39), 72.0, 13.0, 7.0], [Vector2(4, -42), 112.0, 13.0, 7.0],
	]
	for l: Array in fringe:
		_hair_front.append(_lock(l[0], l[1], l[2], l[3]))


## Mecha pontuda: base larga em [param base], apontando para [param angle_deg].
func _lock(base: Vector2, angle_deg: float, length: float, width: float) -> PackedVector2Array:
	var dir := Vector2.from_angle(deg_to_rad(angle_deg))
	var side := dir.orthogonal()
	var tip := base + dir * length + side * length * 0.2
	return PackedVector2Array([
		base - side * width * 0.5, base + dir * length * 0.45 - side * width * 0.35, tip,
		base + dir * length * 0.55 + side * width * 0.25, base + side * width * 0.5])


func _spiky_arc(center: Vector2, r_in: float, r_out: float, from_deg: float, to_deg: float, spikes: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var steps := spikes * 2
	for i in steps + 1:
		var a := deg_to_rad(lerpf(from_deg, to_deg, float(i) / float(steps)))
		var r := r_out if i % 2 == 1 else r_in
		pts.append(center + Vector2.from_angle(a) * r)
	pts.append(center + Vector2(8, 4))
	return pts


# --- Espada ------------------------------------------------------------------

## Espada desenhada ao longo de +y a partir da mao (cabo na mao).
func paint_sword(n: Node2D) -> void:
	var blade := PackedVector2Array([
		Vector2(-4.5, 12), Vector2(4.5, 12), Vector2(4.5, SWORD_LENGTH - 12), Vector2(0, SWORD_LENGTH), Vector2(-4.5, SWORD_LENGTH - 12)])
	VectorDraw.draw_shape(n, blade, BLADE, Color.TRANSPARENT, LINE)
	n.draw_colored_polygon(PackedVector2Array([Vector2(0, 12), Vector2(4.5, 12), Vector2(4.5, SWORD_LENGTH - 12), Vector2(0, SWORD_LENGTH)]), BLADE_SHADE)
	n.draw_line(Vector2(0, 14), Vector2(0, SWORD_LENGTH - 6), Color(0.5, 0.56, 0.66), 1.0, true)
	n.draw_line(Vector2(-2.2, 16), Vector2(-2.2, SWORD_LENGTH - 16), Color(1, 1, 1, 0.9), 1.4, true)
	var guard := VectorDraw.smooth(PackedVector2Array([
		Vector2(-13, 6), Vector2(-8, 9), Vector2(8, 9), Vector2(13, 6), Vector2(12, 12), Vector2(-12, 12)]), 1)
	VectorDraw.draw_shape(n, guard, GOLD, GOLD_SHADE, 1.6, Color.TRANSPARENT, 2.0)
	diamond(n, Vector2(0, 10.5), Vector2(2.4, 3.0), NAVY)
	var grip := Rect2(Vector2(-3, -10), Vector2(6, 17))
	n.draw_rect(grip.grow(1.4), VectorDraw.OUTLINE)
	n.draw_rect(grip, LEATHER)
	for i in 4:
		n.draw_line(Vector2(-3, -7 + i * 4.0), Vector2(3, -5 + i * 4.0), LEATHER_SHADE, 1.2)
	n.draw_circle(Vector2(0, -12), 4.4, VectorDraw.OUTLINE)
	n.draw_circle(Vector2(0, -12), 3.2, GOLD)
