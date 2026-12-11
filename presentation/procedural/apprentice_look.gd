## Visual do Aprendiz desenhado por codigo. Referencia: "Aprendiz de Fantasia
## em Traje Azul e Dourado" (anime, proporcao de adolescente, ~6 cabecas):
## cabelo castanho baguncado com pontas arroxeadas, tunica creme com capuz,
## colete azul-marinho com debrum dourado e amarracao no peito, mangas
## dobradas, cinto com fivela e bolsinha, luvas sem dedos com fivela, calca
## marrom larga e botas altas com aba dourada e fivela no tornozelo.
## Cada funcao paint_* desenha uma peca no espaco local do osso dela,
## com o personagem olhando para a direita.
class_name ApprenticeLook
extends RefCounted

enum Face { NORMAL, FIERCE, HURT, BLINK }

const SKIN := Color(1.0, 0.89, 0.8)
const SKIN_SHADE := Color(0.93, 0.73, 0.64)
const HAIR := Color(0.42, 0.24, 0.15)
const HAIR_SHADE := Color(0.27, 0.14, 0.11)
const HAIR_LIGHT := Color(0.6, 0.38, 0.24)
const HAIR_TIP := Color(0.36, 0.2, 0.36)
const CREAM := Color(0.95, 0.9, 0.82)
const CREAM_SHADE := Color(0.82, 0.73, 0.64)
const NAVY := Color(0.23, 0.24, 0.47)
const NAVY_SHADE := Color(0.15, 0.15, 0.33)
const GOLD := Color(0.88, 0.7, 0.38)
const GOLD_SHADE := Color(0.66, 0.48, 0.23)
const LEATHER := Color(0.43, 0.27, 0.18)
const LEATHER_SHADE := Color(0.3, 0.18, 0.12)
const LEATHER_LIGHT := Color(0.57, 0.38, 0.25)
const PANTS := Color(0.34, 0.22, 0.16)
const PANTS_SHADE := Color(0.24, 0.15, 0.11)
const EYE := Color(0.45, 0.26, 0.13)
const BLADE := Color(0.86, 0.91, 0.97)
const BLADE_SHADE := Color(0.62, 0.7, 0.8)
const NONE := Color.TRANSPARENT

const UPPER_ARM := 40.0
const FOREARM := 36.0
const THIGH := 58.0
const SHIN := 58.0
const TORSO := 70.0
const SWORD_LENGTH := 112.0

var face: Face = Face.NORMAL
## Atraso do cabelo (mola): as pontas dos fios se deslocam por isto.
var hair_lag := Vector2.ZERO

var _hair_back: Array[PackedVector2Array] = []
var _hair_front: Array[PackedVector2Array] = []
var _hair_tips: Array[PackedVector2Array] = []
var _hair_strands: Array[PackedVector2Array] = []


func _init() -> void:
	_build_hair()


func _shape(n: Node2D, pts: Array, fill: Color, shade: Color = NONE, light: Color = NONE, w: float = 2.5, off: float = 5.0, passes: int = 2) -> void:
	VectorDraw.draw_shape(n, VectorDraw.smooth(PackedVector2Array(pts), passes), fill, shade, w, light, off)


func _trim(n: Node2D, pts: Array, width: float = 3.0) -> void:
	VectorDraw.draw_stroke(n, PackedVector2Array(pts), GOLD, width, 1.2)


# --- Bracos ------------------------------------------------------------------

func paint_upper_arm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, UPPER_ARM), 8.0, 6.5), SKIN, SKIN_SHADE, 2.5, NONE, 4.0)
	# Manga larga creme ate o cotovelo, com a barra dobrada e a estrela dourada.
	_shape(n, [Vector2(-12, -8), Vector2(12, -8), Vector2(13, 22), Vector2(-12, 24)], CREAM, CREAM_SHADE, NONE, 2.5, 6.0)
	_shape(n, [Vector2(-13, 20), Vector2(13, 18), Vector2(13, 30), Vector2(-13, 31)], CREAM, CREAM_SHADE, NONE, 2.5, 3.0, 1)
	_star(n, Vector2(4, 25), 3.5)


