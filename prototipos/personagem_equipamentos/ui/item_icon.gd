## Icone de um item: usa o mesmo desenho que o personagem veste.
class_name ItemIcon
extends Control

var item: EquipmentItem:
	set(value):
		item = value
		_visual = null
		if item:
			_visual = item.create_visual()
			var joints := RigJoints.solve(DollPose.new())
			for _i: int in 30:
				_visual.tick(0.016, RigMotion.new(Vector2(60, 0) if item.slot == EquipmentItem.Slot.BACK else Vector2.ZERO), joints)
		queue_redraw()

var zoom := 1.0
var show_empty := true
var _visual: EquipmentVisual


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	for child: Node in get_children():
		child.queue_free()
	if _visual == null:
		if not show_empty:
			return
		draw_line(size * 0.5 + Vector2(-9, -9), size * 0.5 + Vector2(9, 9), Color("a9a2b4"), 4.0)
		draw_line(size * 0.5 + Vector2(9, -9), size * 0.5 + Vector2(-9, 9), Color("a9a2b4"), 4.0)
		return
	var visual := _visual
	# As pecas definem a propria transformacao, entao cada camada e um filho.
	for layer_name: StringName in CharacterRig.LAYERS:
		if layer_name in _visual.icon_layers():
			var node := RigLayer.new().setup(String(layer_name), func(ci: CanvasItem) -> void: visual.paint(ci, layer_name))
			var s := item.icon_scale * zoom
			node.transform = Transform2D(deg_to_rad(item.icon_rotation_degrees), Vector2(s, s), 0.0, size * 0.5) * Transform2D(0.0, -item.icon_center)
			add_child(node)
