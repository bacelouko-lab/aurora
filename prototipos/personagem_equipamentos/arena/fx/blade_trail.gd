## Rastro da arma: guarda por onde a lamina passou e desenha uma meia-lua que
## afina. Interpola em arco entre os quadros para nunca ficar quadrado.
class_name BladeTrail
extends Node2D

const LIFE := 0.13
const SUBDIVISIONS := 14

var hero: Hero
var _samples: Array[Dictionary] = []


func _ready() -> void:
	z_index = 15


func _physics_process(delta: float) -> void:
	if hero == null:
		return
	if not hero.is_frozen():
		for s: Dictionary in _samples:
			s["age"] += delta
	_samples = _samples.filter(func(s: Dictionary) -> bool: return s["age"] < LIFE)
	if _is_cutting():
		_record()
	elif not _samples.is_empty() and not hero.is_attacking():
		_samples.clear()
	queue_redraw()


func _is_cutting() -> bool:
	if not hero.is_attacking():
		return false
	var time := hero.visual.animator.attack_time()
	var move := hero.visual.animator.attack
	return move.trail and time >= move.hit_start - 0.06 and time <= move.hit_end + 0.05


func _record() -> void:
	var blade := hero.visual.blade_segment()
	var angle := (blade[1] - blade[0]).angle()
	var hand := blade[0]
	var length := blade[0].distance_to(blade[1])
	if not _samples.is_empty():
		var last := _samples[-1]
		var last_angle: float = last["angle"]
		if is_equal_approx(angle, last_angle):
			return
		var last_hand: Vector2 = last["hand"]
		for i: int in range(1, SUBDIVISIONS):
			var t := float(i) / SUBDIVISIONS
			_samples.append({"hand": last_hand.lerp(hand, t), "angle": lerp_angle(last_angle, angle, t), "length": length, "age": lerpf(last["age"], 0.0, t)})
	_samples.append({"hand": hand, "angle": angle, "length": length, "age": 0.0})


func _draw() -> void:
	if _samples.size() < 3:
		return
	var weapon := hero.visual.equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	var tone := weapon.trail_color if weapon else Color.WHITE
	var core := weapon.trail_core if weapon else Color.WHITE
	var skill := hero.current_skill()
	if skill:
		tone = skill.glow
	_ribbon(0.12 if skill else 0.30, 1.06, Color(tone, 0.62))
	_ribbon(0.62, 1.03, Color(tone.lerp(core, 0.55), 0.85))
	_ribbon(0.86, 1.0, Color(core, 0.98))


## Faixa entre duas fracoes do comprimento, afinando para o lado antigo.
func _ribbon(inner: float, outer: float, tone: Color) -> void:
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i: int in _samples.size():
		var s := _samples[i]
		var fresh: float = 1.0 - s["age"] / LIFE
		var dir := Vector2.from_angle(s["angle"])
		var hand := _smooth_hand(i)
		var length: float = s["length"]
		points.append(hand + dir * length * lerpf(outer, inner, sqrt(fresh)))
		points.append(hand + dir * length * outer)
		var c := Color(tone, tone.a * smoothstep(0.0, 0.45, fresh))
		colors.append_array([c, c])
		if i > 0:
			var k := i * 2
			indices.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)


## Media movel da posicao da mao; perto das pontas a janela encolhe, entao o
## rastro continua colado na lamina.
func _smooth_hand(index: int) -> Vector2:
	var radius := mini(mini(index, _samples.size() - 1 - index), SUBDIVISIONS)
	var sum := Vector2.ZERO
	for k: int in range(index - radius, index + radius + 1):
		var hand: Vector2 = _samples[k]["hand"]
		sum += hand
	return sum / float(radius * 2 + 1)