func paint_forearm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, FOREARM), 6.5, 6.0), SKIN, SKIN_SHADE, 2.5, NONE, 4.0)
	# Bracadeira de couro com fivela.
	_shape(n, [Vector2(-9, 18), Vector2(9, 17), Vector2(10, 36), Vector2(-10, 36)], LEATHER, LEATHER_SHADE, LEATHER_LIGHT, 2.5, 4.0, 1)
	var buckle := Rect2(Vector2(1, 22), Vector2(8, 8))
	n.draw_rect(buckle.grow(1.5), VectorDraw.OUTLINE)
	n.draw_rect(buckle, GOLD)
	n.draw_rect(buckle.grow(-2.2), LEATHER)


func paint_hand(n: Node2D) -> void:
	# Luva sem dedos: punho de couro, pontas dos dedos de pele.
	_shape(n, [Vector2(-8, -2), Vector2(8, -2), Vector2(10, 10), Vector2(6, 15), Vector2(-7, 14), Vector2(-10, 6)], LEATHER, LEATHER_SHADE, NONE, 2.5, 3.0, 1)
	_shape(n, [Vector2(-6, 11), Vector2(8, 10), Vector2(7, 17), Vector2(-5, 17)], SKIN, SKIN_SHADE, NONE, 2.0, 2.0, 1)


# --- Pernas ------------------------------------------------------------------

func paint_thigh(n: Node2D) -> void:
	# Calca larga: estreita no quadril, bufante no joelho, com dobras escuras.
	_shape(n, [Vector2(-13, -10), Vector2(14, -10), Vector2(18, 28), Vector2(21, THIGH), Vector2(12, THIGH + 9),
		Vector2(-12, THIGH + 9), Vector2(-19, THIGH - 2), Vector2(-16, 26)], PANTS, PANTS_SHADE, Color(0.45, 0.3, 0.22), 2.5, 8.0)
	n.draw_polyline(PackedVector2Array([Vector2(6, 10), Vector2(2, 26), Vector2(8, 42)]), PANTS_SHADE, 2.0, true)
	n.draw_polyline(PackedVector2Array([Vector2(-10, 40), Vector2(-4, 50), Vector2(4, 54)]), PANTS_SHADE, 2.0, true)


func paint_shin(n: Node2D) -> void:
	# Cano da bota (a calca entra na bota logo abaixo do joelho).
	_shape(n, [Vector2(-11, 4), Vector2(11, 4), Vector2(10, SHIN + 6), Vector2(-10, SHIN + 6)], LEATHER, LEATHER_SHADE, LEATHER_LIGHT, 2.5, 5.0, 1)
	# Aba dobrada da bota com debrum dourado e ponta.
	var cuff := [Vector2(-15, 2), Vector2(15, 2), Vector2(14, 16), Vector2(4, 16), Vector2(0, 24), Vector2(-4, 16), Vector2(-14, 16)]
	VectorDraw.draw_shape(n, PackedVector2Array(cuff), LEATHER_LIGHT, LEATHER, 2.5, NONE, 4.0)
	_trim(n, [Vector2(-14, 15), Vector2(-4, 15), Vector2(0, 22), Vector2(4, 15), Vector2(14, 15)], 2.5)
	# Correia com fivela no tornozelo.
	n.draw_rect(Rect2(Vector2(-11, SHIN - 18), Vector2(22, 6)), LEATHER_SHADE)
	var buckle := Rect2(Vector2(2, SHIN - 20), Vector2(8, 10))
	n.draw_rect(buckle.grow(1.5), VectorDraw.OUTLINE)
	n.draw_rect(buckle, GOLD)
	n.draw_rect(buckle.grow(-2.2), LEATHER_SHADE)


