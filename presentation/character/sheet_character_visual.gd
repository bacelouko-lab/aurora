## Visual do personagem em sprite sheets (arte V2): le o JSON da ficha
## (celula, pivo, animacoes) e monta um AnimatedSprite2D com SpriteFrames.
## Enquanto a ficha nao tem uma animacao para o estado atual (ex.: golpes),
## mostra o visual antigo em pecas ([member fallback]) no lugar.
## So mostra; nunca altera regras.
class_name SheetCharacterVisual
extends Node2D

const ART_SCALE := 0.5
const SHEETS := "res://art/char_v2/%s/%s.json"
## Estado do jogo -> animacao da ficha.
const IDLE := &"parado"
const RUN := &"correr"
const JUMP := &"pulo_subindo"
const FALL := &"caindo"
const LAND := &"aterrissar"
const RUN_SPEED := 40.0

var player: Node2D
## Visual antigo usado quando falta animacao; pode ser nulo.
var fallback: Node2D
var sheet_id := "aprendiz_m"
var _sprite := AnimatedSprite2D.new()
var _anchors: Dictionary = {}     # animacao -> Array de ancoras por quadro
## Desligado (ex.: corpo feminino ainda sem ficha): so o visual antigo aparece.
var enabled := true
var _was_on_floor := true
var _landing := false


func _init(p_player: Node2D = null, p_fallback: Node2D = null) -> void:
	player = p_player
	fallback = p_fallback


func _ready() -> void:
	_sprite.add_child(ContactShadow.new(Vector2(34, 8)))   # some junto com o sprite
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.scale = Vector2.ONE * ART_SCALE
	_sprite.centered = false
	add_child(_sprite)
	load_sheet(sheet_id)
	_sprite.animation_finished.connect(func() -> void: _landing = false)


## Carrega a ficha [param id] (pasta e JSON com o mesmo nome).
func load_sheet(id: String) -> bool:
	var json := load(SHEETS % [id, id]) as JSON
	if json == null or not (json.data is Dictionary):
		return false
	var d: Dictionary = json.data
	var cell := Vector2(float(d["celula"][0]), float(d["celula"][1]))
	var pivot := Vector2(float(d["pivo"][0]), float(d["pivo"][1]))
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	var dir := (SHEETS % [id, id]).get_base_dir() + "/"
	for anim_name: String in d["animacoes"]:
		var a: Dictionary = d["animacoes"][anim_name]
		_add_animation(frames, StringName(anim_name), load(dir + String(a["arquivo"])) as Texture2D, cell, a)
		_anchors[StringName(anim_name)] = a.get("ancoras", [])
	_sprite.sprite_frames = frames
	_sprite.offset = -pivot          # pes do personagem na origem do ator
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


func has_animation(n: StringName) -> bool:
	return _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(n)


## Ancora do quadro atual ("mao", "cabeca", "costas") em coordenadas do ator.
func anchor(kind: String) -> Variant:
	var list: Array = _anchors.get(_sprite.animation, [])
	if _sprite.frame >= list.size() or list[_sprite.frame] == null:
		return null
	var a: Variant = (list[_sprite.frame] as Dictionary).get(kind)
	if a == null:
		return null
	var p := (Vector2(float(a["x"]), float(a["y"])) + _sprite.offset) * ART_SCALE
	return Vector2(-p.x if _sprite.flip_h else p.x, p.y)


func _process(_delta: float) -> void:
	if player == null:
		return
	var want := _animation_for_state()
	var use_sheet := enabled and want != &"" and has_animation(want)
	_sprite.visible = use_sheet
	if fallback:
		fallback.visible = not use_sheet
	if not use_sheet:
		return
	_sprite.flip_h = float(player.get(&"facing")) < 0.0
	if _sprite.animation != want:
		_sprite.play(want)
	elif not _sprite.is_playing() and _sprite.sprite_frames.get_animation_loop(want):
		_sprite.play(want)


## Animacao da ficha para o estado do jogador; vazio = sem animacao (usa o antigo).
func _animation_for_state() -> StringName:
	var state: int = player.get(&"state")
	var on_floor: bool = player.call(&"is_on_floor")
	var vel: Vector2 = player.get(&"velocity")
	if on_floor and not _was_on_floor:
		_landing = true
	_was_on_floor = on_floor
	if state != Player.State.FREE:
		_landing = false
		return &""
	if not on_floor:
		return JUMP if vel.y < 0.0 else FALL
	if absf(vel.x) > RUN_SPEED:
		_landing = false
		return RUN
	if _landing:
		return LAND
	return IDLE
