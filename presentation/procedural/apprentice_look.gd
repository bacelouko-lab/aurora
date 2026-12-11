## Visual do Aprendiz desenhado por codigo (referencia: Aprendiz V2 aprovado):
## cabeca grande de chibi, cabelo espetado castanho, tunica bege com gola em V,
## cinto com fivela dourada, calcao e botas marrons, faixa azul na testa.
## Cada funcao paint_* desenha uma peca no espaco local do osso dela,
## com o personagem olhando para a direita.
class_name ApprenticeLook
extends RefCounted

enum Face { NORMAL, FIERCE, HURT, BLINK }

const SKIN := Color(1.0, 0.87, 0.74)
const SKIN_SHADE := Color(0.95, 0.71, 0.6)
const HAIR := Color(0.58, 0.33, 0.18)
const HAIR_SHADE := Color(0.42, 0.22, 0.12)
const HAIR_LIGHT := Color(0.76, 0.48, 0.27)
const TUNIC := Color(0.95, 0.88, 0.75)
const TUNIC_SHADE := Color(0.83, 0.71, 0.56)
const BELT := Color(0.46, 0.27, 0.15)
const GOLD := Color(0.93, 0.72, 0.3)
const SHORTS := Color(0.56, 0.34, 0.2)
const SHORTS_SHADE := Color(0.43, 0.24, 0.14)
const BOOT := Color(0.6, 0.36, 0.2)
const BOOT_SHADE := Color(0.44, 0.25, 0.13)
const BOOT_LIGHT := Color(0.74, 0.5, 0.31)
const EYE := Color(0.5, 0.27, 0.12)
const BAND := Color(0.45, 0.62, 0.92)
const BAND_SHADE := Color(0.3, 0.44, 0.75)
const BLADE := Color(0.86, 0.91, 0.97)
const BLADE_SHADE := Color(0.62, 0.7, 0.8)
const GRIP := Color(0.4, 0.24, 0.14)

const UPPER_ARM := 22.0
const FOREARM := 20.0
const THIGH := 26.0
const SHIN := 24.0
const TORSO := 44.0
const HEAD_CENTER := Vector2(6, -36)
const HEAD_RADIUS := Vector2(41, 38)
const SWORD_LENGTH := 78.0

var face: Face = Face.NORMAL
## Atraso do cabelo (mola): as pontas dos fios se deslocam por isto.
var hair_lag := Vector2.ZERO
var show_band := true

var _hair_front: Array[PackedVector2Array] = []
var _hair_back := PackedVector2Array()


func _init() -> void:
	_build_hair()


# --- Corpo -------------------------------------------------------------------

func paint_upper_arm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, UPPER_ARM), 8.5, 7.0), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 4.0)
	# Manga curta da tunica.
	var sleeve := VectorDraw.smooth(PackedVector2Array([Vector2(-10, -5), Vector2(10, -5), Vector2(11, 10), Vector2(-11, 11)]), 2)
	VectorDraw.draw_shape(n, sleeve, TUNIC, TUNIC_SHADE, 3.0, Color.TRANSPARENT, 5.0)


func paint_forearm(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, FOREARM), 7.0, 6.5), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 4.0)


func paint_hand(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.ellipse(Vector2(0, 3), Vector2(8.5, 9.0), 16), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 4.0)
	n.draw_arc(Vector2(2, 3), 5.0, -0.6, 1.2, 6, VectorDraw.OUTLINE, 1.6, true)


func paint_thigh(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, THIGH), 10.0, 8.0), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 4.0)
	var cuff := VectorDraw.smooth(PackedVector2Array([Vector2(-12, -6), Vector2(12, -6), Vector2(13, 14), Vector2(-13, 15)]), 2)
	VectorDraw.draw_shape(n, cuff, SHORTS, SHORTS_SHADE, 3.0, Color.TRANSPARENT, 5.0)


func paint_shin(n: Node2D) -> void:
	VectorDraw.draw_shape(n, VectorDraw.capsule(Vector2.ZERO, Vector2(0, SHIN), 7.5, 7.0), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 4.0)
	# Cano da bota com dobra.
	var shaft := VectorDraw.smooth(PackedVector2Array([Vector2(-11, 6), Vector2(11, 5), Vector2(10, SHIN + 4), Vector2(-10, SHIN + 4)]), 2)
	VectorDraw.draw_shape(n, shaft, BOOT, BOOT_SHADE, 3.0, BOOT_LIGHT, 5.0)
	var fold := VectorDraw.smooth(PackedVector2Array([Vector2(-12, 2), Vector2(12, 1), Vector2(12, 9), Vector2(-12, 10)]), 1)
	VectorDraw.draw_shape(n, fold, BOOT_LIGHT, BOOT, 2.5, Color.TRANSPARENT, 3.0)


