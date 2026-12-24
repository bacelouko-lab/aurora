## Fachada do personagem visual: esqueleto + animacao + equipamentos.
## E a unica classe que outro jogo precisa conhecer:
##   visual.animator.play(DollAnimator.State.RUN)
##   visual.equipment.equip(ItemDatabase.get_item(&"item.sword_short"))
##   visual.advance(delta, RigMotion.new(velocidade, no_chao))
class_name PaperDoll
extends Node2D

## Itens vestidos ao nascer.
@export var starting_items: Array[StringName] = []
## Liga quando ninguem de fora chama advance() (ex.: previa do inventario).
@export var self_driven := false

var animator := DollAnimator.new()
var facing := 1.0
var _turn := 1.0

@onready var rig: CharacterRig = $Turn/Rig
@onready var equipment: EquipmentManager = $Equipment
@onready var _turner: Node2D = $Turn


func _ready() -> void:
	equipment.bind(rig)
	for id: StringName in starting_items:
		equipment.equip(ItemDatabase.get_item(id))
	advance(0.0, RigMotion.new())


func _process(delta: float) -> void:
	if self_driven:
		advance(delta, RigMotion.new())


## [param motion] em unidades do rig, com x positivo = para onde ele olha.
func advance(delta: float, motion: RigMotion) -> void:
	_turn = move_toward(_turn, facing, delta * 16.0)
	# Pula a faixa em que o desenho ficaria achatado demais.
	_turner.scale.x = _turn if absf(_turn) > 0.35 else 0.35 * signf(facing)
	rig.apply_pose(animator.advance(delta, motion))
	rig.expression = animator.expression()
	rig.update_secondary(delta, motion)
	equipment.tick(delta, motion)


## Copia a aparencia do quadro atual de outro boneco (silhuetas de rastro).
func mirror(other: PaperDoll) -> void:
	facing = other.facing
	_turn = other._turn
	_turner.scale = other._turner.scale
	equipment.copy_from(other.equipment)
	rig.apply_pose(other.animator.pose)
	equipment.refresh()


## Base e ponta da lamina em coordenadas globais (rastro e faiscas).
func blade_segment() -> PackedVector2Array:
	var weapon := equipment.get_equipped(EquipmentItem.Slot.WEAPON)
	var reach := weapon.reach if weapon else 24.0
	var xf := rig.global_transform * rig.joints.weapon_socket
	return PackedVector2Array([xf * Vector2(16, 0), xf * Vector2(reach, 0)])
