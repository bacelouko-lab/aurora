## Ferramenta: joga a arena sozinha com um roteiro de teclas e salva capturas.
## Uso: godot --path . --fixed-fps 60 res://tools/demo.tscn -- pasta roteiro
extends Node

## [quadro, comando, argumento]
const SCRIPTS: Dictionary[String, Array] = {
	"perf": [[1, "calm", ""], [2, "wear", [&"item.sword_fire", &"item.helm_knight", &"item.wings_feather"]], [10, "press", &"hero_right"], [200, "end", ""]],
	"video": [
		[1, "calm", ""], [2, "goto", 712.0], [2, "wear", [&"item.sword_short"]],
		[40, "tap", &"hero_attack"], [47, "tap", &"hero_weapon_1"], [56, "tap", &"hero_attack"], [62, "tap", &"hero_weapon_3"], [66, "tap", &"hero_cycle_head"],
		[74, "tap", &"hero_attack"], [84, "tap", &"hero_cycle_back"], [96, "tap", &"hero_cycle_back"], [128, "tap", &"hero_attack"], [138, "tap", &"hero_weapon_2"], [142, "tap", &"hero_attack"], [150, "tap", &"hero_cycle_head"], [160, "tap", &"hero_attack"], [170, "tap", &"hero_weapon_3"],
		[220, "press", &"hero_right"], [250, "tap", &"hero_weapon_1"], [268, "tap", &"hero_cycle_back"], [286, "tap", &"hero_cycle_head"], [304, "tap", &"hero_weapon_2"], [322, "tap", &"hero_cycle_back"],
		[338, "press", &"hero_jump"], [350, "tap", &"hero_weapon_3"], [356, "tap", &"hero_cycle_head"], [362, "tap", &"hero_attack"], [380, "release", &"hero_jump"],
		[410, "tap", &"hero_cycle_head"], [426, "tap", &"hero_weapon_1"], [440, "tap", &"hero_cycle_back"], [448, "tap", &"hero_cycle_back"], [456, "tap", &"hero_weapon_2"], [470, "release", &"hero_right"], [520, "end", ""],
	],
	"fotos": [
		[1, "calm", ""], [2, "wear", [&"item.sword_short"]], [50, "shot", "01_parado"],
		[52, "wear", [&"item.sword_short", &"item.cape_red"]], [54, "press", &"hero_right"], [112, "shot", "02_correndo"],
		[114, "wear", [&"item.sword_short", &"item.cape_red"]], [116, "press", &"hero_jump"], [130, "shot", "03_pulando"], [160, "release", &"hero_jump"], [160, "release", &"hero_right"],
		[190, "goto", 705.0], [230, "tap", &"hero_attack"], [243, "shot", "04_atacando_golpe_1"], [248, "tap", &"hero_attack"], [262, "shot", "05_atacando_golpe_2"], [266, "tap", &"hero_attack"], [293, "shot", "06_atacando_golpe_3"],
		[340, "goto", 480.0], [342, "wear", [&"item.dagger_simple", &"item.hat_leather", &"item.backpack_adventurer"]], [420, "shot", "07_combinacao_aventureiro"],
		[422, "wear", [&"item.sword_fire", &"item.helm_knight", &"item.cape_red"]], [500, "shot", "08_combinacao_cavaleiro"],
		[502, "wear", [&"item.sword_short", &"item.wings_feather"]], [504, "press", &"hero_jump"], [519, "shot", "09_combinacao_asas"], [540, "release", &"hero_jump"],
		[580, "wear", [&"item.sword_fire", &"item.hat_leather", &"item.cape_blue"]], [600, "tap", &"hero_inventory"], [620, "shot", "10_inventario"], [622, "end", ""],
	],
	"cycle": [
		[1, "calm", ""], [2, "goto", 1000.0], [5, "press", &"hero_right"], [6, "tap", &"hero_cycle_back"], [7, "tap", &"hero_cycle_back"],
		[60, "shot", "r00"], [62, "shot", "r01"], [64, "shot", "r02"], [66, "shot", "r03"], [68, "shot", "r04"], [70, "shot", "r05"], [72, "shot", "r06"], [74, "shot", "r07"], [76, "shot", "r08"], [78, "shot", "r09"], [80, "shot", "r10"], [82, "shot", "r11"],
		[90, "end", ""],
	],
	"combo": [
		[1, "calm", ""], [2, "goto", 720.0], [20, "tap", &"hero_attack"],
		[22, "shot", "c00"], [24, "shot", "c01"], [26, "shot", "c02"], [28, "shot", "c03"], [30, "shot", "c04"], [32, "shot", "c05"], [34, "shot", "c06"], [36, "shot", "c07"], [34, "tap", &"hero_attack"],
		[38, "shot", "c08"], [40, "shot", "c09"], [42, "shot", "c10"], [44, "shot", "c11"], [46, "shot", "c12"], [48, "shot", "c13"], [50, "tap", &"hero_attack"], [50, "shot", "c14"], [52, "shot", "c15"],
		[54, "shot", "c16"], [58, "shot", "c17"], [62, "shot", "c18"], [66, "shot", "c19"], [70, "shot", "c20"], [74, "shot", "c21"], [78, "shot", "c22"], [90, "shot", "c23"], [92, "end", ""],
	],
	"check": [
		[30, "shot", "parado"], [40, "press", &"hero_right"], [46, "shot", "andando"], [72, "shot", "correndo"], [80, "tap", &"hero_jump"], [92, "shot", "pulando"],
		[112, "shot", "caindo"], [130, "release", &"hero_right"], [160, "tap", &"hero_attack"], [168, "shot", "golpe1a"], [170, "shot", "golpe1b"], [174, "tap", &"hero_attack"],
		[186, "shot", "golpe2a"], [190, "shot", "golpe2b"], [196, "tap", &"hero_attack"], [212, "shot", "golpe3a"], [216, "shot", "golpe3b"], [222, "shot", "golpe3c"], [230, "tap", &"hero_weapon_3"],
		[260, "tap", &"hero_cycle_back"], [262, "tap", &"hero_cycle_back"], [264, "tap", &"hero_cycle_head"], [275, "tap", &"hero_attack"], [284, "shot", "fogo1"], [292, "tap", &"hero_attack"], [312, "tap", &"hero_attack"],
		[328, "shot", "fogo3a"], [333, "shot", "fogo3b"], [370, "tap", &"hero_dash"], [376, "shot", "dash"], [400, "tap", &"hero_jump"], [416, "tap", &"hero_attack"], [425, "shot", "ar1"], [428, "shot", "ar2"],
		[470, "tap", &"hero_inventory"], [490, "shot", "inventario"], [492, "end", ""],
	],
}

