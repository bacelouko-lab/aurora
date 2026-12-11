## Rastro da espada: guarda pares (cabo, ponta) em coordenadas globais e
## desenha uma faixa em arco que some do mais velho para o mais novo,
## com nucleo branco e borda colorida (mistura aditiva).
class_name SlashTrail
extends Node2D

const LIFETIME := 0.16
const MAX_SAMPLES := 64
## Fracao da lamina coberta pelo rastro (a partir da ponta).
const WIDTH_FRACTION := 0.7

var color := Color(0.75, 0.9, 1.0)

var _bases: PackedVector2Array = []
var _tips: PackedVector2Array = []
var _ages: PackedFloat32Array = []
var _frozen := false


func _init() -> void:
	z_as_relative = false
	z_index = 40
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat


func begin(p_color: Color) -> void:
	color = p_color


func add_sample(base: Vector2, tip: Vector2) -> void:
	_bases.append(base)
	_tips.append(tip)
	_ages.append(0.0)
	if _tips.size() > MAX_SAMPLES:
		_bases.remove_at(0)
		_tips.remove_at(0)
		_ages.remove_at(0)


## No hit-stop o rastro para de envelhecer (fica estampado na tela).
func hold() -> void:
	_frozen = true


func sample_count() -> int:
	return _tips.size()


func _process(delta: float) -> void:
	if not _frozen:
		for i in _ages.size():
			_ages[i] += delta
		while not _ages.is_empty() and _ages[0] > LIFETIME:
			_bases.remove_at(0)
			_tips.remove_at(0)
			_ages.remove_at(0)
	_frozen = false
	queue_redraw()


func _draw() -> void:
	var n := _tips.size()
	if n < 2:
		return
	var inner := PackedVector2Array()
	var outer := PackedVector2Array()
	var alpha := PackedFloat32Array()
	for i in n:
		var life := 1.0 - clampf(_ages[i] / LIFETIME, 0.0, 1.0)
		var along := float(i) / float(n - 1)
		var k := life * along
		alpha.append(k)
		outer.append(_tips[i])
		inner.append(_tips[i].lerp(_bases[i], WIDTH_FRACTION * (0.35 + 0.65 * k)))
	for i in n - 1:
		if outer[i].distance_squared_to(outer[i + 1]) < 0.25:
			continue
		var quad := PackedVector2Array([outer[i], outer[i + 1], inner[i + 1], inner[i]])
		var c0 := Color(color, alpha[i] * 0.85)
		var c1 := Color(color, alpha[i + 1] * 0.85)
		var e0 := Color(color, 0.0)
		if not VectorDraw.is_drawable(quad):
			continue
		draw_polygon(quad, PackedColorArray([c0, c1, e0, e0]))
		# Nucleo branco perto da ponta.
		var core := PackedVector2Array([outer[i], outer[i + 1], outer[i + 1].lerp(inner[i + 1], 0.35), outer[i].lerp(inner[i], 0.35)])
		var w0 := Color(1, 1, 1, alpha[i])
		var w1 := Color(1, 1, 1, alpha[i + 1])
		if VectorDraw.is_drawable(core):
			draw_polygon(core, PackedColorArray([w0, w1, Color(1, 1, 1, 0), Color(1, 1, 1, 0)]))
	draw_polyline_colors(outer, _edge_colors(alpha), 3.0, true)


func _edge_colors(alpha: PackedFloat32Array) -> PackedColorArray:
	var out := PackedColorArray()
	for a in alpha:
		out.append(Color(1, 1, 1, a))
	return out