func paint_foot(n: Node2D) -> void:
	_shape(n, [Vector2(-12, -8), Vector2(10, -8), Vector2(26, -2), Vector2(30, 8), Vector2(28, 13), Vector2(-13, 13)], LEATHER, LEATHER_SHADE, LEATHER_LIGHT, 2.5, 4.0)
	# Sola com borda dourada.
	_shape(n, [Vector2(-14, 10), Vector2(30, 10), Vector2(30, 15), Vector2(-14, 15)], GOLD, GOLD_SHADE, NONE, 2.0, 2.0, 1)


# --- Quadril e tronco --------------------------------------------------------

func paint_shorts(n: Node2D) -> void:
	_shape(n, [Vector2(-18, -14), Vector2(19, -14), Vector2(21, 10), Vector2(-20, 10)], PANTS, PANTS_SHADE, NONE, 2.5, 6.0)


func paint_torso(n: Node2D) -> void:
	_paint_hood(n)
	# Tunica creme (lado e costas) e barra abaixo do cinto.
	_shape(n, [Vector2(-17, 24), Vector2(-18, -10), Vector2(-19, -56), Vector2(-12, -68), Vector2(14, -68),
		Vector2(20, -56), Vector2(20, -10), Vector2(22, 18), Vector2(12, 30), Vector2(-6, 26)], CREAM, CREAM_SHADE, Color(1, 0.97, 0.92), 2.5, 9.0)
	# Colete azul na frente e nas costas, com debrum dourado.
	_shape(n, [Vector2(6, -64), Vector2(20, -56), Vector2(20, -8), Vector2(9, -8)], NAVY, NAVY_SHADE, NONE, 0.0, 4.0, 1)
	_shape(n, [Vector2(-19, -56), Vector2(-11, -64), Vector2(-8, -8), Vector2(-18, -8)], NAVY, NAVY_SHADE, NONE, 0.0, 4.0, 1)
	_trim(n, [Vector2(6, -64), Vector2(9, -8)])
	_trim(n, [Vector2(-11, -64), Vector2(-8, -8)])
	# Barra pontuda da tunica com debrum e estrela.
	_trim(n, [Vector2(-17, 22), Vector2(-6, 25), Vector2(12, 29), Vector2(22, 17)], 3.5)
	_star(n, Vector2(15, 14), 4.0)
	_paint_lacing(n)
	_paint_belt(n)


func _paint_hood(n: Node2D) -> void:
	# Capuz amontoado atras do pescoco.
	_shape(n, [Vector2(-24, -58), Vector2(-20, -76), Vector2(-4, -82), Vector2(8, -74), Vector2(2, -62), Vector2(-14, -52)], CREAM, CREAM_SHADE, NONE, 2.5, 6.0)


func _paint_lacing(n: Node2D) -> void:
	# Gola alta azul com debrum e a amarracao cruzada no peito.
	_shape(n, [Vector2(6, -66), Vector2(16, -64), Vector2(18, -78), Vector2(8, -80)], NAVY, NAVY_SHADE, NONE, 2.0, 3.0, 1)
	_trim(n, [Vector2(8, -80), Vector2(18, -78)], 2.5)
	var lace := PackedVector2Array()
	for i in 4:
		var y := -60.0 + i * 8.0
		lace.append(Vector2(13, y))
		lace.append(Vector2(19, y + 4))
	n.draw_polyline(lace, LEATHER, 2.0, true)
	n.draw_line(Vector2(17, -58), Vector2(22, -48), LEATHER, 2.0, true)


