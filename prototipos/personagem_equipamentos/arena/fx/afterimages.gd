## Silhuetas translucidas deixadas pelo dash e pela Investida. Tres bonecos
## reaproveitados copiam a pose e os equipamentos do instante.
class_name Afterimages
extends Node2D

const COUNT := 3
const EVERY := 0.05
const LIFE := 0.2

var hero: Hero
var _groups: Array[CanvasGroup] = []
var _dolls: Array[PaperDoll] = []
var _ages: Array[float] = []
var _wait := 0.0
var _next := 0


func _ready() -> void:
	z_index = 4
	for i: int in COUNT:
		var group := CanvasGroup.new()
		group.visible = false
		var doll: PaperDoll = preload("res://character/paper_doll.tscn").instantiate()
		group.add_child(doll)
		add_child(group)
		_groups.append(group)
		_dolls.append(doll)
		_ages.append(LIFE)


func _physics_process(delta: float) -> void:
	for i: int in COUNT:
		_ages[i] += delta
		_groups[i].visible = _ages[i] < LIFE
		_groups[i].self_modulate.a = 0.5 * (1.0 - _ages[i] / LIFE)
	_wait -= delta
	if hero and _wait <= 0.0 and not hero.is_frozen() and (hero.is_dashing() or hero.is_charging()):
		_wait = EVERY
		_stamp()


func _stamp() -> void:
	var doll := _dolls[_next]
	doll.global_position = hero.global_position
	doll.scale = hero.visual.scale
	doll.mirror(hero.visual)
	doll.rig.set_flash(1.0, Color("ffe89a") if hero.is_charging() else Color("d8f1ff"))
	_groups[_next].visible = true
	_ages[_next] = 0.0
	_next = (_next + 1) % COUNT