var _frame := 0
var _arena: Arena
var _folder := ""
var _events: Array = []
var _held: Array[StringName] = []


func _ready() -> void:
	seed(5)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	_folder = args[0]
	_events = SCRIPTS[args[1]].duplicate()
	_arena = preload("res://arena/arena.tscn").instantiate()
	add_child(_arena)


func _physics_process(_delta: float) -> void:
	_frame += 1
	for action: StringName in _held:
		_send(action, false)
	_held.clear()
	while not _events.is_empty() and int(_events[0][0]) <= _frame:
		var event: Array = _events.pop_front()
		_run(event[1], event[2])


func _run(command: String, argument: Variant) -> void:
	match command:
		"press": _send(argument, true)
		"release": _send(argument, false)
		"tap":
			_send(argument, true)
			_held.append(argument)
		"wear":
			for slot: EquipmentItem.Slot in EquipmentItem.Slot.values():
				_arena.hero.visual.equipment.unequip(slot)
			for id: StringName in argument:
				_arena.hero.visual.equipment.equip(ItemDatabase.get_item(id))
		"goto": _arena.hero.position.x = argument
		"calm":
			for foe: Foe in _arena.foes:
				foe.contact_damage = 0
		"shot": _shoot(argument)
		"end":
			print("quadro medio: %.2f ms" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0))
			get_tree().quit()


func _send(action: StringName, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _shoot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_folder.path_join(shot_name + ".png"))