func _paint_belt(n: Node2D) -> void:
	_shape(n, [Vector2(-20, -14), Vector2(22, -14), Vector2(22, -3), Vector2(-20, -3)], LEATHER, LEATHER_SHADE, NONE, 2.5, 3.0, 0)
	var buckle := Rect2(Vector2(8, -17), Vector2(13, 16))
	n.draw_rect(buckle.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(buckle, GOLD)
	n.draw_rect(buckle.grow(-3.0), LEATHER)
	n.draw_line(Vector2(12, -9), Vector2(20, -9), GOLD, 2.0)
	# Bolsinha de couro no quadril, com fecho dourado.
	_shape(n, [Vector2(-14, -6), Vector2(2, -6), Vector2(3, 14), Vector2(-13, 14)], LEATHER, LEATHER_SHADE, LEATHER_LIGHT, 2.5, 4.0, 1)
	_shape(n, [Vector2(-15, -7), Vector2(3, -7), Vector2(3, 3), Vector2(-15, 3)], LEATHER_LIGHT, LEATHER, NONE, 2.0, 2.0, 0)
	n.draw_circle(Vector2(-6, 4), 2.6, GOLD)


func _star(n: Node2D, c: Vector2, r: float) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(c + Vector2.from_angle(-PI / 2.0 + TAU * i / 8.0) * (r if i % 2 == 0 else r * 0.35))
	n.draw_colored_polygon(pts, GOLD)


# --- Cabeca ------------------------------------------------------------------

func paint_head(n: Node2D) -> void:
	for strand in _hair_back:
		VectorDraw.draw_shape(n, _lagged(strand, 1.3), HAIR_SHADE, NONE, 2.5)
	for tip in _hair_tips:
		VectorDraw.fill(n, _lagged(tip, 1.3), HAIR_TIP)
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(0, 6), Vector2(1, -14), 6.0, 6.0), SKIN, SKIN_SHADE, 2.5, NONE, 3.0)
	# Rosto de anime em tres quartos: cranio, maca do rosto e queixo fino.
	_shape(n, [Vector2(-16, -16), Vector2(-22, -36), Vector2(-18, -56), Vector2(0, -64), Vector2(16, -58),
		Vector2(21, -42), Vector2(23, -28), Vector2(21, -18), Vector2(13, -6), Vector2(9, -2), Vector2(-2, -8)], SKIN, SKIN_SHADE, NONE, 2.5, 4.0, 1)
	VectorDraw.draw_shape(n, VectorDraw.ellipse(Vector2(-9, -27), Vector2(4.0, 6.5), 10), SKIN, SKIN_SHADE, 2.0, NONE, 2.0)
	_paint_face(n)
	for strand in _hair_front:
		VectorDraw.draw_shape(n, _lagged(strand, 1.0), HAIR, HAIR_SHADE, 2.2, HAIR_LIGHT, 5.0)
	for line in _hair_strands:
		n.draw_polyline(_lagged(line, 1.0), HAIR_SHADE, 1.8, true)
	# Brilho em faixa no alto da cabeca.
	n.draw_polyline(_lagged(PackedVector2Array([Vector2(-14, -62), Vector2(-4, -68), Vector2(8, -67)]), 1.0), Color(HAIR_LIGHT.lightened(0.2), 0.7), 2.0, true)


