## Rastro da lamina: uma fita entre a base e a ponta da arma nos ultimos
## quadros, clara no centro e sumindo nas pontas. So desenha enquanto ligado.
class_name SwordTrail3D
extends MeshInstance3D

const SAMPLES := 14
const LIFE := 0.2

var color := Color(0.88, 0.96, 1.0)
var emitting := false
var source: Callable          # devolve PackedVector3Array [base, ponta]
var _points: Array = []       # [base, ponta, idade]
var _mesh := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = false
	material_override = mat


func _process(delta: float) -> void:
	for p: Array in _points:
		p[2] = float(p[2]) + delta
	_points = _points.filter(func(p: Array) -> bool: return float(p[2]) < LIFE)
	if emitting and source.is_valid():
		var pts: PackedVector3Array = source.call()
		if pts.size() == 2:
			_points.push_front([pts[0], pts[1], 0.0])
			if _points.size() > SAMPLES:
				_points.pop_back()
	_draw()


func _draw() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p: Array in _points:
		var fade := 1.0 - float(p[2]) / LIFE
		_mesh.surface_set_color(Color(color.r, color.g, color.b, 0.05 * fade))
		_mesh.surface_add_vertex(p[0] as Vector3)
		_mesh.surface_set_color(Color(color.r, color.g, color.b, 0.9 * fade))
		_mesh.surface_add_vertex(p[1] as Vector3)
	_mesh.surface_end()
