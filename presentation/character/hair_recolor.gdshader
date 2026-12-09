// Recolore o cabelo (arte castanha) para outra paleta de 3 tons, pela luminancia.
// Contorno escuro fica como esta. Art Bible: castanho, loiro mel, preto azulado.
shader_type canvas_item;

uniform bool enabled = false;
uniform vec3 shadow_color = vec3(0.30, 0.17, 0.10);
uniform vec3 mid_color = vec3(0.55, 0.33, 0.18);
uniform vec3 light_color = vec3(0.80, 0.55, 0.35);
uniform float outline_below = 0.13;

void fragment() {
	// COLOR ja vem como textura x modulate.
	vec4 c = COLOR;
	if (enabled) {
		float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
		if (lum > outline_below) {
			float t = clamp((lum - outline_below) / (0.55 - outline_below), 0.0, 1.0);
			vec3 col = t < 0.5 ? mix(shadow_color, mid_color, t * 2.0) : mix(mid_color, light_color, (t - 0.5) * 2.0);
			c.rgb = col;
		}
	}
	COLOR = c;
}
