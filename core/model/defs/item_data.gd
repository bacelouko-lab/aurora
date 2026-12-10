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
## ID do visual 3D (model.*) para slots visiveis. Vazio = item sem visual 3D.
@export var model_id: StringName = &""
@export var buy_price: int = 0
## Atributos base do item: chave (primaria ou derivada) -> valor.
## Ex.: {"attack": 8} numa arma, {"defense": 4, "max_hp": 10} numa armadura.
@export var base_stats: Dictionary = {}
@export_group("Visual")
## Topo: quanto do cabelo o item esconde.
@export_enum("nenhum", "parcial", "total") var hides_hair: int = 0
@export_group("Consumivel")
@export var heal_hp_ratio: float = 0.0
@export var heal_mp_ratio: float = 0.0
@export var max_stack: int = 1


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("item."):
		errors.append("id de item deve comecar com 'item.'")
	if buy_price < 0:
		errors.append("buy_price negativo")
	for key: Variant in base_stats:
		var k := StringName(str(key))
		if not k in Stats.KEYS and not k in DerivedStats.KEYS:
			errors.append("base_stats com chave desconhecida: %s" % key)
	if slot == Slot.CONSUMABLE and max_stack < 2:
		errors.append("consumivel deve empilhar (max_stack >= 2)")
	return errors


func is_consumable() -> bool:
	return slot == Slot.CONSUMABLE


func sell_price() -> int:
	return buy_price / 4


func is_visible_slot() -> bool:
	return slot in [Slot.WEAPON, Slot.HEAD, Slot.BACK]
