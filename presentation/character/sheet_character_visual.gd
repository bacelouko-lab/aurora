## Visual do personagem em sprite sheets (arte V2): le o JSON da ficha
## (celula, pivo, animacoes, ancoras) e monta um AnimatedSprite2D. Golpes
## seguem o tempo do AttackData (o quadro de acerto cai no primeiro quadro
## ativo) e a arma fica presa na ancora "mao" de cada quadro. Onde a ficha
## nao tem animacao, mostra o visual antigo ([member fallback]).
## So mostra; nunca altera regras.
class_name SheetCharacterVisual
extends Node2D

const ART_SCALE := 0.5
const SHEETS := "res://art/char_v2/%s/%s.json"
const RUN_SPEED := 40.0
## Golpe -> animacao. Sem entrada: ataque_ar no ar, ataque1 no chao.
const ATTACK_ANIMS := {
	&"attack.sword_ground_1": &"ataque1", &"attack.sword_ground_2": &"ataque2",
	&"attack.sword_ground_3": &"ataque3", &"attack.skill_rising_slash": &"ataque3",
	&"attack.special_fury_blade": &"ataque3", &"attack.skill_charge": &"ataque2",
}
## Pega da arma antiga (sem item na ficha): distancia do cabo a borda esquerda.
const GRIP_FROM_LEFT := 18.0
## Quadros com a cabeca deitada: a ancora cabeca ainda nao tem angulo, entao a
## faixa some neles (provisorio ate a arte marcar o angulo).
const HEADBAND_HIDDEN := {
	&"esquiva": [1, 2], &"derrubado": [0, 1, 2], &"levantar": [0], &"morte": [3, 4],
}

var player: Node2D
## Visual antigo usado quando falta animacao; tambem fornece a arma equipada.
var fallback: Node2D
var sheet_id := "aprendiz_m"
## Desligado (ex.: corpo feminino ainda sem ficha): so o visual antigo aparece.
var enabled := true
## Teste A/B: golpe 1 com a adaga desenhada na tira (ataque1_adaga) em vez do
## item preso na mao. false volta ao ataque1 antigo.
var drawn_weapon_attack1 := true
var _body := Node2D.new()          # vira com scale.x; tudo dentro olha para a direita
var _sprite := AnimatedSprite2D.new()
var _weapon := Sprite2D.new()
var _hand := AnimatedSprite2D.new()  # dedos e punho por cima do cabo (tira _mao)
var _headband := Sprite2D.new()
var _sheet_weapon: Texture2D       # adaga V2 da ficha; null = usa a do visual antigo
var _sheet_grip := Vector2.ZERO
var _headband_offset := Vector2.ZERO
var _anchors: Dictionary = {}      # animacao -> Array de ancoras por quadro
var _hit_frame: Dictionary = {}    # animacao -> quadro do acerto
var _pivot := Vector2.ZERO
var _was_on_floor := true
var _was_knocked := false
var _oneshot: StringName = &""     # aterrissar / levantar tocando ate o fim


func _init(p_player: Node2D = null, p_fallback: Node2D = null) -> void:
	player = p_player
	fallback = p_fallback


func _ready() -> void:
	add_child(_body)
	_body.add_child(ContactShadow.new(Vector2(34, 8)))
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.scale = Vector2.ONE * ART_SCALE
	_sprite.centered = false
	_body.add_child(_sprite)
	_weapon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_weapon.scale = Vector2.ONE * ART_SCALE
	_body.add_child(_weapon)
	_hand.texture_filter = _sprite.texture_filter
	_hand.scale = _sprite.scale
	_hand.centered = false
	_body.add_child(_hand)
	_headband.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_headband.scale = Vector2.ONE * ART_SCALE
	_headband.z_index = 2
	_body.add_child(_headband)
	load_sheet(sheet_id)
	_sprite.animation_finished.connect(func() -> void: _oneshot = &"")


