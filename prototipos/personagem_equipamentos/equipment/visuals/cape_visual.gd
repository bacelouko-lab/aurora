## Capa simulada como uma corrente de pontos (Verlet) presa nos ombros.
## Trabalha no espaco do personagem: o vento vem da velocidade dele, entao ela
## abre na corrida, sobe na queda e nunca atravessa para a frente do corpo.
class_name CapeVisual
extends EquipmentVisual

const POINTS := 9
const STEP := 1.0 / 120.0
const SEGMENT := 12.0
const GRAVITY := 1250.0
const DRAG := 5.2

var _pos := PackedVector2Array()
var _old := PackedVector2Array()
var _time := 0.0
var _accumulator := 0.0
var _clasp: InkArt
var _torso := Transform2D.IDENTITY


func layers() -> Array[StringName]:
	return [&"GearBack", &"GearTorso"]


func uses_rig_space() -> bool:
	return true


func tick(delta: float, motion: RigMotion, joints: RigJoints) -> void:
	_torso = joints.torso
	var anchor := _torso * Vector2(-9, -42)
	if _pos.is_empty():
		for i: int in POINTS:
			_pos.append(anchor + Vector2(-2.2 * i, SEGMENT * i * 0.95))
		_old = _pos.duplicate()
		for _i: int in 40:
			_simulate(anchor, Vector2.ZERO)
	_accumulator = minf(_accumulator + delta, 0.05)
	while _accumulator >= STEP:
		_accumulator -= STEP
		_time += STEP
		_simulate(anchor, -motion.velocity)
	_pos[0] = anchor


func _simulate(anchor: Vector2, wind: Vector2) -> void:
	var strength := clampf(wind.length() / 400.0, 0.0, 1.4)
	for i: int in range(1, POINTS):
		var v := ((_pos[i] - _old[i]) / STEP).limit_length(900.0)
		var u := float(i) / (POINTS - 1)
		var gust := Vector2(-34.0 + sin(_time * 2.1 - u * 2.0) * 26.0, 0.0)
		gust.y += sin(_time * 15.0 - u * 6.0) * 95.0 * strength
		var acc := Vector2(0, GRAVITY) + (wind + gust - v) * DRAG
		_old[i] = _pos[i]
		_pos[i] += v * STEP * 0.975 + acc * STEP * STEP
	for _k: int in 6:
		_pos[0] = anchor
		for i: int in range(1, POINTS):
			var d := _pos[i] - _pos[i - 1]
			# O tecido nao estica nem embola: cada trecho mantem o tamanho.
			var fix := d - d.normalized() * clampf(d.length(), SEGMENT * 0.9, SEGMENT)
			_pos[i] -= fix if i == 1 else fix * 0.6
			if i > 1:
				_pos[i - 1] += fix * 0.4
			if i > 1:
				# Rigidez: evita dobras bruscas entre um trecho e o seguinte.
				var straight := (_pos[i - 1] - _pos[i - 2]).normalized() * SEGMENT
				# Move tambem a posicao antiga, senao a correcao vira velocidade.
				var bend := (_pos[i - 1] + straight - _pos[i]) * 0.05
				_pos[i] += bend
				_old[i] += bend
			_pos[i] = _keep_behind(_pos[i], i)


## O tecido fica sempre atras das costas e acima do chao.
func _keep_behind(p: Vector2, i: int) -> Vector2:
	var limit := _torso.origin.x - 8.0 - i * 1.0 if p.y > _torso.origin.y else (_torso * Vector2(-9, _torso.affine_inverse().basis_xform(p - _torso.origin).y)).x
	return Vector2(minf(p.x, limit), minf(p.y, -5.0))


