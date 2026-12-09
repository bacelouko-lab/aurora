## Retrato redondo do HUD: um CharacterVisual parado num SubViewport, com a
## camera no rosto. Acompanha corpo, cabelo, cor e Topo do personagem salvo.
class_name HudPortrait
extends Control

const VIEW_SIZE := Vector2i(256, 256)

var _viewport := SubViewport.new()
var _visual := CharacterVisual.new()
var _image := TextureRect.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport.size = VIEW_SIZE
	_viewport.transparent_bg = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_viewport)
	_viewport.add_child(_visual)
	var cam := Camera2D.new()
	cam.position = Vector2(4, -160)
	cam.zoom = Vector2(1.6, 1.6)
	_viewport.add_child(cam)
	_image.texture = _viewport.get_texture()
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://presentation/ui/circle_mask.gdshader")
	_image.material = mat
	add_child(_image)
	GameState.character_changed.connect(_refresh)
	GameState.character_loaded.connect(_refresh)
	_refresh.call_deferred()


func _refresh() -> void:
	if GameState.has_character():
		_visual.apply_character(GameState.character)
