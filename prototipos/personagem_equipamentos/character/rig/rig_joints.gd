## Esqueleto resolvido de um quadro: posicao de cada junta e transformacao dos
## ossos e pontos de encaixe, tudo no espaco do personagem (pes na origem).
class_name RigJoints
extends RefCounted

const HIP_REST := Vector2(0, -67)
const UPPER_ARM := 20.0
const FOREARM := 21.0
const THIGH := 29.0
const SHIN := 28.0

var hip: Vector2
var torso: Transform2D
var head: Transform2D
var shoulder_f: Vector2
var shoulder_b: Vector2
var elbow_f: Vector2
var elbow_b: Vector2
var hand_f: Vector2
var hand_b: Vector2
var thigh_f: Vector2
var thigh_b: Vector2
var knee_f: Vector2
var knee_b: Vector2
var ankle_f: Vector2
var ankle_b: Vector2
var foot_f_rot: float
var foot_b_rot: float
## Pontos de encaixe.
var weapon_socket: Transform2D
var head_socket: Transform2D
var back_socket: Transform2D


static func solve(pose: DollPose) -> RigJoints:
	var j := RigJoints.new()
	j.hip = HIP_REST + pose.hip
	j.torso = Transform2D(deg_to_rad(pose.lean), j.hip)
	j.head = Transform2D(deg_to_rad(pose.head), j.torso * Vector2(2, -45) + pose.head_offset)
	j._solve_arms(pose)
	j._solve_legs(pose)
	j.weapon_socket = Transform2D(deg_to_rad(pose.weapon), j.hand_f)
	j.head_socket = j.head
	j.back_socket = j.torso * Transform2D(0.0, Vector2(-11, -34))
	return j


func _solve_arms(pose: DollPose) -> void:
	shoulder_f = torso * Vector2(-7, -38)
	shoulder_b = torso * Vector2(9, -38)
	var reach := UPPER_ARM + FOREARM - 0.6
	hand_f = shoulder_f + pose.hand_f.limit_length(reach)
	hand_b = shoulder_b + pose.hand_b.limit_length(reach)
	elbow_f = Ink.two_bone(shoulder_f, hand_f, UPPER_ARM, FOREARM, 1.0)
	elbow_b = Ink.two_bone(shoulder_b, hand_b, UPPER_ARM, FOREARM, 1.0)


func _solve_legs(pose: DollPose) -> void:
	var pelvis := Transform2D(deg_to_rad(pose.lean * 0.4), hip)
	thigh_f = pelvis * Vector2(-5, 3)
	thigh_b = pelvis * Vector2(6, 2)
	var reach := THIGH + SHIN - 0.4
	ankle_f = thigh_f + (pose.foot_f - thigh_f).limit_length(reach)
	ankle_b = thigh_b + (pose.foot_b - thigh_b).limit_length(reach)
	knee_f = Ink.two_bone(thigh_f, ankle_f, THIGH, SHIN, -1.0)
	knee_b = Ink.two_bone(thigh_b, ankle_b, THIGH, SHIN, -1.0)
	foot_f_rot = deg_to_rad(pose.foot_f_rot)
	foot_b_rot = deg_to_rad(pose.foot_b_rot)
