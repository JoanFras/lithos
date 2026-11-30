// Panel de cristal esmerilado: difumina lo que hay detrás y le pone un borde de luz.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(0.04, 0.06, 0.11, 0.5);
uniform vec2 size = vec2(100.0, 100.0);
uniform float radius = 14.0;

void fragment() {
	vec3 behind = textureLod(screen_tex, SCREEN_UV, 4.0).rgb;
	vec2 px = UV * size;
	vec2 q = abs(px - size * 0.5) - (size * 0.5 - radius);
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	float a = clamp(0.5 - d, 0.0, 1.0);
	float rim = smoothstep(1.6, 0.0, abs(d + 0.8));
	vec3 col = mix(behind * 0.8, tint.rgb, tint.a);
	col += vec3(0.05) * (1.0 - UV.y);
	col += vec3(0.22) * rim * (0.55 + 0.45 * (1.0 - UV.y));
	COLOR = vec4(col, a);
}
