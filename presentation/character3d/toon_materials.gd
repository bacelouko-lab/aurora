## Troca os materiais de um modelo importado pelo toon de 2 tons com contorno.
## A textura original vira a cor base; o resto vem do shader.
class_name ToonMaterials
extends RefCounted

const TOON := preload("res://presentation/shaders/toon.gdshader")
const OUTLINE := preload("res://presentation/shaders/toon_outline.gdshader")
## Espessura do contorno no mundo, em metros.
const OUTLINE_WORLD := 0.012


## Aplica em todas as malhas abaixo de [param root]. [param world_scale] e a
## escala do modelo no mundo, para o contorno ter a mesma espessura em tudo.
static func apply(root: Node, world_scale: float) -> void:
	for mesh: MeshInstance3D in _meshes(root):
		for i: int in mesh.mesh.get_surface_count():
			var src := mesh.get_active_material(i)
			mesh.set_surface_override_material(i, make(_albedo(src), world_scale))


static func make(texture: Texture2D, world_scale: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = TOON
	if texture:
		mat.set_shader_parameter(&"albedo_texture", texture)
	var outline := ShaderMaterial.new()
	outline.shader = OUTLINE
	outline.set_shader_parameter(&"thickness", OUTLINE_WORLD / maxf(world_scale, 0.001))
	mat.next_pass = outline
	return mat


## Toon de cor solida (pecas feitas de primitivas, como o boneco de treino).
static func make_color(color: Color, world_scale: float) -> ShaderMaterial:
	var mat := make(null, world_scale)
	mat.set_shader_parameter(&"albedo_tint", color)
	return mat


static func _albedo(src: Material) -> Texture2D:
	var std := src as BaseMaterial3D
	return std.albedo_texture if std else null


static func _meshes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D and (root as MeshInstance3D).mesh:
		out.append(root as MeshInstance3D)
	for child in root.get_children():
		out.append_array(_meshes(child))
	return out
