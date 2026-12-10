## Gera o BoneMap do esqueleto padrao do Mixamo para o perfil humanoide do
## Godot. Com ele, corpo e animacoes importam com o mesmo esqueleto
## ("GeneralSkeleton") e o Rest Fixer acerta poses de repouso diferentes.
## Uso: godot --headless --script res://tools/make_mixamo_bone_map.gd
extends SceneTree

const OUT := "res://assets/models/characters/mixamo_bone_map.tres"
const BASE := {
	"Hips": "Hips", "Spine": "Spine", "Chest": "Spine1", "UpperChest": "Spine2",
	"Neck": "Neck", "Head": "Head",
}
const SIDE := {
	"Shoulder": "Shoulder", "UpperArm": "Arm", "LowerArm": "ForeArm", "Hand": "Hand",
	"UpperLeg": "UpLeg", "LowerLeg": "Leg", "Foot": "Foot", "Toes": "ToeBase",
	"ThumbMetacarpal": "HandThumb1", "ThumbProximal": "HandThumb2", "ThumbDistal": "HandThumb3",
	"IndexProximal": "HandIndex1", "IndexIntermediate": "HandIndex2", "IndexDistal": "HandIndex3",
	"MiddleProximal": "HandMiddle1", "MiddleIntermediate": "HandMiddle2", "MiddleDistal": "HandMiddle3",
	"RingProximal": "HandRing1", "RingIntermediate": "HandRing2", "RingDistal": "HandRing3",
	"LittleProximal": "HandPinky1", "LittleIntermediate": "HandPinky2", "LittleDistal": "HandPinky3",
}


func _initialize() -> void:
	var map := BoneMap.new()
	map.profile = SkeletonProfileHumanoid.new()
	for k: String in BASE:
		map.set_skeleton_bone_name(StringName(k), StringName("mixamorig_" + BASE[k]))
	for side: String in ["Left", "Right"]:
		for k: String in SIDE:
			map.set_skeleton_bone_name(StringName(side + k), StringName("mixamorig_%s%s" % [side, SIDE[k]]))
	print("salvo: ", ResourceSaver.save(map, OUT))
	quit()
