## Regras de cancelamento do combo (GDD, secao 3).
## Uma acao so cancela outra de prioridade igual ou menor, e so dentro da
## janela de cancel. A skill especial cancela qualquer acao a qualquer momento,
## inclusive ser atingido, se a barra de energia estiver cheia.
class_name CancelRules
extends RefCounted

enum Priority { NONE = 0, AUTO = 1, SKILL = 2, DASH = 3, DODGE = 4, SPECIAL = 5 }


## [param current]: prioridade da acao em andamento (NONE = livre).
## [param in_window]: se a acao atual esta na janela de cancel.
static func can_cancel(current: Priority, in_window: bool, next: Priority) -> bool:
	if current == Priority.NONE:
		return true
	if next == Priority.SPECIAL:
		return true
	if not in_window:
		return false
	# Depois da janela do dash ou da esquiva, a cadeia reinicia.
	if current == Priority.DASH or current == Priority.DODGE:
		return true
	return next >= current


## O especial pode interromper o tempo de reacao ao ser atingido?
static func can_break_hitstun(next: Priority, energy_full: bool) -> bool:
	return next == Priority.SPECIAL and energy_full
