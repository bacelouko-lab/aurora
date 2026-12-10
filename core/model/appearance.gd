## Aparencia 3D derivada do equipamento: so IDs, nada de cena.
## E o que o save e o online transmitem; a apresentacao monta o visual a partir disso.
class_name Appearance
extends RefCounted

const VISIBLE_SLOTS := {
	&"weapon": Equipment.Slot.WEAPON,
	&"head": Equipment.Slot.HEAD,
	&"back": Equipment.Slot.BACK,
}

## Encaixe -> ID do visual 3D (model.*). Encaixe vazio fica fora.
var models: Dictionary = {}
## Familia de arma equipada (vazio = sem arma).
var weapon_family: StringName = &""


## Monta a aparencia a partir do equipamento. [param lookup] recebe um ID e
## devolve a definicao (GameData) ou null.
static func from_equipment(equipment: Equipment, lookup: Callable) -> Appearance:
	var out := Appearance.new()
	for socket: StringName in VISIBLE_SLOTS:
		var item := equipment.get_item(VISIBLE_SLOTS[socket] as Equipment.Slot)
		if item == null:
			continue
		var def := lookup.call(item.base_id) as ItemData
		if def == null or def.model_id == &"":
			continue
		var model := lookup.call(def.model_id) as ModelVisualData
		if model == null or model.socket != socket:
			continue
		out.models[socket] = def.model_id
		if socket == &"weapon":
			out.weapon_family = model.weapon_family
	return out


func to_dict() -> Dictionary:
	return {"models": models.duplicate(), "family": weapon_family}


static func from_dict(data: Dictionary) -> Appearance:
	var out := Appearance.new()
	var raw: Dictionary = data.get("models", {})
	for key: Variant in raw:
		out.models[StringName(str(key))] = StringName(str(raw[key]))
	out.weapon_family = StringName(str(data.get("family", "")))
	return out
