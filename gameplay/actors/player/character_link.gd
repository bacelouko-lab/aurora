## Liga o Player ao personagem salvo (GameState): aplica atributos e skills,
## usa pocoes do inventario, aplica a penalidade de morte e o renascimento.
class_name CharacterLink
extends Node

const RESPAWN_DELAY := 1.2

var player: Player


func _init(p_player: Player = null) -> void:
	player = p_player


func _ready() -> void:
	GameState.stats_changed.connect(_apply_stats)
	GameState.character_changed.connect(_apply_skills)
	GameState.character_loaded.connect(_apply_all)
	player.potion_requested.connect(_on_potion)
	player.died.connect(_on_died)
	_apply_all.call_deferred()


func _apply_all() -> void:
	_apply_stats()
	_apply_skills()


func _apply_stats() -> void:
	if GameState.has_character():
		player.apply_derived(GameState.derived)


func _apply_skills() -> void:
	var c := GameState.character
	if c:
		player.set_skills(c.loadout, c.special, c.skill_levels)


func _on_potion(hp: bool) -> void:
	if not GameState.has_character():
		return
	var pool := player.hp if hp else player.mp
	if pool.is_full():
		return
	var def := GameState.equipment.take_potion(GameState.character, hp)
	if def:
		player.heal(def.heal_hp_ratio, def.heal_mp_ratio)


func _on_died() -> void:
	var lost := GameState.on_player_died() if GameState.has_character() else 0
	EventBus.player_died.emit(lost)
	await get_tree().create_timer(RESPAWN_DELAY).timeout
	if is_instance_valid(player):
		player.respawn()