## Carrega a ficha [param id] (pasta e JSON com o mesmo nome).
func load_sheet(id: String) -> bool:
	var json := load(SHEETS % [id, id]) as JSON
	if json == null or not (json.data is Dictionary):
		return false
	var d: Dictionary = json.data
	var cell := Vector2(float(d["celula"][0]), float(d["celula"][1]))
	_pivot = Vector2(float(d["pivo"][0]), float(d["pivo"][1]))
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var hand_frames := SpriteFrames.new()
	hand_frames.remove_animation(&"default")
	var dir := (SHEETS % [id, id]).get_base_dir() + "/"
	for anim_name: String in d["animacoes"]:
		var a: Dictionary = d["animacoes"][anim_name]
		var n := StringName(anim_name)
		_add_animation(frames, n, load(dir + String(a["arquivo"])) as Texture2D, cell, a)
		if a.get("arquivo_mao") != null:
			_add_animation(hand_frames, n, load(dir + String(a["arquivo_mao"])) as Texture2D, cell, a)
		_anchors[n] = a.get("ancoras", [])
		_hit_frame[n] = int(a["quadro_acerto"]) if a.get("quadro_acerto") != null else -1
	_load_items(dir, d.get("itens", {}))
	_sprite.sprite_frames = frames
	_sprite.offset = -_pivot          # pes do personagem na origem do ator
	_hand.sprite_frames = hand_frames
	_hand.offset = -_pivot
	sheet_id = id
	return true


func _add_animation(frames: SpriteFrames, n: StringName, tex: Texture2D, cell: Vector2, a: Dictionary) -> void:
	frames.add_animation(n)
	frames.set_animation_speed(n, float(a["fps"]))
	frames.set_animation_loop(n, bool(a["loop"]))
	for i: int in int(a["quadros"]):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(Vector2(cell.x * i, 0), cell)
		frames.add_frame(n, at)


## Itens desenhados no estilo da ficha (adaga na mao, faixa na cabeca).
func _load_items(dir: String, items: Dictionary) -> void:
	var adaga: Dictionary = items.get("adaga", {})
	_sheet_weapon = load(dir + String(adaga["arquivo"])) as Texture2D if adaga else null
	if adaga:
		_sheet_grip = Vector2(float(adaga["empunhadura"][0]), float(adaga["empunhadura"][1]))
	var faixa: Dictionary = items.get("faixa", {})
	_headband.texture = load(dir + String(faixa["arquivo"])) as Texture2D if faixa else null
	if faixa:
		_headband_offset = Vector2(float(faixa["deslocamento_do_centro"][0]), float(faixa["deslocamento_do_centro"][1]))


func has_animation(n: StringName) -> bool:
	return _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(n)


## Ancora do quadro atual ("mao", "cabeca", "costas") olhando para a direita,
## em pixels do ator; null quando o quadro nao tem.
func anchor(kind: String) -> Variant:
	var list: Array = _anchors.get(_sprite.animation, [])
	if _sprite.frame >= list.size() or list[_sprite.frame] == null:
		return null
	var a: Variant = (list[_sprite.frame] as Dictionary).get(kind)
	if a == null:
		return null
	var d: Dictionary = a
	return {"pos": (Vector2(float(d["x"]), float(d["y"])) - _pivot) * ART_SCALE,
		"angle": float(d.get("angulo", 0.0)), "front": bool(d.get("frente", true))}


func _process(_delta: float) -> void:
	if player == null:
		return
	var want := _animation_for_state()
	var use_sheet := enabled and want != &"" and has_animation(want)
	visible = use_sheet
	if fallback:
		fallback.visible = not use_sheet
	if not use_sheet:
		return
	_body.scale.x = -1.0 if float(player.get(&"facing")) < 0.0 else 1.0
	var a := player.call(&"current_attack") as AttackData
	if a:
		_show_attack_frame(want, a, int(player.get(&"state_frame")))
	elif _sprite.animation != want or (not _sprite.is_playing() and _sprite.sprite_frames.get_animation_loop(want)):
		_sprite.play(want)
	_update_weapon()
	_update_headband()


