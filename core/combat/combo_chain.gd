## Cadeia de golpes do ataque basico, quadro a quadro, a partir dos AttackData.
## Aperto durante um golpe fica guardado (buffer) e vira o proximo golpe assim
## que a janela de cancel abre. Sem nos e sem tela: o mesmo codigo roda no
## cliente e, no futuro, no servidor.
class_name ComboChain
extends RefCounted

enum Event { STARTED, ACTIVE, ENDED }

var chain: Array[AttackData] = []
## Golpe atual (-1 = livre).
var step: int = -1
## Quadros desde o inicio do golpe atual.
var frame: int = 0
var _buffered := false


func _init(p_chain: Array[AttackData]) -> void:
	chain = p_chain


func is_busy() -> bool:
	return step >= 0


func current() -> AttackData:
	return chain[step] if step >= 0 else null


## O jogador apertou ataque neste quadro. Devolve true se um golpe comecou agora.
func press() -> bool:
	if chain.is_empty():
		return false
	if step < 0:
		_start(0)
		return true
	_buffered = step < chain.size() - 1
	return false


## Avanca um quadro e devolve os eventos que aconteceram nele.
func tick() -> Array[Event]:
	var events: Array[Event] = []
	if step < 0:
		return events
	frame += 1
	var atk := chain[step]
	if frame == atk.startup:
		events.append(Event.ACTIVE)
	if _buffered and frame >= atk.cancel_from:
		_start(step + 1)
		events.append(Event.STARTED)
	elif frame >= atk.total_frames():
		reset()
		events.append(Event.ENDED)
	return events


func is_active() -> bool:
	return step >= 0 and chain[step].is_active_frame(frame)


func reset() -> void:
	step = -1
	frame = 0
	_buffered = false


func _start(index: int) -> void:
	step = index
	frame = 0
	_buffered = false
