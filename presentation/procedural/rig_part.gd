## Osso de um boneco desenhado por codigo. Cada osso e um Node2D que gira;
## o desenho vem de uma funcao ([member painter]) chamada com este no, entao
## a forma acompanha a rotacao, a escala e o espelhamento do osso.
class_name RigPart
extends Node2D

## Recebe (no: RigPart). Vazio = osso invisivel (so articulacao).
var painter: Callable


func _init(p_name: String = "", p_painter: Callable = Callable(), z: int = 0) -> void:
	name = p_name
	painter = p_painter
	z_as_relative = false
	z_index = z
	use_parent_material = true


func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
