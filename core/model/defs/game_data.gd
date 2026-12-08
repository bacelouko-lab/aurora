## Base de toda definicao de dados do jogo (itens, skills, monstros, mapas...).
## O ID e a chave estavel usada no save e, no futuro, no servidor.
## Formato do ID: "<tipo>.<nome>", ex.: "item.sword_wood".
class_name GameData
extends Resource

@export var id: StringName = &""
## Chave de traducao do nome exibido.
@export var name_key: String = ""


## Retorna a lista de erros desta definicao. Subclasses devem chamar super().
func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if not String(id).contains("."):
		errors.append("id '%s' deve seguir o formato <tipo>.<nome>" % id)
	if name_key.is_empty():
		errors.append("name_key vazio")
	return errors