func paint_foot(n: Node2D) -> void:
	var boot := VectorDraw.smooth(PackedVector2Array([
		Vector2(-10, -6), Vector2(8, -6), Vector2(21, -1), Vector2(23, 6), Vector2(-11, 6)]), 2)
	VectorDraw.draw_shape(n, boot, BOOT, BOOT_SHADE, 3.0, BOOT_LIGHT, 4.0)
	n.draw_line(Vector2(-11, 5), Vector2(22, 5), BOOT_SHADE.darkened(0.3), 3.0, true)


func paint_shorts(n: Node2D) -> void:
	var shape := VectorDraw.smooth(PackedVector2Array([
		Vector2(-17, -8), Vector2(17, -8), Vector2(19, 12), Vector2(3, 14), Vector2(0, 8), Vector2(-3, 14), Vector2(-19, 12)]), 2)
	VectorDraw.draw_shape(n, shape, SHORTS, SHORTS_SHADE, 3.0, Color.TRANSPARENT, 6.0)


func paint_torso(n: Node2D) -> void:
	var body := VectorDraw.smooth(PackedVector2Array([
		Vector2(-17, 14), Vector2(-18, -6), Vector2(-19, -36), Vector2(-12, -45),
		Vector2(14, -45), Vector2(20, -36), Vector2(19, -6), Vector2(19, 14)]), 2)
	VectorDraw.draw_shape(n, body, TUNIC, TUNIC_SHADE, 3.0, Color(1, 0.97, 0.9), 8.0)
	# Gola em V e cordao.
	var collar := PackedVector2Array([Vector2(2, -45), Vector2(10, -32), Vector2(17, -45)])
	n.draw_colored_polygon(collar, SKIN_SHADE)
	n.draw_polyline(collar, VectorDraw.OUTLINE, 2.5, true)
	n.draw_line(Vector2(10, -32), Vector2(9, -24), VectorDraw.OUTLINE, 2.0, true)
	# Barra da tunica abrindo na frente.
	n.draw_line(Vector2(14, 0), Vector2(16, 14), TUNIC_SHADE.darkened(0.2), 2.0, true)
	_paint_belt(n)


