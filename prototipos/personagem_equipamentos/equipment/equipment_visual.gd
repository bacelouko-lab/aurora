## Base do desenho de um equipamento. Uma peca pode ocupar varias camadas
## (ex.: mochila atras do corpo e alcas na frente do tronco).
class_name EquipmentVisual
extends RefCounted

var params: Dictionary = {}


func setup(p_params: Dictionary) -> void:
	params = p_params


## Camadas do CharacterRig em que esta peca desenha.
func layers() -> Array[StringName]:
	return []


## Camadas mostradas no icone (tira as que so fazem sentido no corpo).
func icon_layers() -> Array[StringName]:
	return layers()


## Desenha a peca. A origem e o ponto de encaixe do slot.
func paint(_ci: CanvasItem, _layer: StringName) -> void:
	pass


## Movimento proprio (tecido, penas, fogo).
func tick(_delta: float, _motion: RigMotion, _joints: RigJoints) -> void:
	pass


## true = desenha no espaco do personagem inteiro (pecas que se deformam).
func uses_rig_space() -> bool:
	return false


func color(key: String, fallback: Color) -> Color:
	return params.get(key, fallback)