func _paint_face(n: Node2D) -> void:
	var near := Vector2(7, -29)
	var far := Vector2(18, -29)
	match face:
		Face.HURT:
			n.draw_polyline(PackedVector2Array([near + Vector2(-4, -4), near + Vector2(3, 0), near + Vector2(-4, 4)]), VectorDraw.OUTLINE, 2.4, true)
			n.draw_polyline(PackedVector2Array([far + Vector2(-2, -3), far + Vector2(2, 0), far + Vector2(-2, 3)]), VectorDraw.OUTLINE, 2.0, true)
			n.draw_arc(Vector2(14, -10), 3.0, PI + 0.4, TAU - 0.4, 6, VectorDraw.OUTLINE, 2.0, true)
		Face.BLINK:
			n.draw_line(near + Vector2(-5, 1), near + Vector2(5, 0), VectorDraw.OUTLINE, 2.6, true)
			n.draw_line(far + Vector2(-2.5, 1), far + Vector2(3, 0), VectorDraw.OUTLINE, 2.2, true)
			n.draw_line(Vector2(12, -11), Vector2(17, -11.5), VectorDraw.OUTLINE, 1.6, true)
		_:
			var fierce := face == Face.FIERCE
			_paint_eye(n, near, Vector2(1.0, 1.0), fierce)
			_paint_eye(n, far, Vector2(0.62, 0.95), fierce)
			if fierce:
				n.draw_colored_polygon(PackedVector2Array([Vector2(11, -12), Vector2(18, -12.5), Vector2(15, -8)]), Color(0.45, 0.15, 0.15))
			else:
				n.draw_line(Vector2(12, -11), Vector2(17, -11.5), VectorDraw.OUTLINE, 1.6, true)
	n.draw_polyline(PackedVector2Array([Vector2(21, -24), Vector2(23, -19), Vector2(20.5, -18)]), SKIN_SHADE.darkened(0.25), 1.5, true)


## Olho de anime: branco, iris alta com topo escuro, brilho e linha de cilios grossa.
func _paint_eye(n: Node2D, c: Vector2, s: Vector2, fierce: bool) -> void:
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0, 0.5) * s, Vector2(5.0, 5.5) * s, 14), Color.WHITE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.8, 0.6) * s, Vector2(3.4, 5.2) * s, 12), EYE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.8, -1.5) * s, Vector2(3.2, 2.6) * s, 10), EYE.darkened(0.55))
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.8, 1.0) * s, Vector2(1.5, 2.2) * s, 8), EYE.darkened(0.7))
	n.draw_circle(c + Vector2(-0.6, -1.2) * s, 1.3 * s.x + 0.3, Color.WHITE)
	n.draw_circle(c + Vector2(1.8, 3.2) * s, 0.7 * s.x + 0.2, Color(1, 1, 1, 0.8))
	var lash := PackedVector2Array([c + Vector2(-6, -3) * s, c + Vector2(-1, -5.8) * s, c + Vector2(5.5, -5) * s, c + Vector2(6.5, -2.5) * s])
	n.draw_polyline(lash, VectorDraw.OUTLINE, 3.2, true)
	n.draw_line(c + Vector2(-4, 5.6) * s, c + Vector2(4, 5.6) * s, Color(0.55, 0.35, 0.3, 0.7), 1.2, true)
	var drop := 2.0 if fierce else 0.6
	n.draw_line(c + Vector2(-6, -10.5) * s, c + Vector2(6, -9.5 + drop) * s, HAIR_SHADE, 2.4, true)


## Pontas do cabelo seguem a mola: quanto mais longe do centro, mais atrasam.
func _lagged(pts: PackedVector2Array, amount: float) -> PackedVector2Array:
	if hair_lag == Vector2.ZERO:
		return pts
	var out := PackedVector2Array()
	out.resize(pts.size())
	for i in pts.size():
		var d := (pts[i] - Vector2(0, -36)).length() / 36.0
		out[i] = pts[i] + hair_lag * clampf(d * d, 0.0, 1.6) * amount
	return out


# --- Cabelo gerado -----------------------------------------------------------

