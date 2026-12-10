## Corpo 3D de um personagem: modelo com esqueleto, altura no jogo, ossos de
## cada encaixe e animacoes. Cada familia de arma tem seu proprio ataque.
class_name CharacterModelData
extends GameData

@export_file("*.fbx", "*.glb", "*.gltf") var scene_path: String = ""
## Altura do personagem no jogo, em metros.
@export var height_m: float = 1.5
## Altura do modelo como foi exportado, em unidades do arquivo.
@export var source_height: float = 1.0
## Giro do modelo para ficar de lado para a camera (Mixamo olha para +Z).
@export var facing_yaw_deg: float = 90.0
## Encaixe -> nome do osso no esqueleto.
@export var socket_bones: Dictionary = {}
@export_file("*.fbx", "*.glb") var idle_path: String = ""
@export_file("*.fbx", "*.glb") var run_path: String = ""
## Familia de arma -> golpes do combo, em ordem. Cada golpe:
## {"anim": caminho do FBX, "attack": ID do AttackData,
##  "start": trecho da animacao onde comeca (0 a 1),
##  "impact": trecho onde a lamina acerta (cai no primeiro quadro ativo)}.
@export var combos: Dictionary = {}
## Familia usada quando nao ha arma equipada.
@export var default_family: StringName = &"dagger"


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("body."):
		errors.append("id de corpo deve comecar com 'body.'")
	if scene_path.is_empty() or idle_path.is_empty() or run_path.is_empty():
		errors.append("modelo ou animacoes basicas sem caminho")
	if height_m <= 0.0 or source_height <= 0.0:
		errors.append("alturas devem ser positivas")
	for s: StringName in ModelVisualData.SOCKETS:
		if not socket_bones.has(s):
			errors.append("sem osso para o encaixe %s" % s)
	if not combos.has(default_family):
		errors.append("default_family sem combo")
	for family: Variant in combos:
		for step: Dictionary in combos[family]:
			if not (step.has("anim") and step.has("attack") and step.has("impact")):
				errors.append("golpe do combo %s sem anim, attack ou impact" % family)
			elif float(step.get("start", 0.0)) >= float(step["impact"]):
				errors.append("golpe do combo %s com start depois do impact" % family)
	return errors


## IDs de ataque usados pelos combos (para o validador).
func attack_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for family: Variant in combos:
		for step: Dictionary in combos[family]:
			out.append(StringName(str(step.get("attack", ""))))
	return out


func combo_attack_ids(family: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for step: Dictionary in combos.get(family, []):
		out.append(StringName(str(step.get("attack", ""))))
	return out


func scale_factor() -> float:
	return height_m / source_height
