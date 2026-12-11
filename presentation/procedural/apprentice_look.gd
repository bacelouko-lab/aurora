## Visual do Aprendiz desenhado por codigo. Modelo: folha de referencia do
## Aprendiz em tres vistas (proporcao de anime jovem): cabelo castanho
## espetado e volumoso, tunica bege de manga curta com gola em V e debrum
## marrom, cinto de couro com fivela dourada quadrada, bermuda marrom com
## barra dobrada, pernas de fora e botas altas de couro com cano dobrado.
## Cada funcao paint_* desenha uma peca no espaco local do osso dela,
## com o personagem olhando para a direita.
class_name ApprenticeLook
extends RefCounted

enum Face { NORMAL, FIERCE, HURT, BLINK }

const SKIN := Color(0.99, 0.85, 0.7)
const SKIN_SHADE := Color(0.91, 0.69, 0.55)
const HAIR := Color(0.6, 0.32, 0.17)
const HAIR_SHADE := Color(0.43, 0.21, 0.11)
const HAIR_LIGHT := Color(0.79, 0.49, 0.27)
const HAIR_BACK := Color(0.38, 0.19, 0.1)
const HAIR_TIP := Color(0.43, 0.21, 0.11)
const BROW := Color(0.36, 0.18, 0.09)
const EYE := Color(0.5, 0.29, 0.13)
const EYE_WHITE := Color(0.98, 0.97, 0.95)
const TUNIC := Color(0.93, 0.82, 0.66)
const TUNIC_SHADE := Color(0.8, 0.66, 0.5)
const TUNIC_LIGHT := Color(0.98, 0.91, 0.79)
const HEM := Color(0.62, 0.36, 0.2)
const GOLD := Color(0.8, 0.6, 0.31)
const GOLD_SHADE := Color(0.58, 0.4, 0.18)
const BELT := Color(0.44, 0.25, 0.15)
const BELT_SHADE := Color(0.31, 0.17, 0.1)
const BELT_LIGHT := Color(0.56, 0.34, 0.21)
const SHORTS := Color(0.52, 0.29, 0.17)
const SHORTS_SHADE := Color(0.38, 0.2, 0.12)
const SHORTS_LIGHT := Color(0.63, 0.38, 0.23)
const BOOT := Color(0.58, 0.33, 0.19)
const BOOT_SHADE := Color(0.42, 0.22, 0.13)
const BOOT_LIGHT := Color(0.71, 0.44, 0.27)
const SOLE := Color(0.33, 0.18, 0.11)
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

## Mechas do cabelo: cada uma e [poligono, ponta arroxeada ou vazio].
var _hair_mass := PackedVector2Array()
var _bangs := PackedVector2Array()
var _strands_back: Array[PackedVector2Array] = []
var _strands_front: Array[PackedVector2Array] = []
var _tips_back: Array[PackedVector2Array] = []
var _tips_front: Array[PackedVector2Array] = []


func _init() -> void:
	_build_hair()


## Debrum marrom (gola e barra das mangas).
static func trim(n: CanvasItem, pts: PackedVector2Array, width: float = 2.2) -> void:
	VectorDraw.draw_stroke(n, pts, HEM, width, 1.0)


## Fivela quadrada dourada com o pino no meio.
static func buckle(n: CanvasItem, rect: Rect2) -> void:
	n.draw_rect(rect.grow(1.2), VectorDraw.OUTLINE)
	n.draw_rect(rect, GOLD)
	n.draw_rect(Rect2(rect.position + Vector2(0, rect.size.y * 0.62), Vector2(rect.size.x, rect.size.y * 0.38)), GOLD_SHADE)
	n.draw_rect(rect.grow(-rect.size.x * 0.24), BELT)
	n.draw_line(rect.get_center() + Vector2(-rect.size.x * 0.1, 0), rect.get_center() + Vector2(rect.size.x * 0.5, 0), GOLD, 1.4)


# --- Bracos ------------------------------------------------------------------

