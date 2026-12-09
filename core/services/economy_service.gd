## Unico lugar que muda o ouro do personagem. Cada mudanca registra a origem
## (para depuracao agora e para auditoria no servidor no futuro).
class_name EconomyService
extends RefCounted

signal gold_changed(new_amount: int, delta: int, source: StringName)

const LEDGER_SIZE := 100

## Ultimas mudancas: {"delta", "source", "total"}.
var ledger: Array[Dictionary] = []


func add_gold(c: CharacterData, amount: int, source: StringName) -> void:
	if amount <= 0:
		return
	c.gold += amount
	_record(c, amount, source)


func spend_gold(c: CharacterData, amount: int, source: StringName) -> bool:
	if amount < 0 or c.gold < amount:
		return false
	c.gold -= amount
	_record(c, -amount, source)
	return true


func _record(c: CharacterData, delta: int, source: StringName) -> void:
	ledger.append({"delta": delta, "source": String(source), "total": c.gold})
	if ledger.size() > LEDGER_SIZE:
		ledger.pop_front()
	gold_changed.emit(c.gold, delta, source)
