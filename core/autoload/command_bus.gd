## Recebe os comandos do jogador e entrega ao executor.
## Hoje o executor e local (o proprio personagem). No online, submit() envia
## ao servidor e o resultado volta pelo mesmo sinal.
extends Node

signal command_submitted(player_id: int, command: InputCommand)

var frame: int = 0


func _physics_process(_delta: float) -> void:
	frame += 1


func submit(player_id: int, command: InputCommand) -> void:
	command.frame = frame
	command_submitted.emit(player_id, command)