func paint_upper_arm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(0, 6), Vector2(0, UPPER_ARM), 5.6, 5.0), SKIN, SKIN_SHADE, LINE)
	# Manga curta e larga da tunica, com barra marrom.
	var sleeve := VectorDraw.smooth(PackedVector2Array([
		Vector2(-9, -7), Vector2(9, -8), Vector2(11, 4), Vector2(11.5, 15), Vector2(-9.5, 16), Vector2(-10.5, 4)]), 2)
	VectorDraw.draw_shape(n, sleeve, TUNIC, TUNIC_SHADE, LINE, TUNIC_LIGHT, 4.0)
	n.draw_line(Vector2(-3, 1), Vector2(-4, 11), TUNIC_SHADE, 1.3, true)
	trim(n, PackedVector2Array([Vector2(-9.5, 15.5), Vector2(11.5, 14.5)]), 2.4)


func paint_forearm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, FOREARM), 5.2, 4.4), SKIN, SKIN_SHADE, LINE)
	n.draw_line(Vector2(2.5, 6), Vector2(3, 18), SKIN_SHADE, 1.0, true)


## Punho fechado (segurando o cabo ou cerrado).
func paint_hand(n: Node2D) -> void:
	var fist := VectorDraw.smooth(PackedVector2Array([
		Vector2(-5.5, -1), Vector2(5.5, -1), Vector2(9, 6), Vector2(8.5, 12), Vector2(2, 14.5), Vector2(-5.5, 11)]), 2)
	VectorDraw.draw_shape(n, fist, SKIN, SKIN_SHADE, LINE, Color.TRANSPARENT, 2.5)
	# Dedos dobrados e o polegar por cima.
	for y: float in [6.0, 9.0, 12.0]:
		n.draw_line(Vector2(4.5, y), Vector2(8.5, y - 0.5), SKIN_SHADE.darkened(0.25), 1.0, true)
	n.draw_polyline(PackedVector2Array([Vector2(-1, 4), Vector2(3.5, 5.5), Vector2(6, 4)]), VectorDraw.OUTLINE, 1.0, true)


# --- Pernas ------------------------------------------------------------------

## Coxa: bermuda larga com a barra dobrada acima do joelho e a pele abaixo.
func paint_thigh(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(0, 20), Vector2(0, THIGH + 2), 7.6, 6.6), SKIN, SKIN_SHADE, LINE)
	var leg := VectorDraw.smooth(PackedVector2Array([
		Vector2(-12, -8), Vector2(12, -8), Vector2(14, 10), Vector2(13.5, 28), Vector2(-12.5, 29), Vector2(-13.5, 10)]), 2)
	VectorDraw.draw_shape(n, leg, SHORTS, SHORTS_SHADE, LINE, SHORTS_LIGHT, 5.0)
	n.draw_polyline(PackedVector2Array([Vector2(4, 4), Vector2(2, 14), Vector2(3, 22)]), SHORTS_SHADE, 1.6, true)
	var cuff := VectorDraw.smooth(PackedVector2Array([Vector2(-13.5, 23), Vector2(14, 22), Vector2(14.5, 31), Vector2(-13.5, 32)]), 1)
	VectorDraw.draw_shape(n, cuff, SHORTS_LIGHT, SHORTS, LINE, Color.TRANSPARENT, 3.0)
	n.draw_line(Vector2(-12, 26.5), Vector2(13, 25.5), SHORTS, 1.0, true)


## Canela de fora e o cano alto da bota, dobrado para baixo no topo.
func paint_shin(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(0, -4), Vector2(0, 26), 6.4, 5.4), SKIN, SKIN_SHADE, LINE)
	n.draw_arc(Vector2(1, -1), 3.0, 0.3, 2.6, 6, SKIN_SHADE, 1.0, true)
	var shaft := VectorDraw.smooth(PackedVector2Array([Vector2(-8.5, 22), Vector2(8.5, 22), Vector2(9, SHIN + 3), Vector2(-9, SHIN + 3)]), 1)
	VectorDraw.draw_shape(n, shaft, BOOT, BOOT_SHADE, LINE, BOOT_LIGHT, 4.0)
	n.draw_polyline(PackedVector2Array([Vector2(-3, 30), Vector2(-1, 36), Vector2(-3, 42)]), BOOT_SHADE, 1.3, true)
	_paint_boot_cuff(n)