func _build_hair() -> void:
	_hair_back.clear()
	_hair_front.clear()
	_hair_strands.clear()
	# Silhueta de tras (atras do rosto): bordas serrilhadas caindo na nuca.
	_hair_back.append(PackedVector2Array([
		Vector2(-10, -6), Vector2(-19, -9), Vector2(-17, -15), Vector2(-28, -18), Vector2(-24, -25),
		Vector2(-34, -31), Vector2(-27, -37), Vector2(-35, -47), Vector2(-27, -52), Vector2(-31, -62),
		Vector2(-21, -64), Vector2(-24, -72), Vector2(-9, -71), Vector2(-9, -79), Vector2(4, -73),
		Vector2(8, -80), Vector2(16, -69), Vector2(26, -67), Vector2(22, -60), Vector2(8, -48),
		Vector2(-6, -40), Vector2(-10, -20)]))
	# Pontas arroxeadas na nuca e atras.
	_hair_tips = [
		PackedVector2Array([Vector2(-19, -9), Vector2(-17, -15), Vector2(-23, -14)]),
		PackedVector2Array([Vector2(-28, -18), Vector2(-24, -25), Vector2(-29, -24)]),
		PackedVector2Array([Vector2(-34, -31), Vector2(-27, -37), Vector2(-30, -33)]),
		PackedVector2Array([Vector2(-35, -47), Vector2(-27, -52), Vector2(-30, -47)]),
	]
	# Massa da frente: topo baguncado e franja serrilhada sobre a testa.
	_hair_front.append(PackedVector2Array([
		Vector2(-23, -42), Vector2(-27, -58), Vector2(-17, -69), Vector2(-7, -77), Vector2(5, -75),
		Vector2(16, -73), Vector2(23, -65), Vector2(31, -60), Vector2(26, -55), Vector2(29, -46),
		Vector2(24, -46), Vector2(23, -36), Vector2(18, -44), Vector2(12, -30), Vector2(10, -43),
		Vector2(5, -37), Vector2(2, -44), Vector2(-3, -36), Vector2(-5, -42), Vector2(-7, -34),
		Vector2(-6, -18), Vector2(-11, -28), Vector2(-14, -16), Vector2(-17, -32)]))
	# Fios internos (sombra) que dao a direcao das mechas.
	for line: Array in [
			[Vector2(-2, -68), Vector2(6, -56), Vector2(12, -34)],
			[Vector2(-8, -66), Vector2(-4, -52), Vector2(-3, -38)],
			[Vector2(6, -70), Vector2(16, -60), Vector2(22, -40)],
			[Vector2(-14, -60), Vector2(-12, -44), Vector2(-10, -26)],
			[Vector2(10, -66), Vector2(20, -58), Vector2(27, -50)]]:
		_hair_strands.append(PackedVector2Array(line))


## Mecha pontuda: base larga em [param base], apontando para [param angle_deg].
func _tuft(base: Vector2, angle_deg: float, length: float, width: float) -> PackedVector2Array:
	var dir := Vector2.from_angle(deg_to_rad(angle_deg))
	var side := dir.orthogonal()
	var tip := base + dir * length + side * length * 0.2
	return PackedVector2Array([
		base - side * width * 0.5, base + dir * length * 0.5 - side * width * 0.3, tip,
		base + dir * length * 0.55 + side * width * 0.2, base + side * width * 0.5])


# --- Espada ------------------------------------------------------------------

## Espada desenhada ao longo de +y a partir da mao (cabo na mao).
func paint_sword(n: Node2D) -> void:
	var l := SWORD_LENGTH
	var blade := PackedVector2Array([Vector2(-5.5, 14), Vector2(5.5, 14), Vector2(6, l - 14), Vector2(0, l), Vector2(-6, l - 14)])
	VectorDraw.draw_shape(n, blade, BLADE, NONE, 2.5)
	n.draw_colored_polygon(PackedVector2Array([Vector2(0, 14), Vector2(5.5, 14), Vector2(6, l - 14), Vector2(0, l)]), BLADE_SHADE)
	n.draw_line(Vector2(-2.5, 18), Vector2(-2.5, l - 18), Color(1, 1, 1, 0.9), 1.6, true)
	var guard := Rect2(Vector2(-13, 9), Vector2(26, 6))
	n.draw_rect(guard.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(guard, GOLD)
	var grip := Rect2(Vector2(-3.5, -12), Vector2(7, 21))
	n.draw_rect(grip.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(grip, LEATHER)
	n.draw_circle(Vector2(0, -14), 5.0, VectorDraw.OUTLINE)
	n.draw_circle(Vector2(0, -14), 3.2, GOLD)
