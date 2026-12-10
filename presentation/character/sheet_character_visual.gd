## Visual do personagem em sprite sheets (arte V2): le o JSON da ficha
## (celula, pivo, animacoes, ancoras, itens) e monta um AnimatedSprite2D.
## Golpes seguem o tempo do AttackData (o quadro de acerto cai no primeiro
## quadro ativo). A arma vem desenhada na tira (<anim>_<arma>) quando existe;
## senao o item fica preso na ancora "mao" com a tira _mao por cima. Itens de
## cabeca e costas ficam nas ancoras "cabeca" e "costas". Onde a ficha nao
## tem animacao, mostra o visual antigo ([member fallback]).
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
## visual_id do item equipado -> item da ficha.
const SHEET_ITEMS := {
	&"weapon.dagger_beginner": &"adaga", &"weapon.sword_wood": &"espada",
	&"top.headband_beginner": &"faixa", &"top.leather_cap": &"chapeu",
	&"back.cape_tattered": &"capa",
}
## Ciclos das teclas de teste (F10 arma, F11 cabeca, F12 costas).
const DEBUG_CYCLES := {
	&"weapon": [&"adaga", &"espada", &""],
	&"head": [&"faixa", &"elmo", &"chapeu", &""],
	&"back": [&"", &"capa", &"mochila"],
}
## Quadros deitados: capa e mochila somem (atravessariam o chao).
const BACK_ITEM_HIDDEN := {
	&"esquiva": [1, 2], &"derrubado": [0, 1, 2], &"levantar": [0], &"morte": [3, 4],
}
## Pega da arma antiga (sem item na ficha): distancia do cabo a borda esquerda.
const GRIP_FROM_LEFT := 18.0

var player: Node2D
## Visual antigo usado quando falta animacao; tambem fornece a arma equipada.
var fallback: Node2D
var sheet_id := "aprendiz_m"
## Desligado (ex.: corpo feminino ainda sem ficha): so o visual antigo aparece.
var enabled := true
## Teste A/B: usa as tiras com a arma desenhada (<anim>_adaga, ataque2_espada).
## false volta ao item preso na mao em todas as animacoes.
var use_drawn_weapons := true
## Itens da ficha mostrados ("" = nenhum). Vem do equipamento; F10-F12 trocam.
var weapon_item: StringName = &""
var head_item: StringName = &""
var back_item: StringName = &""
var _body := Node2D.new()          # vira com scale.x; tudo dentro olha para a direita
var _sprite := AnimatedSprite2D.new()
var _back := Sprite2D.new()
var _weapon := Sprite2D.new()
var _hand := AnimatedSprite2D.new()  # dedos e punho por cima do cabo (tira _mao)
var _head := Sprite2D.new()
var _items: Dictionary = {}        # nome -> {tex, grip, offset}
var _anchors: Dictionary = {}      # animacao -> Array de ancoras por quadro
var _hit_frame: Dictionary = {}    # animacao -> quadro do acerto
var _drawn: Dictionary = {}        # animacoes com a arma desenhada
var _drawn_back: Dictionary = {}   # animacoes com o item de costas desenhado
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
	for s: Node2D in [_back, _sprite, _weapon, _hand, _head]:
		s.set(&"texture_filter", CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
		s.scale = Vector2.ONE * ART_SCALE
		_body.add_child(s)
	_sprite.centered = false
	_hand.centered = false
	_back.z_index = -2
	_head.z_index = 2
	load_sheet(sheet_id)
	_sprite.animation_finished.connect(func() -> void: _oneshot = &"")
	# O sprite pode avancar o quadro depois do nosso _process: reencaixa os itens.
	_sprite.frame_changed.connect(_update_attachments)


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
		if bool(a.get("arma_desenhada", false)):
			_drawn[n] = true
		if bool(a.get("capa_desenhada", false)):
			_drawn_back[n] = true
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


## Itens desenhados no estilo da ficha: armas pela empunhadura, o resto pelo
## centro da imagem mais o deslocamento.
func _load_items(dir: String, items: Dictionary) -> void:
	_items.clear()
	for item_name: String in items:
		var it: Dictionary = items[item_name]
		var grip: Array = it.get("empunhadura", [])
		var off: Array = it.get("deslocamento_do_centro", [0, 0])
		_items[StringName(item_name)] = {
			"tex": load(dir + String(it["arquivo"])) as Texture2D,
			"grip": Vector2(float(grip[0]), float(grip[1])) if grip.size() == 2 else Vector2(-1, -1),
			"offset": Vector2(float(off[0]), float(off[1])),
		}


## Pega os itens visiveis do personagem salvo (arma, Topo, Costa).
func apply_character(c: CharacterData) -> void:
	weapon_item = _sheet_item(c, Equipment.Slot.WEAPON)
	head_item = _sheet_item(c, Equipment.Slot.HEAD)
	back_item = _sheet_item(c, Equipment.Slot.BACK)


func _sheet_item(c: CharacterData, slot: Equipment.Slot) -> StringName:
	var item := c.equipment.get_item(slot)
	var def: ItemData = DataRegistry.get_item(item.base_id) if item else null
	return SHEET_ITEMS.get(def.visual_id, &"") if def else &""


## Teclas de teste: passa para o proximo item do slot [param slot]
## (&"weapon", &"head" ou &"back") e devolve o nome mostrado.
func cycle_debug(slot: StringName) -> StringName:
	var cycle: Array = DEBUG_CYCLES[slot]
	var prop := StringName("%s_item" % slot)
	var next: StringName = cycle[(cycle.find(get(prop)) + 1) % cycle.size()]
	set(prop, next)
	return next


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
		"angle": float(d.get("angulo", 0.0)), "front": bool(d.get("frente", true)),
		"hide_item": bool(d.get("esconder_item", false))}


