## Visual dos projeteis de monstro: esporo (bola girando e nuvem ao estourar),
## onda de fogo (tira animada no chao) e brasa (cai e explode no chao).
## So escuta o EventBus; nunca altera regras.
class_name ProjectileVfx
extends Node2D

const ART_SCALE := 0.5
const SPORE := "res://art/enemy/mushroom_spitter/"
const BOSS_FX := "res://art/vfx/boss/"


func _ready() -> void:
	EventBus.projectile_spawned.connect(_on_spawned)
	EventBus.projectile_ended.connect(_on_ended)


func _on_spawned(p: Node2D) -> void:
	var proj := p as Projectile
	if proj == null:
		return
	match proj.visual_id:
		&"projectile.spore":
			var s := _sprite(load(SPORE + "esporo_bola.png") as Texture2D, 1)
			p.add_child(s)
			s.set_meta(&"spin", 8.0)
			_puff(p.global_position, 1)
		&"projectile.fire_wave":
			var w := _sprite(load(BOSS_FX + "onda_fogo_azul.png") as Texture2D, 5)
			w.flip_h = proj.direction() > 0.0      # a arte vai para a esquerda
			w.offset = Vector2(0, -80)
			w.set_meta(&"loop", 12.0)
			p.add_child(w)
		&"projectile.ember":
			var e := _sprite(load(BOSS_FX + "brasa_caindo.png") as Texture2D, 5)
			e.set_meta(&"loop_frames", 3)
			e.set_meta(&"loop", 12.0)
			p.add_child(e)


func _sprite(tex: Texture2D, frames: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.hframes = frames
	s.scale = Vector2.ONE * ART_SCALE
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.z_index = 30
	return s


func _process(delta: float) -> void:
	for proj: Node in get_parent().get_children():
		if proj is Projectile:
			for c: Node in proj.get_children():
				var s := c as Sprite2D
				if s == null:
					continue
				if s.has_meta(&"spin"):
					s.rotation += float(s.get_meta(&"spin")) * delta
				if s.has_meta(&"loop"):
					var frames: int = s.get_meta(&"loop_frames", s.hframes)
					s.frame = int((proj as Projectile).age * float(s.get_meta(&"loop"))) % frames


func _on_ended(visual_id: StringName, pos: Vector2) -> void:
	match visual_id:
		&"projectile.spore":
			_puff(pos, 3)
		&"projectile.ember":
			var e := _sprite(load(BOSS_FX + "brasa_caindo.png") as Texture2D, 5)
			e.frame = 4
			e.global_position = pos + Vector2(0, -20)
			add_child(e)
			var t := create_tween()
			t.tween_property(e, "modulate:a", 0.0, 0.35)
			t.tween_callback(e.queue_free)


## Nuvem de esporo (1 pequena, 3 grande) que cresce e some.
func _puff(pos: Vector2, size: int) -> void:
	var names := ["esporo_nuvem_1_pequena", "esporo_nuvem_2_media", "esporo_nuvem_3_grande"]
	var s := _sprite(load(SPORE + names[clampi(size, 1, 3) - 1] + ".png") as Texture2D, 1)
	add_child(s)
	s.global_position = pos
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(s, "scale", s.scale * 1.4, 0.4)
	t.tween_property(s, "modulate:a", 0.0, 0.4)
	t.chain().tween_callback(s.queue_free)
