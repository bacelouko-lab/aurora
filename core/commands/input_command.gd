## Comando de entrada do jogador para um quadro de fisica.
## O gameplay nunca le o teclado ou o controle direto: le comandos. No online,
## os mesmos comandos sao enviados ao servidor (Arquitetura, secao 7).
class_name InputCommand
extends RefCounted

## Novos valores entram sempre no fim, para nao mudar os numeros dos antigos.
enum Action { NONE, JUMP, ATTACK, DASH, DODGE, SKILL_1, SKILL_2, SKILL_3, SKILL_4, SPECIAL, DROP, POTION_HP, POTION_MP, INTERACT }

var frame: int = 0
var move_x: float = 0.0
var down_held: bool = false
var jump_held: bool = false
## Acoes apertadas neste quadro (podem ser varias).
var pressed: Array[Action] = []


func has(action: Action) -> bool:
	return action in pressed


func to_dict() -> Dictionary:
	return {"f": frame, "x": move_x, "d": down_held, "j": jump_held, "p": pressed.duplicate()}


static func from_dict(data: Dictionary) -> InputCommand:
	var cmd := InputCommand.new()
	cmd.frame = data.get("f", 0)
	cmd.move_x = data.get("x", 0.0)
	cmd.down_held = data.get("d", false)
	cmd.jump_held = data.get("j", false)
	for a: int in data.get("p", []):
		cmd.pressed.append(a as Action)
	return cmd