## Dobra larga e mole no topo da bota.
func _paint_boot_cuff(n: Node2D) -> void:
	var cuff := VectorDraw.smooth(PackedVector2Array([
		Vector2(-10.5, 14), Vector2(-3, 12.5), Vector2(10.5, 13.5), Vector2(12, 20), Vector2(11, 28),
		Vector2(2, 29.5), Vector2(-11, 28), Vector2(-12, 20)]), 2)
	VectorDraw.draw_shape(n, cuff, BOOT, BOOT_SHADE, LINE, BOOT_LIGHT, 4.0)
	n.draw_polyline(PackedVector2Array([Vector2(-6, 15.5), Vector2(-5, 21), Vector2(-6.5, 26.5)]), BOOT_SHADE, 1.3, true)
	n.draw_polyline(PackedVector2Array([Vector2(6, 16), Vector2(7, 23)]), BOOT_SHADE, 1.2, true)


## Pe da bota: bico redondo e grande, sola grossa e salto.
func paint_foot(n: Node2D) -> void:
	var boot := VectorDraw.smooth(PackedVector2Array([
		Vector2(-9.5, -12), Vector2(9, -12), Vector2(11, -4), Vector2(19, -2), Vector2(25, 3),
		Vector2(24.5, ANKLE - 3), Vector2(-11, ANKLE - 3), Vector2(-11.5, 0)]), 2)
	VectorDraw.draw_shape(n, boot, BOOT, BOOT_SHADE, LINE, BOOT_LIGHT, 4.0)
	n.draw_arc(Vector2(17, 6), 7.5, PI + 0.3, TAU - 0.3, 8, BOOT_SHADE, 1.3, true)
	VectorDraw.fill(n, VectorDraw.ellipse(Vector2(18, 1), Vector2(3.5, 1.8), 10), Color(BOOT_LIGHT, 0.8))
	var sole := PackedVector2Array([Vector2(-11.5, ANKLE - 3.5), Vector2(25, ANKLE - 3.5), Vector2(24, ANKLE), Vector2(-11, ANKLE)])
	VectorDraw.draw_shape(n, sole, SOLE, Color.TRANSPARENT, 1.6)


## Fundilho da bermuda entre as pernas (quase todo coberto pela tunica).
func paint_shorts(n: Node2D) -> void:
	var shape := VectorDraw.smooth(PackedVector2Array([
		Vector2(-14, -10), Vector2(14, -10), Vector2(16, 10), Vector2(2, 16), Vector2(0, 10), Vector2(-2, 16), Vector2(-16, 10)]), 2)
	VectorDraw.draw_shape(n, shape, SHORTS, SHORTS_SHADE, LINE, Color.TRANSPARENT, 5.0)


# --- Tronco ------------------------------------------------------------------

func paint_torso(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2(2, -52), Vector2(3, -66), 5.0, 4.6), SKIN, SKIN_SHADE, LINE)
	_paint_skirt(n)
	var body := VectorDraw.smooth(PackedVector2Array([
		Vector2(-11, -57), Vector2(-13.5, -42), Vector2(-11.5, -24), Vector2(-12, -8), Vector2(13, -8),
		Vector2(12.5, -22), Vector2(14.5, -40), Vector2(12, -55), Vector2(4, -58)]), 2)
	VectorDraw.draw_shape(n, body, TUNIC, TUNIC_SHADE, LINE, TUNIC_LIGHT, 6.0)
	# Dobras do linho.
	n.draw_polyline(PackedVector2Array([Vector2(-6, -44), Vector2(-4, -32), Vector2(-6, -20)]), TUNIC_SHADE, 1.4, true)
	n.draw_polyline(PackedVector2Array([Vector2(10, -38), Vector2(9, -26)]), TUNIC_SHADE, 1.2, true)
	_paint_collar(n)
	_paint_belt(n)


## Barra da tunica abaixo do cinto, com a fenda na frente.
func _paint_skirt(n: Node2D) -> void:
	var skirt := VectorDraw.smooth(PackedVector2Array([
		Vector2(-13, -10), Vector2(14, -10), Vector2(16.5, 8), Vector2(17.5, 19), Vector2(8, 19),
		Vector2(6, 12), Vector2(4, 19), Vector2(-13.5, 20), Vector2(-15, 6)]), 1)
	VectorDraw.draw_shape(n, skirt, TUNIC, TUNIC_SHADE, LINE, TUNIC_LIGHT, 5.0)
	n.draw_polyline(PackedVector2Array([Vector2(6, -4), Vector2(6, 12)]), TUNIC_SHADE.darkened(0.15), 1.4, true)
	n.draw_polyline(PackedVector2Array([Vector2(-7, -2), Vector2(-8, 16)]), TUNIC_SHADE, 1.3, true)


