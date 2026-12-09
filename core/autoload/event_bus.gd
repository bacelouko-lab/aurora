## Barramento de eventos global.
## Sistemas desacoplados se comunicam por aqui: quem produz um evento nao
## conhece quem o consome. Ex.: o combate emite damage_dealt e a apresentacao
## mostra o numero de dano.
extends Node

# Combate
signal damage_dealt(attacker: Node, target: Node, amount: int, is_crit: bool)
signal actor_died(actor: Node)
## O jogador morreu; [param exp_lost] e a penalidade aplicada.
signal player_died(exp_lost: int)
signal hit_landed(attacker: Node, target: Node, attack: AttackData)
signal attack_missed(attacker: Node, target: Node)
signal combo_changed(hits: int)
## Um projetil apareceu (a apresentacao coloca o visual).
signal projectile_spawned(projectile: Node2D)
## Um projetil acabou (acertou, bateu no chao ou expirou).
signal projectile_ended(visual_id: StringName, position: Vector2)
## Um chefe entrou em cena ou mudou de fase (barra de vida do chefe).
signal boss_engaged(boss: Node)
signal boss_phase_changed(boss: Node, phase: int)

# Progressao
signal exp_gained(amount: int, source: StringName)
signal level_up(new_level: int)

# Itens e economia
signal item_dropped(item_id: StringName, position: Vector2)
signal item_picked(item_id: StringName)
## Mensagem curta na tela (coleta, avisos).
signal toast(text: String, color: Color)
signal gold_changed(new_amount: int, delta: int, source: StringName)

# Mundo
signal area_entered(map_id: StringName, area_id: StringName)
signal map_unlocked(map_id: StringName)

# Camera e efeitos
signal camera_shake(intensity: float, frames: int)

# Sistema
signal input_device_changed(device: int)
signal data_loaded(count: int)
