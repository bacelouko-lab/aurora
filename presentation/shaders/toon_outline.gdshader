// Contorno por casco invertido: desenha as costas do modelo um pouco inflado.
// Marrom-escuro, nunca preto puro. Espessura em metros, constante no mundo.
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_opaque;

uniform vec4 outline_color : source_color = vec4(0.23, 0.13, 0.08, 1.0);
uniform float thickness : hint_range(0.0, 0.05) = 0.008;

void vertex() {
	VERTEX += NORMAL * thickness;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