## Gola em pe baixa com debrum marrom e o decote em V.
func _paint_collar(n: Node2D) -> void:
	var v_neck := PackedVector2Array([Vector2(3, -58), Vector2(11, -57.5), Vector2(7.5, -43)])
	VectorDraw.draw_shape(n, v_neck, SKIN, SKIN_SHADE, 0.0, Color.TRANSPARENT, 2.0)
	trim(n, PackedVector2Array([Vector2(3, -58), Vector2(7.5, -43), Vector2(11, -57.5)]), 2.0)
	var back := PackedVector2Array([Vector2(-5, -56.5), Vector2(-4, -60), Vector2(3, -60.5), Vector2(3, -57.5)])
	VectorDraw.draw_shape(n, back, HEM, HEM.darkened(0.3), LINE)


## Cinto de couro com fivela quadrada dourada.
func _paint_belt(n: Node2D) -> void:
	var belt := PackedVector2Array([Vector2(-13, -14), Vector2(15, -12.5), Vector2(15, -5), Vector2(-13, -6.5)])
	VectorDraw.draw_shape(n, belt, BELT, BELT_SHADE, LINE, BELT_LIGHT, 2.5)
	n.draw_line(Vector2(-12, -8), Vector2(14, -6.5), BELT_SHADE, 1.0, true)
	buckle(n, Rect2(Vector2(4.5, -15), Vector2(10, 11)))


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
		var half := lerpf(6.0, 7.5, float(i) / float(pts.size() - 1))
		left.append(pts[i] + normal * half)
		right.append(pts[i] - normal * half)
	right.reverse()
	VectorDraw.draw_shape(n, left + right, TUNIC, TUNIC_SHADE, LINE, Color.TRANSPARENT, 4.0)


# --- Cabeca ------------------------------------------------------------------

func paint_head(n: Node2D) -> void:
	_paint_hair_back(n)
	# Rosto de anime em tres quartos: maca alta, queixo em V fino.
	var head := VectorDraw.smooth(PackedVector2Array([
		Vector2(-15, -32), Vector2(-6, -44), Vector2(8, -45), Vector2(17, -37), Vector2(19.5, -28),
		Vector2(19.5, -20), Vector2(16, -12), Vector2(9.5, -3), Vector2(3, -6), Vector2(-4, -12),
		Vector2(-12, -18), Vector2(-16, -26)]), 1)
	VectorDraw.draw_shape(n, head, SKIN, SKIN_SHADE, LINE, Color.TRANSPARENT, 3.0)
	# Sombra do cabelo na testa e do queixo no pescoco.
	VectorDraw.fill(n, PackedVector2Array([Vector2(-2, -33), Vector2(19, -33), Vector2(19.5, -30), Vector2(8, -29), Vector2(-2, -30)]), Color(SKIN_SHADE, 0.6))
	VectorDraw.draw_shape(n, VectorDraw.ellipse(Vector2(-5, -20), Vector2(3.2, 4.6), 12), SKIN, SKIN_SHADE, 1.6)
	n.draw_arc(Vector2(-5, -20), 1.8, -1.2, 1.4, 6, SKIN_SHADE.darkened(0.25), 1.0, true)
	_paint_face(n)
	_paint_hair_front(n, head)
	_paint_brows(n)


func _paint_face(n: Node2D) -> void:
	# Nariz: so a sombra do lado, como no retrato.
	VectorDraw.fill(n, PackedVector2Array([Vector2(18.6, -20), Vector2(17.6, -15.5), Vector2(16.4, -16)]), SKIN_SHADE.darkened(0.1))
	match face:
		Face.HURT:
			_paint_squint(n, Vector2(7, -22), 3.8)
			_paint_squint(n, Vector2(15.8, -22), 2.4)
			n.draw_polyline(PackedVector2Array([Vector2(11.5, -9.5), Vector2(13.5, -11), Vector2(15.5, -9.5)]), VectorDraw.OUTLINE, 1.3, true)
		Face.BLINK:
			n.draw_polyline(PackedVector2Array([Vector2(3, -22), Vector2(7, -20.6), Vector2(11, -21.6)]), VectorDraw.OUTLINE, 1.8, true)
			n.draw_polyline(PackedVector2Array([Vector2(14, -21.5), Vector2(16, -20.8), Vector2(18, -21.4)]), VectorDraw.OUTLINE, 1.5, true)
			_paint_mouth(n, false)
		_:
			_paint_eye(n, Vector2(7, -21.5), 1.2)
			_paint_eye(n, Vector2(16.4, -21.5), 0.66)
			_paint_mouth(n, face == Face.FIERCE)


