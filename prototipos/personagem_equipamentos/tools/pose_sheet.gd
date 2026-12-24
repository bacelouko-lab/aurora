## Ferramenta: monta uma folha com varias poses e equipamentos e salva em PNG.
## Uso: godot --path . res://tools/pose_sheet.tscn -- saida.png [zoom]
extends Node2D

const SHOTS: Array[Array] = [
	["idle", 0.0, [&"item.sword_short"]],
	["run", 0.0, [&"item.sword_short", &"item.cape_red"]],
	["run", 0.25, [&"item.dagger_simple", &"item.hat_leather", &"item.backpack_adventurer"]],
	["run", 0.5, [&"item.sword_fire", &"item.helm_knight", &"item.cape_blue"]],
	["run", 0.75, [&"item.sword_short", &"item.wings_feather"]],
	["jump", 0.2, [&"item.sword_short", &"item.wings_feather", &"item.helm_knight"]],
	["fall", 0.2, [&"item.sword_fire", &"item.hat_leather", &"item.cape_red"]],
	["dash", 0.1, [&"item.dagger_simple", &"item.cape_blue"]],
	["hurt", 0.1, [&"item.sword_short", &"item.backpack_adventurer"]],
	["idle", 0.6, [&"item.dagger_simple", &"item.hat_leather", &"item.backpack_adventurer"]],
	["idle", 0.6, [&"item.sword_fire", &"item.helm_knight", &"item.cape_red"]],
	["idle", 0.6, [&"item.sword_short", &"item.wings_feather"]],
	["a0", 0.07, [&"item.sword_short", &"item.cape_red"]],
	["a0", 0.12, [&"item.sword_short", &"item.cape_red"]],
	["a0", 0.15, [&"item.sword_short", &"item.cape_red"]],
	["a0", 0.25, [&"item.sword_short", &"item.cape_red"]],
	["a1", 0.07, [&"item.dagger_simple", &"item.hat_leather"]],
	["a1", 0.12, [&"item.dagger_simple", &"item.hat_leather"]],
	["a1", 0.15, [&"item.dagger_simple", &"item.hat_leather"]],
	["a1", 0.25, [&"item.dagger_simple", &"item.hat_leather"]],
	["a2", 0.02, [&"item.sword_fire", &"item.helm_knight"]],
	["a2", 0.16, [&"item.sword_fire", &"item.helm_knight"]],
	["a2", 0.27, [&"item.sword_fire", &"item.helm_knight"]],
	["a2", 0.42, [&"item.sword_fire", &"item.helm_knight"]],
	["air", 0.07, [&"item.sword_short", &"item.backpack_adventurer"]],
	["air", 0.16, [&"item.sword_short", &"item.backpack_adventurer"]],
	["air", 0.27, [&"item.sword_short", &"item.backpack_adventurer"]],
	["idle", 0.0, []],
	["idle", 0.6, [&"item.sword_wood", &"item.headband_beginner"]],
	["idle", 0.6, [&"item.club_simple", &"item.leather_cap", &"item.cape_tattered"]],
	["idle", 0.6, [&"item.axe_hand", &"item.hat_wizard", &"item.quiver_leather"]],
	["idle", 0.6, [&"item.sword_crystal", &"item.cap_slime", &"item.wings_bat"]],
	["run", 0.0, [&"item.axe_hand", &"item.headband_beginner", &"item.quiver_leather"]],
	["run", 0.5, [&"item.sword_crystal", &"item.hat_wizard", &"item.cape_tattered"]],
	["jump", 0.2, [&"item.club_simple", &"item.cap_slime", &"item.wings_bat"]],
	["fall", 0.2, [&"item.sword_wood", &"item.leather_cap", &"item.quiver_leather"]],
	["a0", 0.07, [&"item.axe_hand", &"item.headband_beginner", &"item.cape_tattered"]],
	["a0", 0.15, [&"item.axe_hand", &"item.headband_beginner", &"item.cape_tattered"]],
	["a1", 0.15, [&"item.club_simple", &"item.cap_slime", &"item.quiver_leather"]],
	["a2", 0.27, [&"item.sword_crystal", &"item.hat_wizard", &"item.wings_bat"]],
]


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var first := int(args[1])
	var count := int(args[2])
	var columns := int(args[3])
	var zoom := float(args[4])
	RenderingServer.set_default_clear_color(Color("b9dcea"))
	for i: int in count:
		_spawn(SHOTS[first + i], Vector2((i % columns + 0.5) * 1280.0 / columns, (i / columns + 1) * 235.0 * zoom + 10), zoom)
	for _i: int in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(args[0])
	get_tree().quit()


func _spawn(shot: Array, at: Vector2, zoom: float) -> void:
	var visual: PaperDoll = preload("res://character/paper_doll.tscn").instantiate()
	add_child(visual)
	visual.position = at
	visual.scale = Vector2.ONE * zoom
	var kind: String = shot[0]
	var velocity := Vector2.ZERO
	match kind:
		"run": velocity = Vector2(400, 0)
		"jump": velocity = Vector2(200, -500)
		"fall": velocity = Vector2(200, 600)
		"dash": velocity = Vector2(1000, 0)
	for id: StringName in shot[2]:
		visual.equipment.equip(ItemDatabase.get_item(id))
	var motion := RigMotion.new(velocity, kind in ["idle", "run", "dash", "hurt", "a0", "a1", "a2"])
	for _i: int in 60:
		visual.rig.apply_pose(_pose(kind, shot[1]))
		visual.rig.update_secondary(0.016, motion)
		visual.equipment.tick(0.016, motion)
	if kind.begins_with("a"):
		visual.rig.expression = HeadPart.Mood.FIERCE
	elif kind == "hurt":
		visual.rig.expression = HeadPart.Mood.HURT


func _pose(kind: String, t: float) -> DollPose:
	match kind:
		"run": return PoseLibrary.run(t, 1.0)
		"jump": return PoseLibrary.jump(t)
		"fall": return PoseLibrary.fall(t)
		"dash": return PoseLibrary.dash(t)
		"hurt": return PoseLibrary.hurt(t)
		"air": return AttackLibrary.air().sample(t)
		"a0", "a1", "a2": return AttackLibrary.combo()[int(kind[1])].sample(t)
	return PoseLibrary.idle(t)
