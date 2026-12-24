## Onda de proa da Investida: ponta de lanca branca e amarela na frente do
## heroi, com faixas de vento que escorrem para tras.
class_name ChargeWave
extends Node2D

var hero: Hero
var _power := 0.0
var _time := 0.0


func _ready() -> void:
	z_index = 16


func _physics_process(delta: float) -> void:
	if hero == null:
		return
	_time += delta
	_power = move_toward(_power, 1.0 if hero.is_charging() else 0.0, delta * (16.0 if hero.is_charging() else 8.0))
	queue_redraw()


func _draw() -> void:
	if _power <= 0.02:
		return
	var tone := hero.skills[1].glow
	var reach := (hero.visual.blade_segment()[1].x - hero.global_position.x) * hero.visual.facing + 30.0
	var art := InkArt.new()
	for band: Array in [[1.0, Color(tone, 0.5)], [0.72, Color(1, 0.96, 0.78, 0.75)], [0.42, Color(1, 1, 1, 0.95)]]:
		var s: float = band[0]
		var h := 58.0 * s * _power
		art.fill(Ink.path("M %f -56 C %f %f %f %f %f %f C %f %f %f %f %f -56 C %f %f %f %f %f %f C %f %f %f %f %f -56 Z" % [
			reach, reach - 14, -56 - h * 0.6, reach - 40, -56 - h, reach - 50 - 66 * s, -56 - h * 1.05,
			reach - 50, -56 - h * 0.7, reach - 28, -56 - h * 0.3, reach - 24,
			reach - 28, -56 + h * 0.3, reach - 50, -56 + h * 0.7, reach - 50 - 66 * s, -56 + h * 1.05,
			reach - 40, -56 + h, reach - 14, -56 + h * 0.6, reach]), band[1])
	for i: int in 5:
		var t := fposmod(_time * 5.0 + i * 0.23, 1.0)
		var y := -104.0 + i * 24.0
		var x := reach - 60.0 - t * 110.0
		art.fill(Ink.leaf(Vector2(x, y), Vector2(x - 60.0, y), 0.0, 3.2 * (1.0 - t) * _power), Color.WHITE if i % 2 else tone)
	art.draw(self, Transform2D(0.0, Vector2(hero.visual.facing, 1.0), 0.0, hero.global_position))