## Sorriso leve; no golpe abre a boca.
func _paint_mouth(n: Node2D, open: bool) -> void:
	if open:
		var mouth := PackedVector2Array([Vector2(11.5, -10.5), Vector2(16.5, -11), Vector2(15.5, -8), Vector2(12.5, -8)])
		n.draw_colored_polygon(mouth, Color(0.45, 0.15, 0.15))
		n.draw_polyline(mouth + PackedVector2Array([mouth[0]]), VectorDraw.OUTLINE, 1.1, true)
		return
	# Sorriso confiante de canto, como na referencia.
	n.draw_polyline(PackedVector2Array([Vector2(10, -10.6), Vector2(12.5, -9.2), Vector2(15.5, -9.6), Vector2(16.6, -11)]), VectorDraw.OUTLINE, 1.3, true)


## Olho amendoado de anime: branco frio, iris castanha com topo escuro,
## brilho grande, linha de cilios grossa com ponta para fora e palpebra de
## baixo fina. [param sx] estreita o olho do fundo (tres quartos).
func _paint_eye(n: Node2D, c: Vector2, sx: float) -> void:
	var sy := maxf(sx, 1.0) * 1.08
	var almond := PackedVector2Array([c + Vector2(-4.4 * sx, -0.4 * sy), c + Vector2(-2.0 * sx, -3.4 * sy), c + Vector2(2.6 * sx, -3.6 * sy),
		c + Vector2(4.6 * sx, -1.4 * sy), c + Vector2(3.6 * sx, 2.6 * sy), c + Vector2(-0.5 * sx, 3.4 * sy), c + Vector2(-3.6 * sx, 2.0 * sy)])
	n.draw_colored_polygon(almond, EYE_WHITE)
	var iris := VectorDraw.ellipse(c + Vector2(0.6 * sx, 0.2 * sy), Vector2(2.7 * sx, 3.4 * sy), 16)
	var top := VectorDraw.ellipse(c + Vector2(0.6 * sx, -2.2 * sy), Vector2(2.8 * sx, 2.0 * sy), 12)
	for part in Geometry2D.intersect_polygons(iris, almond):
		n.draw_colored_polygon(part, EYE)
		for dark in Geometry2D.intersect_polygons(top, part):
			n.draw_colored_polygon(dark, EYE.darkened(0.55))
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(0.6 * sx, 0.6 * sy), Vector2(1.2 * sx, 1.8 * sy), 10), EYE.darkened(0.7))
	n.draw_circle(c + Vector2(1.4 * sx, -1.0 * sy), 1.1 * maxf(sx, 0.75), Color.WHITE)
	n.draw_circle(c + Vector2(-0.6 * sx, 1.8 * sy), 0.5, Color(1, 1, 1, 0.75))
	var lid := PackedVector2Array([c + Vector2(-4.8 * sx, 0.2 * sy), c + Vector2(-2.2 * sx, -3.6 * sy), c + Vector2(2.6 * sx, -3.9 * sy),
		c + Vector2(5.0 * sx, -1.6 * sy), c + Vector2(6.0 * sx, -2.8 * sy)])
	n.draw_polyline(lid, VectorDraw.OUTLINE, 2.6, true)
	n.draw_line(c + Vector2(1.0 * sx, 3.3 * sy), c + Vector2(3.8 * sx, 2.4 * sy), VectorDraw.OUTLINE, 0.9, true)


## Sobrancelhas grossas, descendo para o centro (cara seria; bravo = mais baixas).
func _paint_brows(n: Node2D) -> void:
	if face == Face.BLINK:
		return
	var drop := 1.6 if face == Face.FIERCE else 0.0
	if face == Face.HURT:
		drop = -1.8
	var near := PackedVector2Array([Vector2(1.5, -30), Vector2(12, -28.6 + drop), Vector2(11.6, -27.2 + drop), Vector2(2, -28.4)])
	var far := PackedVector2Array([Vector2(14, -28.6 + drop), Vector2(19.2, -29.6), Vector2(19, -28.4), Vector2(14.2, -27.2 + drop)])
	for brow: PackedVector2Array in [near, far]:
		VectorDraw.draw_shape(n, brow, BROW, Color.TRANSPARENT, 0.8)


