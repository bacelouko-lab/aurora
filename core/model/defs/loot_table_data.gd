## Tabela de drop de um monstro: ouro e itens com chance individual.
class_name LootTableData
extends GameData

@export var gold_chance: float = 0.7
@export var gold_min: int = 3
@export var gold_max: int = 8
## IDs de itens que podem cair (mesmo indice de [member chances]).
@export var item_ids: Array[StringName] = []
@export var chances: PackedFloat32Array = PackedFloat32Array()
## Maximo de itens por morte.
@export var max_items: int = 2


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("loot."):
		errors.append("id de tabela deve comecar com 'loot.'")
	if item_ids.size() != chances.size():
		errors.append("item_ids e chances com tamanhos diferentes")
	if gold_min > gold_max:
		errors.append("gold_min maior que gold_max")
	return errors
