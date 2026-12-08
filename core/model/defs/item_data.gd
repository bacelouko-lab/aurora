## Definicao de um item base. O item que cai no jogo e um ItemInstance (M2),
## que aponta para esta definicao pelo ID e guarda os afixos rolados.
class_name ItemData
extends GameData

enum Slot { WEAPON, HEAD, BACK, ARMOR, BOOTS, GLOVES, RING, NECKLACE, CONSUMABLE }

@export var slot: Slot = Slot.WEAPON
@export_range(1, 99) var level: int = 1
## Classes que podem usar (vazio = todas).
@export var allowed_classes: Array[StringName] = []
## ID do visual para slots visiveis (Arma, Topo, Costa).
@export var visual_id: StringName = &""
@export var buy_price: int = 0


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("item."):
		errors.append("id de item deve comecar com 'item.'")
	if buy_price < 0:
		errors.append("buy_price negativo")
	return errors


func is_visible_slot() -> bool:
	return slot in [Slot.WEAPON, Slot.HEAD, Slot.BACK]
