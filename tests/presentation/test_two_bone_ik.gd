extends GutTest
## IK de dois ossos: alcanca o alvo, respeita o lado da dobra e estica no limite.


func _end(root: Vector2, a: PackedFloat32Array, l1: float, l2: float) -> Vector2:
	return root + Vector2.from_angle(a[0]) * l1 + Vector2.from_angle(a[1]) * l2


func test_reaches_target_inside_range() -> void:
	var root := Vector2(0, -140)
	var target := Vector2(10, -80)
	var a := TwoBoneIk.solve(root, target, 34.0, 36.0, -1.0)
	assert_almost_eq(_end(root, a, 34.0, 36.0).distance_to(target), 0.0, 0.05)


func test_knee_bends_forward_and_elbow_backward() -> void:
	var root := Vector2.ZERO
	var target := Vector2(0, 50)   # membro apontando para baixo
	var knee := TwoBoneIk.joint_position(root, TwoBoneIk.solve(root, target, 34.0, 36.0, -1.0)[0], 34.0)
	var elbow := TwoBoneIk.joint_position(root, TwoBoneIk.solve(root, target, 34.0, 36.0, 1.0)[0], 34.0)
	assert_gt(knee.x, 0.0, "joelho vai para a frente (+x)")
	assert_lt(elbow.x, 0.0, "cotovelo vai para tras (-x)")


func test_out_of_reach_stretches_toward_target() -> void:
	var root := Vector2.ZERO
	var a := TwoBoneIk.solve(root, Vector2(500, 0), 40.0, 50.0, 1.0)
	var end := _end(root, a, 40.0, 50.0)
	assert_almost_eq(end.y, 0.0, 0.5)
	assert_almost_eq(end.x, 90.0, 0.5)