func _paint_squint(n: Node2D, c: Vector2, w: float) -> void:
	n.draw_polyline(PackedVector2Array([c + Vector2(-w, -2.2), c + Vector2(w * 0.6, 0), c + Vector2(-w, 2.2)]), VectorDraw.OUTLINE, 1.6, true)


## Cabelo de tras + topo: uma silhueta unica (todas as mechas fundidas),
## com um so contorno; as mechas viram so riscos finos por dentro.
func _paint_hair_back(n: Node2D) -> void:
	VectorDraw.draw_shape(n, _lagged(_hair_mass, 1.0), HAIR, HAIR_SHADE, LINE, HAIR_LIGHT, 3.0)
	_paint_hair_details(n, _strands_back, _tips_back)


## Franja: mesma massa de cabelo; o contorno so aparece onde ela passa por
## cima do rosto, para nao parecer uma peruca em cima da outra.
func _paint_hair_front(n: Node2D, head: PackedVector2Array) -> void:
	var bangs := _lagged(_bangs, 1.0)
	VectorDraw.draw_shape(n, bangs, HAIR, HAIR_SHADE, 0.0, HAIR_LIGHT, 3.0)
	_paint_hair_details(n, _strands_front, _tips_front)
	var edge := bangs + PackedVector2Array([bangs[0]])
	var parts: Array[PackedVector2Array] = [edge]
	for behind in Geometry2D.clip_polygons(_lagged(_hair_mass, 1.0), head):
		if Geometry2D.is_polygon_clockwise(behind):
			continue
		var kept: Array[PackedVector2Array] = []
		for part in parts:
			kept.append_array(Geometry2D.clip_polyline_with_polygon(part, behind))
		parts = kept
	for part in parts:
		n.draw_polyline(part, VectorDraw.OUTLINE, LINE, true)


func _paint_hair_details(n: Node2D, strands: Array[PackedVector2Array], tips: Array[PackedVector2Array]) -> void:
	for tip in tips:
		VectorDraw.fill(n, _lagged(tip, 1.0), Color(HAIR_TIP, 0.7))
	for strand in strands:
		n.draw_polyline(_lagged(strand, 1.0), HAIR_SHADE.darkened(0.25), 1.1, true)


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


# --- Cabelo (retrato de referencia) ------------------------------------------
# Volume grande e baguncado feito de mechas curvas que saem do alto da cabeca:
# as de tras abrem para os lados com pontas arroxeadas, as de cima espetam
# para cima e para a frente, a franja cai sobre a testa com uma mecha comprida
# entre os olhos, e uma mecha solta (antena) no topo.

func _build_hair() -> void:
	var back: Array[Array] = []
	for l: Array in [
			[Vector2(2, -50), Vector2(-6, -62), Vector2(-17, -60), 18.0, false],
			[Vector2(-2, -48), Vector2(-18, -54), Vector2(-29, -44), 20.0, false],
			[Vector2(-4, -44), Vector2(-20, -46), Vector2(-31, -34), 18.0, true],
			[Vector2(-6, -38), Vector2(-22, -36), Vector2(-30, -23), 18.0, true],
			[Vector2(-8, -30), Vector2(-20, -22), Vector2(-25, -10), 16.0, true],
			[Vector2(-6, -24), Vector2(-12, -14), Vector2(-14, -3), 12.0, true],
			[Vector2(-4, -50), Vector2(-6, -60), Vector2(-15, -61), 16.0, false],
			[Vector2(1, -51), Vector2(5, -66), Vector2(13, -66), 6.0, false],
			[Vector2(2, -50), Vector2(10, -60), Vector2(20, -56), 18.0, false],
			[Vector2(6, -48), Vector2(18, -52), Vector2(28, -44), 16.0, false],
			[Vector2(8, -44), Vector2(21, -41), Vector2(26, -31), 13.0, true]]:
		back.append(l)
	var front: Array[Array] = [
			[Vector2(-9, -46), Vector2(-18, -32), Vector2(-15, -14), 13.0, true],
			[Vector2(-8, -40), Vector2(-11, -27), Vector2(-9, -13), 11.0, true],
			[Vector2(-6, -46), Vector2(-7, -34), Vector2(-5, -25), 13.0, false],
			[Vector2(-2, -48), Vector2(0, -37), Vector2(1.5, -27), 13.0, false],
			[Vector2(3, -48), Vector2(7, -37), Vector2(8.5, -29), 12.0, false],
			[Vector2(10, -46), Vector2(16, -37), Vector2(18.5, -27), 12.0, false],
			[Vector2(6, -48), Vector2(12, -34), Vector2(13, -17), 11.0, false]]
	_strands_back.clear()
	_strands_front.clear()
	_tips_back.clear()
	_tips_front.clear()
	_hair_mass = _fuse(back, VectorDraw.ellipse(Vector2(0, -40), Vector2(19, 15), 20), _strands_back, _tips_back)
	_bangs = _fuse(front, PackedVector2Array(), _strands_front, _tips_front)


