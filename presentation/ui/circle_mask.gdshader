// Recorta a imagem num circulo (retrato e pocoes do HUD).
// Com fundo (bg_color.a = 1) preenche o transparente; sem fundo, so recorta.
shader_type canvas_item;

uniform vec4 bg_color = vec4(0.62, 0.80, 0.95, 1.0);
uniform float radius = 0.42;

void fragment() {
	float r = length(UV - vec2(0.5));
	float mask = 1.0 - smoothstep(radius - 0.02, radius, r);
	vec4 c = COLOR;
	if (bg_color.a > 0.5) {
		c = vec4(mix(bg_color.rgb, c.rgb, c.a), 1.0);
	}
	c.a *= mask;
	COLOR = c;
}
