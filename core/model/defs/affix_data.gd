## Um atributo aleatorio que pode rolar em itens (GDD, secao 6).
## O valor escala com o nivel do item: [min, max] * nivel, com piso em [floor_min, floor_max].
class_name AffixData
extends GameData

## Atributo primario ("str"...) ou derivado ("attack", "max_hp"...).
@export var stat: StringName = &"str"
@export var allowed_slots: Array[ItemData.Slot] = []
@export var min_per_level: float = 0.3
@export var max_per_level: float = 0.6
@export var floor_min: float = 1.0
@export var floor_max: float = 2.0
@export var weight: float = 1.0
## Mostrar como porcentagem (0.05 -> 5%).
@export var percent: bool = false


func is_primary() -> bool:
	return stat in Stats.KEYS


func value_range(item_level: int) -> Vector2:
	return Vector2(maxf(floor_min, min_per_level * item_level), maxf(floor_max, max_per_level * item_level))


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("affix."):
		errors.append("id de afixo deve comecar com 'affix.'")
	if not is_primary() and not stat in DerivedStats.KEYS:
		errors.append("stat desconhecido: %s" % stat)
	if allowed_slots.is_empty():
		errors.append("allowed_slots vazio")
	return errors