## Funde as mechas numa silhueta so e guarda o risco central de cada uma
## (detalhe interno) e as pontas roxas.
func _fuse(locks: Array[Array], base: PackedVector2Array, strands: Array[PackedVector2Array],
		tips: Array[PackedVector2Array]) -> PackedVector2Array:
	var mass := base
	for l: Array in locks:
		var lock := _lock(l[0], l[1], l[2], l[3], l[4])
		mass = _merge(mass, lock[0]) if not mass.is_empty() else lock[0]
		strands.append(lock[2])
		var tip: PackedVector2Array = lock[1]
		if not tip.is_empty():
			tips.append(tip)
	# Fecha frestas finas entre mechas vizinhas.
	var grown := Geometry2D.offset_polygon(mass, 1.5, Geometry2D.JOIN_ROUND)
	if grown.is_empty():
		return mass
	var closed := Geometry2D.offset_polygon(_largest(grown), -1.5, Geometry2D.JOIN_ROUND)
	return _largest(closed) if not closed.is_empty() else mass


func _merge(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	return _largest(Geometry2D.merge_polygons(a, b))


func _largest(polys: Array[PackedVector2Array]) -> PackedVector2Array:
	var best := PackedVector2Array()
	var best_area := -1.0
	for poly in polys:
		var area := 0.0
		for i in poly.size():
			area += poly[i].cross(poly[(i + 1) % poly.size()])
		if absf(area) > best_area:
			best_area = absf(area)
			best = poly
	return best


## Mecha curva (bezier quadratica) que afina ate a ponta. Devolve
## [poligono, ponta, risco central] (ponta vazia se [param purple] for falso).
func _lock(root: Vector2, ctrl: Vector2, tip: Vector2, width: float, purple: bool) -> Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var steps := 8
	for i in steps + 1:
		var t := float(i) / float(steps)
		var p := root.lerp(ctrl, t).lerp(ctrl.lerp(tip, t), t)
		var tangent := (ctrl - root).lerp(tip - ctrl, t).normalized()
		var w := width * 0.5 * pow(1.0 - t, 0.85)
		left.append(p + tangent.orthogonal() * w)
		right.append(p - tangent.orthogonal() * w)
	right.reverse()
	var poly := left + right
	var tip_poly := PackedVector2Array()
	if purple:
		var cut := 6
		tip_poly = left.slice(cut) + right.slice(0, steps + 1 - cut)
	var strand := PackedVector2Array()
	for i in range(3, steps):
		var t := float(i) / float(steps)
		strand.append(root.lerp(ctrl, t).lerp(ctrl.lerp(tip, t), t))
	return [poly, tip_poly, strand]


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
	VectorDraw.draw_shape(n, guard, Color(0.62, 0.6, 0.58), Color(0.44, 0.42, 0.42), 1.6, Color.TRANSPARENT, 2.0)
	var grip := Rect2(Vector2(-3, -10), Vector2(6, 17))
	n.draw_rect(grip.grow(1.4), VectorDraw.OUTLINE)
	n.draw_rect(grip, BELT)
	for i in 4:
		n.draw_line(Vector2(-3, -7 + i * 4.0), Vector2(3, -5 + i * 4.0), BELT_SHADE, 1.2)
	n.draw_circle(Vector2(0, -12), 4.4, VectorDraw.OUTLINE)
	n.draw_circle(Vector2(0, -12), 3.2, Color(0.62, 0.6, 0.58))
