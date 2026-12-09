## Textos de item para a interface: nome com raridade e lista de atributos.
class_name ItemText
extends RefCounted


static func item_name(item: ItemInstance) -> String:
	var def := DataRegistry.get_data(item.base_id)
	var text: String = TranslationServer.translate(def.name_key) if def else String(item.base_id)
	if item.quantity > 1:
		text += " x%d" % item.quantity
	return text


static func stat_line(key: StringName, value: float) -> String:
	var label: String = TranslationServer.translate("STAT_" + String(key).to_upper()) if key in Stats.KEYS \
		else TranslationServer.translate("DSTAT_" + String(key).to_upper())
	if _is_percent(key):
		return "+%s%% %s" % [String.num(value * 100.0, 1), label]
	return "+%d %s" % [roundi(value), label]


static func _is_percent(key: StringName) -> bool:
	return key in [&"crit_chance", &"attack_speed", &"move_speed", &"flee", &"drop_bonus", &"cooldown_reduction", &"crit_multiplier", &"energy_gain"]


## Texto completo da dica: nome, raridade, nivel, atributos base e afixos.
static func tooltip(item: ItemInstance) -> String:
	var def := DataRegistry.get_item(item.base_id)
	var lines: PackedStringArray = [item_name(item)]
	if def == null:
		return lines[0]
	if def.is_consumable():
		if def.heal_hp_ratio > 0.0:
			lines.append("Recupera %d%% do HP" % roundi(def.heal_hp_ratio * 100))
		if def.heal_mp_ratio > 0.0:
			lines.append("Recupera %d%% do MP" % roundi(def.heal_mp_ratio * 100))
		return "\n".join(lines)
	lines.append("%s | %s | %s %d" % [TranslationServer.translate("RARITY_%d" % item.rarity),
		TranslationServer.translate("SLOT_%d" % mini(def.slot, 8)), TranslationServer.translate("UI_LEVEL"), def.level])
	for k: Variant in def.base_stats:
		lines.append(stat_line(StringName(str(k)), float(def.base_stats[k])))
	for a in item.affixes:
		var affix := DataRegistry.get_data(a["id"]) as AffixData
		if affix:
			lines.append("  " + stat_line(affix.stat, float(a["value"])))
	return "\n".join(lines)
