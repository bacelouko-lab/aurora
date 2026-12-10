## Visual 3D de um item visivel (arma, cabeca, costas): qual modelo carregar
## e como ele encaixa no osso do personagem. Os numeros de encaixe ficam aqui,
## nos dados, para corrigir um item torto sem mexer em codigo.
## Medidas no espaco do modelo do personagem (altura do corpo = 1,0).
class_name ModelVisualData
extends GameData

## Encaixes que existem no personagem. Armadura, luvas e botas nao aparecem.
const SOCKETS: Array[StringName] = [&"weapon", &"head", &"back"]

@export_file("*.glb", "*.gltf", "*.fbx", "*.tscn") var scene_path: String = ""
@export var socket: StringName = &"weapon"
@export var offset := Vector3.ZERO
@export var rotation_deg := Vector3.ZERO
@export var scale: float = 1.0
## Familia da arma (conjunto de animacoes). Vazio para itens que nao sao arma.
@export var weapon_family: StringName = &""


func validate() -> PackedStringArray:
	var errors := super()
	if not String(id).begins_with("model."):
		errors.append("id de visual 3D deve comecar com 'model.'")
	if not socket in SOCKETS:
		errors.append("socket desconhecido: %s" % socket)
	if scene_path.is_empty():
		errors.append("scene_path vazio")
	if scale <= 0.0:
		errors.append("scale deve ser positivo")
	if socket == &"weapon" and weapon_family == &"":
		errors.append("arma sem weapon_family")
	return errors
