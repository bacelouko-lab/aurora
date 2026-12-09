## Tudo que define um personagem salvo. Mesmo esquema do save offline e,
## no futuro, do banco de dados do servidor (Arquitetura, secao 7).
class_name CharacterData
extends RefCounted

var id: String = ""
var name: String = "Aprendiz"
var body: StringName = &"m"          # "m" ou "f"
var hair: int = 1                    # estilo 1 a 3
var hair_color: int = 0              # indice da paleta
var class_id: StringName = &"class.novice"
var level: int = 1
var exp: int = 0
## Pontos distribuidos pelo jogador (sem contar o valor inicial).
var allocated := Stats.new()
var unspent_stat_points: int = 0
var skill_levels: Dictionary = {}    # StringName -> int
var unspent_skill_points: int = 0
var loadout: Array[StringName] = [&"", &"", &"", &""]
var special: StringName = &""
var equipment := Equipment.new()
var inventory := Inventory.new(40)
var gold: int = 0
var unlocked_maps: Array[StringName] = [&"map.01"]
var position := {"map": "town.01", "area": "square", "portal": "spawn"}


static func create_new(p_name: String, p_body: StringName, p_hair: int, p_hair_color: int) -> CharacterData:
	var c := CharacterData.new()
	c.id = "c_%x" % (Time.get_unix_time_from_system() as int)
	c.name = p_name
	c.body = p_body
	c.hair = p_hair
	c.hair_color = p_hair_color
	return c


func skill_level(skill_id: StringName) -> int:
	return int(skill_levels.get(skill_id, 0))


func to_dict() -> Dictionary:
	var skills := {}
	for k: StringName in skill_levels:
		skills[String(k)] = skill_levels[k]
	var lo: Array = []
	for s in loadout:
		lo.append(String(s))
	var maps: Array = []
	for m in unlocked_maps:
		maps.append(String(m))
	return {
		"id": id, "name": name, "body": String(body), "hair": hair, "hair_color": hair_color,
		"class_id": String(class_id), "level": level, "exp": exp,
		"stat_points": allocated.to_dict(), "unspent_stat_points": unspent_stat_points,
		"skills": skills, "unspent_skill_points": unspent_skill_points,
		"loadout": lo, "special": String(special),
		"equipment": equipment.to_dict(), "inventory": inventory.to_array(), "gold": gold,
		"unlocked_maps": maps, "position": position.duplicate(),
	}


static func from_dict(d: Dictionary) -> CharacterData:
	var c := CharacterData.new()
	c.id = str(d.get("id", ""))
	c.name = str(d.get("name", "Aprendiz"))
	c.body = StringName(str(d.get("body", "m")))
	c.hair = int(d.get("hair", 1))
	c.hair_color = int(d.get("hair_color", 0))
	c.class_id = StringName(str(d.get("class_id", "class.novice")))
	c.level = int(d.get("level", 1))
	c.exp = int(d.get("exp", 0))
	c.allocated = Stats.from_dict(d.get("stat_points", {}))
	c.unspent_stat_points = int(d.get("unspent_stat_points", 0))
	var skills: Dictionary = d.get("skills", {})
	for k: String in skills:
		c.skill_levels[StringName(k)] = int(skills[k])
	c.unspent_skill_points = int(d.get("unspent_skill_points", 0))
	var lo: Array = d.get("loadout", [])
	for i in mini(4, lo.size()):
		c.loadout[i] = StringName(str(lo[i]))
	c.special = StringName(str(d.get("special", "")))
	c.equipment = Equipment.from_dict(d.get("equipment", {}))
	c.inventory = Inventory.from_array(d.get("inventory", []), 40)
	c.gold = int(d.get("gold", 0))
	c.unlocked_maps.clear()
	for m: String in d.get("unlocked_maps", ["map.01"]):
		c.unlocked_maps.append(StringName(m))
	var pos: Variant = d.get("position")
	if pos is Dictionary:
		c.position = pos
	return c
