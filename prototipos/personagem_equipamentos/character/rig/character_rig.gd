## Corpo do personagem: resolve o esqueleto a partir de uma pose, desenha as
## pecas em camadas e posiciona os pontos de encaixe dos equipamentos.
## Nao sabe nada de itens, teclado ou fisica.
class_name CharacterRig
extends Node2D

## Ordem de desenho, de tras para a frente. Camadas "Gear" recebem equipamento.
const LAYERS: Array[StringName] = [
	&"GearBackFar", &"GearBack", &"ArmBack", &"LegBack", &"LegFront", &"HairBack", &"Torso",
	&"GearTorso", &"GearHeadBehind", &"Head", &"HairFront", &"GearHead", &"GearWeapon", &"ArmFront",
]
const FLASH_SHADER := preload("flash.gdshader")

@export var palette: CharacterPalette

var joints := RigJoints.solve(DollPose.new())
var expression := HeadPart.Mood.NORMAL
var hair_style := HairPart.Style.FULL

var _layers: Dictionary[StringName, RigLayer] = {}
var _head: HeadPart
var _hair: HairPart
var _torso: TorsoPart
var _arm: ArmPart
var _leg: LegPart
var _hair_spring := Spring2.new(150.0, 11.0)
var _cloth_spring := Spring2.new(190.0, 12.0)
var _last_head := Vector2.ZERO

@onready var socket_hand: Marker2D = $SocketHand
@onready var socket_head: Marker2D = $SocketHead
@onready var socket_back: Marker2D = $SocketBack


func _ready() -> void:
	if palette == null:
		palette = CharacterPalette.new()
	var mat := ShaderMaterial.new()
	mat.shader = FLASH_SHADER
	material = mat
	_head = HeadPart.new(palette)
	_hair = HairPart.new(palette)
	_torso = TorsoPart.new(palette)
	_arm = ArmPart.new(palette)
	_leg = LegPart.new(palette)
	for layer_name: StringName in LAYERS:
		var layer := RigLayer.new().setup(layer_name, _painter(layer_name))
		_layers[layer_name] = layer
		add_child(layer)
	apply_pose(DollPose.new())


func layer(layer_name: StringName) -> RigLayer:
	return _layers.get(layer_name)


func apply_pose(pose: DollPose) -> void:
	joints = RigJoints.solve(pose)
	var pivot := Vector2(0, -80)
	var squash := Vector2(1.0 - pose.stretch * 0.75, 1.0 + pose.stretch)
	transform = Transform2D(0.0, squash, 0.0, Vector2.ZERO) \
			* Transform2D(deg_to_rad(pose.spin), pivot) * Transform2D(0.0, -pivot)
	socket_hand.transform = joints.weapon_socket
	socket_head.transform = joints.head_socket
	socket_back.transform = joints.back_socket
	for l: RigLayer in _layers.values():
		l.queue_redraw()


## Movimento secundario do cabelo e do tecido.
func update_secondary(delta: float, motion: RigMotion) -> void:
	if delta <= 0.0:
		return
	var head_velocity := (joints.head.origin - _last_head) / delta
	_last_head = joints.head.origin
	var wind := (-motion.velocity - head_velocity * 0.6).limit_length(900.0)
	var time := Time.get_ticks_msec() * 0.001
	var flutter := Vector2(sin(time * 17.0), cos(time * 13.0)) * wind.length() * 0.0035
	var breeze := Vector2(sin(time * 1.9) * 1.6, cos(time * 1.4) * 0.8)
	_hair.sway = _hair_spring.update(wind * Vector2(0.026, 0.024) + flutter + breeze, delta).limit_length(26.0)
	_torso.sway = _cloth_spring.update(wind * Vector2(0.018, 0.012) + flutter * 0.6, delta)


func set_flash(amount: float, color: Color = Color.WHITE) -> void:
	var mat: ShaderMaterial = material
	mat.set_shader_parameter(&"amount", amount)
	mat.set_shader_parameter(&"flash_color", color)


func _painter(layer_name: StringName) -> Callable:
	match layer_name:
		&"ArmBack":
			return func(ci: CanvasItem) -> void:
				var a := (joints.hand_b - joints.elbow_b).angle() - PI * 0.5
				_arm.draw(ci, joints.shoulder_b, joints.elbow_b, joints.hand_b, a, true)
		&"ArmFront":
			return func(ci: CanvasItem) -> void:
				_arm.draw(ci, joints.shoulder_f, joints.elbow_f, joints.hand_f, joints.weapon_socket.get_rotation(), false)
		&"LegBack":
			return func(ci: CanvasItem) -> void:
				_leg.draw(ci, joints.thigh_b, joints.knee_b, joints.ankle_b, joints.foot_b_rot, true)
		&"LegFront":
			return func(ci: CanvasItem) -> void:
				_leg.draw(ci, joints.thigh_f, joints.knee_f, joints.ankle_f, joints.foot_f_rot, false)
		&"Torso":
			return func(ci: CanvasItem) -> void: _torso.draw(ci, joints)
		&"HairBack":
			return func(ci: CanvasItem) -> void: _hair.draw_back(ci, joints, hair_style)
		&"Head":
			return func(ci: CanvasItem) -> void: _head.draw(ci, joints, expression)
		&"HairFront":
			return func(ci: CanvasItem) -> void: _hair.draw_front(ci, joints, hair_style)
	return Callable()
