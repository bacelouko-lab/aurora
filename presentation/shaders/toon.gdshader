// Toon de 2 tons: a cor da textura vira base; a luz decide so entre "luz" e
// "sombra" (com uma borda curta e suave). A sombra puxa para um tom quente,
// nunca cinza, para combinar com a paleta terrosa do Mapa 1.
shader_type spatial;
render_mode specular_disabled, ambient_light_disabled;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, hint_default_white;
uniform vec4 albedo_tint : source_color = vec4(1.0);
uniform vec4 shadow_tint : source_color = vec4(0.78, 0.64, 0.58, 1.0);
uniform float threshold : hint_range(-1.0, 1.0) = 0.05;
uniform float softness : hint_range(0.0, 0.5) = 0.04;
uniform vec4 rim_color : source_color = vec4(1.0, 0.93, 0.80, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.25;
uniform float rim_width : hint_range(0.0, 1.0) = 0.35;
// Piscar branco ao levar golpe (0 = normal, 1 = branco).
uniform float flash : hint_range(0.0, 1.0) = 0.0;


void fragment() {
	vec3 base_color = (texture(albedo_texture, UV) * albedo_tint).rgb;
	ALBEDO = base_color;
	float rim = smoothstep(1.0 - rim_width, 1.0, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0));
	EMISSION = base_color * shadow_tint.rgb + rim_color.rgb * rim * rim_strength * base_color;
	EMISSION = mix(EMISSION, vec3(1.0, 0.97, 0.9), flash);
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	float lit = smoothstep(threshold - softness, threshold + softness, ndotl) * ATTENUATION;
	// O Godot multiplica DIFFUSE_LIGHT pelo ALBEDO: aqui so entra o quanto clareia.
	DIFFUSE_LIGHT += (vec3(1.0) - shadow_tint.rgb) * lit * LIGHT_COLOR / PI;
}