func _process(_delta: float) -> void:
	if player == null:
		return
	var want := _with_weapon(_animation_for_state())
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
	_update_attachments()


func _update_attachments() -> void:
	if not visible:
		return
	_update_weapon()
	_update_attached(_head, head_item, anchor("cabeca"))
	var lying: Array = BACK_ITEM_HIDDEN.get(_sprite.animation, [])
	var drawn_back := _drawn_back.has(_sprite.animation)
	_update_attached(_back, back_item, null if drawn_back or _sprite.frame in lying else anchor("costas"))


## Troca pela versao com a arma desenhada quando a ficha tem: primeiro
## <anim>_<arma>_<costas> (capa balancando na tira), depois <anim>_<arma>.
func _with_weapon(n: StringName) -> StringName:
	if n == &"" or weapon_item == &"" or not use_drawn_weapons:
		return n
	if back_item != &"":
		var with_back := StringName("%s_%s_%s" % [n, weapon_item, back_item])
		if has_animation(with_back):
			return with_back
	var drawn := StringName("%s_%s" % [n, weapon_item])
	return drawn if has_animation(drawn) else n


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


## Item de arma preso na mao (so quando a tira nao traz a arma desenhada).
func _update_weapon() -> void:
	var hand: Variant = anchor("mao")
	var item: Dictionary = _items.get(weapon_item, {})
	var tex: Texture2D = item.get("tex") if item else _fallback_weapon()
	_weapon.visible = hand != null and tex != null and weapon_item != &"" \
		and not _drawn.has(_sprite.animation)
	_hand.visible = _weapon.visible and _hand.sprite_frames.has_animation(_sprite.animation)
	if not _weapon.visible:
		return
	_weapon.texture = tex
	var grip: Vector2 = item.get("grip", Vector2(-1, -1)) if item else Vector2(-1, -1)
	if grip.x < 0.0:
		grip = Vector2(GRIP_FROM_LEFT, tex.get_height() * 0.5)
	_weapon.offset = tex.get_size() * 0.5 - grip
	_weapon.position = hand["pos"]
	_weapon.rotation_degrees = hand["angle"]
	_weapon.z_index = 1 if hand["front"] else -1
	if _hand.visible:
		_hand.animation = _sprite.animation
		_hand.frame = _sprite.frame
		_hand.z_index = _weapon.z_index


func _fallback_weapon() -> Texture2D:
	var src: Sprite2D = fallback.get(&"_weapon") if fallback else null
	return src.texture if src else null


## Item de cabeca/costas (some quando a ancora tem esconder_item, ex.: braco
## erguido na frente da cabeca): o deslocamento gira pelo angulo da ancora e o item
## gira junto (positivo = horario, inclinado para a frente).
func _update_attached(s: Sprite2D, item_name: StringName, at: Variant) -> void:
	var item: Dictionary = _items.get(item_name, {})
	s.visible = not item.is_empty() and at != null and not at["hide_item"]
	if not s.visible:
		return
	s.texture = item["tex"]
	s.rotation_degrees = at["angle"]
	s.position = at["pos"] + (item["offset"] as Vector2).rotated(s.rotation) * ART_SCALE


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
			return ATTACK_ANIMS.get(a.id, &"ataque_ar" if not on_floor else &"ataque1") if a else &"ataque1"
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
