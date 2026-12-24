## Camada de desenho do personagem. A ordem dos irmaos na cena e a ordem de
## desenho; cada camada so chama a funcao de desenho que recebeu.
class_name RigLayer
extends Node2D

var painter: Callable


func setup(p_name: String, p_painter: Callable = Callable()) -> RigLayer:
	name = p_name
	painter = p_painter
	use_parent_material = true
	return self


func _draw() -> void:
	if painter.is_valid():
		painter.call(self)
