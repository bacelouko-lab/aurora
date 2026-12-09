## Efeito de uma tira de quadros (arte de efeitos do Art Bible): toca uma vez
## e some. O ultimo quadro e trocado por esmaecer (recomendacao da arte).
class_name SpriteEffect
extends Sprite2D

const DIR := "res://art/vfx/"
const ART_SCALE := 0.5

var _fps: float = 24.0
var _time := 0.0
var _frames_used: int = 1


## Cria o efeito [param name] com [param frames] quadros em [param pos] (global).
static func spawn(parent: Node, name: String, frames: int, pos: Vector2, flip: bool = false,
		scale_mult: float = 1.0, fps: float = 24.0) -> SpriteEffect:
	var e := SpriteEffect.new()
	e.texture = load(DIR + name + ".png") as Texture2D
	e.hframes = frames
	e._frames_used = maxi(1, frames - 1)
	e._fps = fps
	e.flip_h = flip
	e.scale = Vector2.ONE * ART_SCALE * scale_mult
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	e.z_index = 40
	parent.add_child(e)
	e.global_position = pos
	return e


func _process(delta: float) -> void:
	_time += delta
	var f := _time * _fps
	if f >= _frames_used + 1.0:
		queue_free()
		return
	frame = mini(int(f), _frames_used - 1)
	# Esmaece durante o "quadro" final, em vez de mostrar o ultimo desenho.
	modulate.a = clampf(_frames_used + 1.0 - f, 0.0, 1.0) if f > _frames_used else 1.0