func paint(ci: CanvasItem, layer: StringName) -> void:
	var cloth := color("cloth", Color("d8353a"))
	if layer == &"GearTorso":
		if _clasp == null:
			_clasp = InkArt.new()
			_collar(_clasp, cloth)
			_clasp.bake()
		_clasp.draw(ci, _torso)
		return
	var art := InkArt.new()
	if _pos.size() < POINTS:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i: int in POINTS:
		var u := float(i) / (POINTS - 1)
		var dir := (_pos[mini(i + 1, POINTS - 1)] - _pos[maxi(i - 1, 0)]).normalized()
		var n := dir.orthogonal()
		var half := lerpf(9.0, 29.0, pow(u, 0.8))
		left.append(_pos[i] - n * half)
		right.append(_pos[i] + n * half * 0.9)
	_cloth(art, left, right, cloth)
	art.draw(ci)


func _cloth(art: InkArt, left: PackedVector2Array, right: PackedVector2Array, cloth: Color) -> void:
	var last := POINTS - 1
	var dir := (_pos[last] - _pos[last - 1]).normalized()
	var ragged: bool = params.get("ragged", false)
	var sheet := left.duplicate()
	for k: int in range(1, 4):
		var t := k / 4.0
		var tooth := 7.0 if k != 2 else 1.0
		if ragged:
			tooth = 5.0 if k == 2 else -9.0
			sheet.append(left[last].lerp(right[last], t - 0.14) + dir * (13.0 if k != 2 else 9.0))
		sheet.append(left[last].lerp(right[last], t) + dir * tooth)
	var back := right.duplicate()
	back.reverse()
	sheet.append_array(back)
	# Limpa dobras antes de desenhar.
	var clean := Geometry2D.offset_polygon(InkArt.wound(sheet), 0.4, Geometry2D.JOIN_ROUND)
	for poly: PackedVector2Array in clean:
		if Geometry2D.is_polygon_clockwise(poly):
			continue
		art.shape(poly, cloth, cloth.darkened(0.28), Vector2(6, -5))
		art.inside(poly, _fold(left, right, 0.30, 0.42), cloth.darkened(0.28))
		art.inside(poly, _fold(left, right, 0.62, 0.70), cloth.darkened(0.28))
		art.inside(poly, _fold(left, right, 0.10, 0.17), cloth.lightened(0.16))
		var hem := PackedVector2Array([left[last] - dir * 5.0, right[last] - dir * 5.0, right[last] + dir * 14.0, left[last] + dir * 14.0])
		if ragged:
			_patch(art, left, right, cloth)
		else:
			art.inside(poly, hem, color("hem", Color("ffcf56")))


## Remendo costurado da capa rasgada.
func _patch(art: InkArt, left: PackedVector2Array, right: PackedVector2Array, cloth: Color) -> void:
	var corners := PackedVector2Array([left[5].lerp(right[5], 0.12), left[5].lerp(right[5], 0.4), left[6].lerp(right[6], 0.42), left[6].lerp(right[6], 0.14)])
	if not Geometry2D.triangulate_polygon(corners).is_empty():
		art.shape(corners, cloth.lightened(0.25), Color.TRANSPARENT, Vector2.ZERO, 1.4)


func _fold(left: PackedVector2Array, right: PackedVector2Array, a: float, b: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in range(2, POINTS):
		var u := float(i - 2) / (POINTS - 3)
		pts.append(left[i].lerp(right[i], lerpf((a + b) * 0.5, a, u)))
	for i: int in range(POINTS - 1, 2, -1):
		var u := float(i - 2) / (POINTS - 3)
		pts.append(left[i].lerp(right[i], lerpf((a + b) * 0.5, b, u)))
	return pts


func _collar(art: InkArt, cloth: Color) -> void:
	art.shape(Ink.path("M -17 -46 C -8 -54 8 -54 15 -47 C 17 -42 15 -38 11 -37 C 2 -42 -8 -40 -16 -34 C -20 -37 -20 -43 -17 -46 Z"),
			cloth, cloth.darkened(0.28), Vector2(3, -5))
	art.shape(Ink.ellipse(Vector2(11, -41), Vector2(4.4, 4.4), 14), color("hem", Color("ffcf56")), Color("d08e27"), Vector2(1, -2), 2.0)
