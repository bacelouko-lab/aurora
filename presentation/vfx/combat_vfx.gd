## Efeitos de combate: estrela de acerto (comum/critico), anel de lancamento,
## rastro da adaga nos golpes do jogador, poeira ao aterrissar e no dash, e
## brilho da esquiva. So escuta sinais; nunca altera regras.
class_name CombatVfx
extends Node2D

var player: Player
var _was_on_floor := true


func _init(p_player: Player = null) -> void:
	player = p_player


func _ready() -> void:
	EventBus.damage_dealt.connect(_on_damage)
	EventBus.hit_landed.connect(_on_hit_landed)
	if player:
		player.state_changed.connect(_on_player_state)


func _on_damage(_attacker: Node, target: Node, _amount: int, is_crit: bool) -> void:
	var t := target as Node2D
	if t == null:
		return
	var pos := t.global_position + Vector2(randf_range(-14, 14), -_body_height(t) * 0.55)
	if is_crit:
		SpriteEffect.spawn(self, "acerto_critico", 6, pos, randf() < 0.5, 1.0, 26.0)
	else:
		SpriteEffect.spawn(self, "acerto_comum", 6, pos, randf() < 0.5, 0.85, 28.0)


func _on_hit_landed(_attacker: Node, target: Node, attack: AttackData) -> void:
	var t := target as Node2D
	if t and attack and attack.reaction == AttackData.Reaction.LAUNCH:
		SpriteEffect.spawn(self, "lancamento", 5, t.global_position + Vector2(0, -40), false, 1.0, 20.0)


func _on_player_state(state: Player.State) -> void:
	var flip := player.facing < 0.0
	match state:
		Player.State.ATTACK:
			_spawn_trail(player.current_attack(), flip)
		Player.State.DASH:
			SpriteEffect.spawn(self, "poeira", 5, player.global_position + Vector2(-player.facing * 30, -30), flip, 0.9, 22.0)
		Player.State.DODGE:
			SpriteEffect.spawn(self, "esquiva", 5, player.global_position + Vector2(0, -90), flip, 1.0, 20.0)


## Rastro da adaga conforme o tipo de golpe (mesma escolha das poses do visual).
func _spawn_trail(a: AttackData, flip: bool) -> void:
	if a == null:
		return
	var name := "rastro_descendo"
	if a.reaction == AttackData.Reaction.LAUNCH:
		name = "rastro_subindo"
	elif String(a.id).ends_with("_2") or a.lunge.x > 0.0:
		name = "rastro_horizontal"
	var offset := Vector2(a.hitbox_offset.x * player.facing, a.hitbox_offset.y - 20.0)
	var fx := SpriteEffect.spawn(player, name, 5, player.global_position + offset, flip, 0.9, 5.0 / maxf(0.1, (a.startup + a.active + 4) / 60.0))
	fx.visible = false
	_show_at_startup.call_deferred(fx, a.startup)


func _show_at_startup(fx: SpriteEffect, startup: int) -> void:
	await get_tree().create_timer(maxf(0.0, (startup - 2) / 60.0)).timeout
	if is_instance_valid(fx):
		fx._time = 0.0
		fx.visible = true


func _process(_delta: float) -> void:
	if player == null:
		return
	var on_floor := player.is_on_floor()
	if on_floor and not _was_on_floor:
		SpriteEffect.spawn(self, "poeira", 5, player.global_position + Vector2(0, -26), false, 0.9, 22.0)
	_was_on_floor = on_floor


func _body_height(t: Node2D) -> float:
	if t is Enemy and (t as Enemy).data:
		return (t as Enemy).data.body_size.y
	return 150.0