func _paint_belt(n: Node2D) -> void:
	var belt := PackedVector2Array([Vector2(-19, -8), Vector2(20, -8), Vector2(20, 1), Vector2(-19, 1)])
	VectorDraw.draw_shape(n, belt, BELT, Color.TRANSPARENT, 2.5)
	var buckle := Rect2(Vector2(6, -10), Vector2(12, 13))
	n.draw_rect(buckle.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(buckle, GOLD)
	n.draw_rect(Rect2(Vector2(9, -7), Vector2(6, 7)), BELT)


# --- Cabeca ------------------------------------------------------------------

func paint_head(n: Node2D) -> void:
	_paint_hair_back(n)
	# Orelha atras do rosto.
	VectorDraw.draw_shape(n, VectorDraw.ellipse(Vector2(-16, -26), Vector2(8, 10), 12), SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 3.0)
	var head := VectorDraw.smooth(PackedVector2Array([
		Vector2(-30, -44), Vector2(-14, -70), Vector2(22, -72), Vector2(44, -50),
		Vector2(46, -22), Vector2(36, -4), Vector2(18, 4), Vector2(-6, 0), Vector2(-26, -14)]), 2)
	VectorDraw.draw_shape(n, head, SKIN, SKIN_SHADE, 3.0, Color.TRANSPARENT, 6.0)
	_paint_face(n)
	if show_band:
		_paint_band(n)
	_paint_hair_front(n)


func _paint_face(n: Node2D) -> void:
	var blush := Color(1.0, 0.55, 0.5, 0.35)
	n.draw_circle(Vector2(36, -16), 6.0, blush)
	n.draw_circle(Vector2(4, -16), 5.0, blush)
	match face:
		Face.HURT:
			_paint_squint(n, Vector2(31, -30), 8.0)
			_paint_squint(n, Vector2(9, -30), 6.0)
			n.draw_arc(Vector2(25, -7), 5.0, PI + 0.4, TAU - 0.4, 8, VectorDraw.OUTLINE, 2.5, true)
		Face.BLINK:
			n.draw_arc(Vector2(31, -28), 8.0, 0.3, PI - 0.3, 8, VectorDraw.OUTLINE, 3.0, true)
			n.draw_arc(Vector2(9, -28), 6.0, 0.3, PI - 0.3, 8, VectorDraw.OUTLINE, 3.0, true)
			n.draw_arc(Vector2(25, -10), 4.0, 0.4, PI - 0.4, 6, VectorDraw.OUTLINE, 2.0, true)
		_:
			var fierce := face == Face.FIERCE
			_paint_eye(n, Vector2(31, -29), 1.0, fierce)
			_paint_eye(n, Vector2(9, -29), 0.8, fierce)
			if fierce:
				n.draw_colored_polygon(PackedVector2Array([Vector2(20, -11), Vector2(31, -11), Vector2(27, -4), Vector2(22, -5)]), Color(0.45, 0.12, 0.12))
				n.draw_polyline(PackedVector2Array([Vector2(20, -11), Vector2(31, -11), Vector2(27, -4), Vector2(22, -5), Vector2(20, -11)]), VectorDraw.OUTLINE, 2.0, true)
			else:
				n.draw_arc(Vector2(25, -12), 5.0, 0.5, PI - 0.6, 8, VectorDraw.OUTLINE, 2.2, true)


func _paint_eye(n: Node2D, c: Vector2, s: float, fierce: bool) -> void:
	var white := VectorDraw.ellipse(c, Vector2(7.5, 10.5) * s, 16)
	n.draw_colored_polygon(white, Color.WHITE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(1.5, 1.5) * s, Vector2(6.0, 8.5) * s, 16), EYE)
	n.draw_colored_polygon(VectorDraw.ellipse(c + Vector2(2.0, 3.0) * s, Vector2(3.2, 4.8) * s, 12), EYE.darkened(0.55))
	n.draw_circle(c + Vector2(-0.5, -3.0) * s, 2.6 * s, Color.WHITE)
	n.draw_circle(c + Vector2(3.5, 4.5) * s, 1.3 * s, Color(1, 1, 1, 0.8))
	n.draw_polyline(white + PackedVector2Array([white[0]]), VectorDraw.OUTLINE, 2.0, true)
	# Palpebra de cima grossa e sobrancelha (inclinada se bravo).
	n.draw_arc(c, 10.5 * s, PI + 0.35, TAU - 0.2, 10, VectorDraw.OUTLINE, 3.5 * s, true)
	var tilt := 5.0 if fierce else -1.0
	n.draw_line(c + Vector2(-8, -16 - tilt * 0.5) * s, c + Vector2(8, -15 + tilt) * s, HAIR_SHADE, 4.0 * s, true)


func _paint_squint(n: Node2D, c: Vector2, w: float) -> void:
	n.draw_polyline(PackedVector2Array([c + Vector2(-w, -5), c + Vector2(w * 0.6, 0), c + Vector2(-w, 5)]), VectorDraw.OUTLINE, 3.0, true)


func _paint_band(n: Node2D) -> void:
	var band := VectorDraw.smooth(PackedVector2Array([
		Vector2(-30, -48), Vector2(4, -60), Vector2(44, -56), Vector2(45, -46), Vector2(6, -49), Vector2(-28, -38)]), 2)
	VectorDraw.draw_shape(n, band, BAND, BAND_SHADE, 3.0, Color(0.7, 0.82, 1.0), 4.0)


func _paint_hair_back(n: Node2D) -> void:
	VectorDraw.draw_shape(n, _lagged(_hair_back, 1.3), HAIR_SHADE, Color.TRANSPARENT, 3.0)


func _paint_hair_front(n: Node2D) -> void:
	for spike in _hair_front:
		VectorDraw.draw_shape(n, _lagged(spike, 1.0), HAIR, HAIR_SHADE, 3.0, HAIR_LIGHT, 5.0)