## Quadro do golpe pelo tempo do ataque: preparo ate o quadro de acerto,
## acerto nos quadros ativos, o resto na recuperacao.
func _show_attack_frame(n: StringName, a: AttackData, f: int) -> void:
	if _sprite.animation != n:
		_sprite.play(n)
	_sprite.pause()
	var count := _sprite.sprite_frames.get_frame_count(n)
	var hit := clampi(int(_hit_frame.get(n, 1)), 0, count - 1)
	var frame := hit
	if f < a.startup:
		frame = int(float(f) / maxf(1.0, a.startup) * hit)
	elif f >= a.startup + a.active:
		var t := float(f - a.startup - a.active) / maxf(1.0, a.recovery)
		frame = mini(count - 1, hit + 1 + int(t * (count - 1 - hit)))
	_sprite.frame = frame


func _update_weapon() -> void:
	var src: Sprite2D = fallback.get(&"_weapon") if fallback else null
	var hand: Variant = anchor("mao")
	_weapon.visible = hand != null and src != null and src.texture != null
	var has_hand := _hand.sprite_frames.has_animation(_sprite.animation)
	_hand.visible = _weapon.visible and has_hand
	if not _weapon.visible:
		return
	if has_hand:
		_hand.animation = _sprite.animation
		_hand.frame = _sprite.frame
		_hand.z_index = 1 if hand["front"] else -1
	# So existe uma arma V2 ate agora: qualquer arma equipada usa a adaga da ficha.
	_weapon.texture = _sheet_weapon if _sheet_weapon else src.texture
	var size := _weapon.texture.get_size()
	_weapon.offset = size * 0.5 - _sheet_grip if _sheet_weapon \
		else Vector2(size.x * 0.5 - GRIP_FROM_LEFT, 0.0)
	_weapon.position = hand["pos"]
	_weapon.rotation_degrees = hand["angle"]
	_weapon.z_index = 1 if hand["front"] else -1


func _update_headband() -> void:
	var head: Variant = anchor("cabeca")
	var hidden: Array = HEADBAND_HIDDEN.get(_sprite.animation, [])
	_headband.visible = _headband.texture != null and head != null and not (_sprite.frame in hidden)
	if _headband.visible:
		_headband.position = head["pos"] + _headband_offset * ART_SCALE


## Animacao da ficha para o estado do jogador; vazio = sem animacao.
func _animation_for_state() -> StringName:
	var state: int = player.get(&"state")
	var on_floor: bool = player.call(&"is_on_floor")
	var vel: Vector2 = player.get(&"velocity")
	var knocked: bool = player.call(&"is_knocked_down")
	if on_floor and not _was_on_floor:
		_oneshot = &"aterrissar"
	if _was_knocked and not knocked and state == Player.State.FREE:
		_oneshot = &"levantar"
	_was_on_floor = on_floor
	_was_knocked = knocked
	if bool(player.get(&"dead")):
		return &"morte"
	match state:
		Player.State.ATTACK:
			_oneshot = &""
			var a := player.call(&"current_attack") as AttackData
			var anim: StringName = ATTACK_ANIMS.get(a.id, &"ataque_ar" if not on_floor else &"ataque1") if a else &"ataque1"
			if anim == &"ataque1" and drawn_weapon_attack1 and has_animation(&"ataque1_adaga"):
				return &"ataque1_adaga"
			return anim
		Player.State.DASH:
			return &"dash"
		Player.State.DODGE:
			return &"esquiva"
		Player.State.HITSTUN:
			_oneshot = &""
			return &"derrubado" if knocked else &"dano"
	if not on_floor:
		_oneshot = &""
		return &"pulo_subindo" if vel.y < 0.0 else &"caindo"
	if absf(vel.x) > RUN_SPEED:
		_oneshot = &""
		return &"correr"
	if _oneshot != &"":
		return _oneshot
	return &"parado"
