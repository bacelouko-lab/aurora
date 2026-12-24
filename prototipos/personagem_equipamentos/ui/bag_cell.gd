## Um espaco da bolsa ou do corpo: mostra o item, aceita clique e arrasto.
class_name BagCell
extends Control

signal clicked(cell: BagCell)
signal hovered(cell: BagCell)
signal dropped(from: BagCell, to: BagCell)

## Posicao na bolsa; -1 quando e um espaco do corpo.
var index := -1
var slot := EquipmentItem.Slot.WEAPON
var icon := ItemIcon.new()
var _pressed := false
var _over := false


func setup(p_index: int, p_slot: EquipmentItem.Slot, p_size: Vector2) -> BagCell:
	index = p_index
	slot = p_slot
	size = p_size
	icon.position = Vector2(6, 6)
	icon.size = p_size - Vector2(12, 12)
	icon.zoom = 1.16
	icon.show_empty = false
	add_child(icon)
	mouse_entered.connect(func() -> void:
		_over = true
		hovered.emit(self)
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_over = false
		queue_redraw())
	return self


func is_body() -> bool:
	return index < 0


func show_item(item: EquipmentItem) -> void:
	if icon.item != item:
		icon.item = item
	queue_redraw()


func _draw() -> void:
	var item := icon.item
	var fill := UiStyle.PAPER_DARK
	if item:
		fill = UiStyle.PAPER.lerp(item.rarity_color(), 0.0 if item.rarity == EquipmentItem.Rarity.COMMON else 0.38)
	if _over:
		fill = fill.lightened(0.35)
	UiStyle.frame(self, Rect2(Vector2.ZERO, size), fill, is_body() or _over)


func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button == null or button.button_index != MOUSE_BUTTON_LEFT:
		return
	if button.pressed:
		_pressed = true
	elif _pressed:
		_pressed = false
		if Rect2(Vector2.ZERO, size).has_point(button.position):
			clicked.emit(self)


func _get_drag_data(_at: Vector2) -> Variant:
	if icon.item == null:
		return null
	_pressed = false
	var holder := Control.new()
	var ghost := ItemIcon.new()
	ghost.size = size
	ghost.position = -size * 0.5
	ghost.item = icon.item
	holder.add_child(ghost)
	set_drag_preview(holder)
	return self


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	var from := data as BagCell
	if from == null or from == self:
		return false
	return from.icon.item.slot == slot if is_body() else true


func _drop_data(_at: Vector2, data: Variant) -> void:
	dropped.emit(data as BagCell, self)
