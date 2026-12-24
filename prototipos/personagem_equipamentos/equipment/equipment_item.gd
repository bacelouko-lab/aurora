## Dados de um item equipavel. Cada item e um arquivo .tres em
## equipment/items/. Nada aqui depende do personagem ou da arena.
class_name EquipmentItem
extends Resource

enum Slot { WEAPON, HEAD, BACK }
enum Rarity { COMMON, UNCOMMON, RARE }

## Cores de raridade do Art Bible.
const RARITY_COLORS: Array[Color] = [Color("f2f2f2"), Color("5bd45b"), Color("4a9bff")]
const RARITY_NAMES: Array[String] = ["Comum", "Incomum", "Raro"]

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var slot := Slot.WEAPON
@export var rarity := Rarity.COMMON

@export_group("Visual")
## Script que herda de EquipmentVisual e desenha a peca.
@export var visual: GDScript
## Parametros livres lidos pelo visual (cores, formato da lamina etc.).
@export var visual_params: Dictionary = {}
## Ajuste fino em relacao ao ponto de encaixe do slot.
@export var offset := Vector2.ZERO
@export var rotation_degrees := 0.0
@export var scale := Vector2.ONE
## So para itens de cabeca: como o cabelo se acomoda.
@export var hair_style := HairPart.Style.FULL
@export var icon_center := Vector2.ZERO
@export var icon_scale := 1.0
@export var icon_rotation_degrees := 0.0

@export_group("Atributos")
@export var attack := 0
@export var defense := 0
@export var move_speed := 0.0
## 0 = queda normal, 1 = plana quase parado.
@export_range(0.0, 0.9) var glide := 0.0

@export_group("Arma")
@export var attack_speed := 1.0
## Distancia da mao ate a ponta da lamina.
@export var reach := 60.0
@export var trail_color := Color(0.85, 0.95, 1.0)
@export var trail_core := Color.WHITE
@export var element := &"none"


func rarity_color() -> Color:
	return RARITY_COLORS[rarity]


func attachment() -> Transform2D:
	return Transform2D(deg_to_rad(rotation_degrees), scale, 0.0, offset)


func create_visual() -> EquipmentVisual:
	var instance: EquipmentVisual = visual.new()
	instance.setup(visual_params)
	return instance
