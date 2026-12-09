## Chefe do Mapa 1 (Alfa Flamejante). Fase 1: garrada de perto e onda de fogo
## no chao de longe. Com [member EnemyData.phase2_ratio] da vida ele uiva,
## as chamas ficam laranja, invoca lobinhos e ganha investida e chuva de brasas.
## Tem resistencia (poise): so fica atordoado a cada N golpes.
class_name BossAlpha
extends Enemy

enum Skill { WAVE, CHARGE, EMBERS, HOWL }

signal summon_requested(enemy_id: StringName, at: Vector2)

var phase: int = 1
var _skills: Array[AttackData] = []
var _skill: int = -1          # habilidade em andamento (-1 = garrada)
var _howl_pending := false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	super()
	for id: StringName in data.skill_attack_ids:
		_skills.append(DataRegistry.get_data(id) as AttackData)
	_rng.randomize()


func _state_patrol(delta: float) -> void:
	_ground_physics(delta)
	var t := _target()
	if t and position.distance_to(t.position) < data.aggro_range:
		EventBus.boss_engaged.emit(self)
		_set_state(State.CHASE)


func _state_chase(delta: float) -> void:
	var t := _target()
	if t == null:
		_ground_physics(delta)
		return
	var dx := t.position.x - position.x
	facing = signf(dx) if dx != 0.0 else facing
	if _howl_pending and is_on_floor():
		_begin_skill(Skill.HOWL)
		return
	var dist := absf(dx)
	if _attack_timer <= 0.0 and is_on_floor():
		_pick_attack(dist)
		return
	velocity.x = facing * data.move_speed if dist > data.attack_range * 0.8 else move_toward(velocity.x, 0.0, FRICTION * delta)
	_apply_gravity(delta, 1.0)


func _pick_attack(dist: float) -> void:
	var roll := _rng.randf()
	if phase == 2 and roll < 0.3:
		_begin_skill(Skill.CHARGE)
	elif phase == 2 and roll < 0.5:
		_begin_skill(Skill.EMBERS)
	elif dist <= data.attack_range:
		_skill = -1
		_attack = _base_attack
		_start_attack()
	else:
		_begin_skill(Skill.WAVE)


func _begin_skill(s: Skill) -> void:
	if s >= _skills.size() or _skills[s] == null:
		_attack_timer = data.attack_cooldown
		return
	_howl_pending = _howl_pending and s != Skill.HOWL
	_skill = s
	_attack = _skills[s]
	_start_attack()


func _attack_uses_hitbox() -> bool:
	return _skill == -1 or _skill == Skill.CHARGE


func _on_attack_released() -> void:
	match _skill:
		Skill.WAVE:
			var w := _fire(Vector2(data.wave_speed, 0), 0.0, &"projectile.fire_wave", Vector2(facing * 140.0, -40.0))
			w.dies_on_world = false
			w.pierce = true
			w.lifetime = 2.2
		Skill.EMBERS:
			_rain_embers()
		Skill.HOWL:
			for i in data.summon_count:
				var side := -1.0 if i % 2 == 0 else 1.0
				summon_requested.emit(data.summon_id, global_position + Vector2(side * (260.0 + 80.0 * i), 0))
			EventBus.camera_shake.emit(10.0, 30)


func _rain_embers() -> void:
	var t := _target()
	var cx := t.global_position.x if t else global_position.x
	for i in data.ember_count:
		var x := cx + (i - (data.ember_count - 1) / 2.0) * 220.0 + _rng.randf_range(-40.0, 40.0)
		var e := Projectile.launch(get_parent(), _attack, stats, Vector2(x, global_position.y - 900.0 - i * 140.0), Vector2(0, data.wave_speed * 0.6), &"projectile.ember")
		e.lifetime = 4.0


func _end_attack() -> void:
	super()
	if _skill == Skill.HOWL:
		_attack_timer = 0.6
	_skill = -1
	_attack = _base_attack


func on_hit(info: HitInfo) -> bool:
	var accepted := super(info)
	if accepted and phase == 1 and not is_dead() and hp.ratio() <= data.phase2_ratio:
		phase = 2
		_howl_pending = true
		EventBus.boss_phase_changed.emit(self, phase)
	return accepted


## Chefe nao e lancado nem derrubado: so recua um pouco.
func _apply_reaction(info: HitInfo, _airborne: bool) -> void:
	velocity.x = info.direction * 60.0


## Habilidade em andamento, para o visual (-1 = garrada ou nenhuma).
func current_skill() -> int:
	return _skill if state == State.ATTACK else -1