## Pontas do cabelo seguem a mola: quanto mais longe do centro, mais atrasam.
func _lagged(pts: PackedVector2Array, amount: float) -> PackedVector2Array:
	if hair_lag == Vector2.ZERO:
		return pts
	var out := PackedVector2Array()
	out.resize(pts.size())
	for i in pts.size():
		var d := (pts[i] - HEAD_CENTER).length() / 60.0
		out[i] = pts[i] + hair_lag * clampf(d * d, 0.0, 1.6) * amount
	return out


# --- Cabelo gerado -----------------------------------------------------------

func _build_hair() -> void:
	_hair_back = _spiky_arc(HEAD_CENTER + Vector2(-6, 2), 42.0, 60.0, 140.0, 390.0, 6, 0.0)
	# Topo e franja: mechas grandes que caem para a frente.
	var tufts: Array = [
		[Vector2(-6, -62), 228.0, 40.0, 22.0],
		[Vector2(12, -68), 245.0, 40.0, 22.0],
		[Vector2(30, -64), 268.0, 32.0, 20.0],
		[Vector2(-24, -46), 200.0, 34.0, 18.0],
		[Vector2(-28, -28), 165.0, 24.0, 15.0],
		[Vector2(44, -48), 40.0, 24.0, 15.0],
		[Vector2(34, -56), 80.0, 28.0, 16.0],
		[Vector2(18, -58), 105.0, 24.0, 15.0],
		[Vector2(2, -56), 125.0, 20.0, 14.0],
	]
	_hair_front.clear()
	var cap := VectorDraw.smooth(PackedVector2Array([
		Vector2(-30, -40), Vector2(-20, -66), Vector2(10, -78), Vector2(38, -68), Vector2(48, -46),
		Vector2(30, -50), Vector2(8, -52), Vector2(-14, -44), Vector2(-24, -30)]), 2)
	_hair_front.append(cap)
	for t: Array in tufts:
		_hair_front.append(_tuft(t[0], t[1], t[2], t[3]))


## Mecha pontuda: base larga em [param base], apontando para [param angle_deg].
func _tuft(base: Vector2, angle_deg: float, length: float, width: float) -> PackedVector2Array:
	var dir := Vector2.from_angle(deg_to_rad(angle_deg))
	var side := dir.orthogonal()
	var tip := base + dir * length + side * length * 0.25
	return PackedVector2Array([
		base - side * width * 0.5, base + dir * length * 0.45 - side * width * 0.35, tip,
		base + dir * length * 0.55 + side * width * 0.25, base + side * width * 0.5])


func _spiky_arc(center: Vector2, r_in: float, r_out: float, from_deg: float, to_deg: float, spikes: int, jitter: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var steps := spikes * 2
	for i in steps + 1:
		var a := deg_to_rad(lerpf(from_deg, to_deg, float(i) / float(steps)))
		var r := r_out if i % 2 == 1 else r_in
		pts.append(center + Vector2.from_angle(a + jitter) * r)
	pts.append(center + Vector2(10, 18))
	pts.append(center + Vector2(-20, 22))
	return pts


# --- Espada ------------------------------------------------------------------

## Espada desenhada ao longo de +y a partir da mao (cabo na mao).
func paint_sword(n: Node2D) -> void:
	var blade := PackedVector2Array([
		Vector2(-5, 12), Vector2(5, 12), Vector2(5.5, SWORD_LENGTH - 10), Vector2(0, SWORD_LENGTH), Vector2(-5.5, SWORD_LENGTH - 10)])
	VectorDraw.draw_shape(n, blade, BLADE, Color.TRANSPARENT, 2.5)
	n.draw_colored_polygon(PackedVector2Array([Vector2(0, 12), Vector2(5, 12), Vector2(5.5, SWORD_LENGTH - 10), Vector2(0, SWORD_LENGTH)]), BLADE_SHADE)
	n.draw_line(Vector2(-2, 16), Vector2(-2, SWORD_LENGTH - 14), Color(1, 1, 1, 0.9), 1.6, true)
	var guard := Rect2(Vector2(-11, 8), Vector2(22, 6))
	n.draw_rect(guard.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(guard, GOLD)
	var grip := Rect2(Vector2(-3.5, -10), Vector2(7, 18))
	n.draw_rect(grip.grow(2.0), VectorDraw.OUTLINE)
	n.draw_rect(grip, GRIP)
	n.draw_circle(Vector2(0, -12), 5.0, VectorDraw.OUTLINE)
	n.draw_circle(Vector2(0, -12), 3.2, GOLD)
