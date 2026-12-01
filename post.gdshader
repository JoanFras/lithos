// Postprocesado de toda la pantalla: onda de choque, aberración cromática, gradación de color
// propia de cada estilo, líneas de escaneo, grano y viñeta.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint = vec3(1.0);
uniform vec3 lift = vec3(0.0);          // color que se suma en las sombras
uniform float saturation = 1.0;
uniform float contrast = 1.0;
uniform float aberration = 0.0;         // separación de canales en los bordes
uniform float scanlines = 0.0;
uniform float grain = 0.02;
uniform float aspect = 1.7778;
uniform float time = 0.0;
uniform vec2 shock_center = vec2(0.5);
uniform float shock_t = 2.0;            // 0..1 mientras dura; fuera de rango = apagada
uniform float shock_strength = 0.02;

void fragment() {
	vec2 uv = SCREEN_UV;
	if (shock_t < 1.0) {
		vec2 d = (uv - shock_center) * vec2(aspect, 1.0);
		float r = length(d);
		float ring = shock_t * 0.75;
		float k = smoothstep(0.07, 0.0, abs(r - ring)) * (1.0 - shock_t);
		uv -= d / max(r, 0.0001) / vec2(aspect, 1.0) * k * shock_strength;
	}
	vec2 dir = (uv - 0.5) * aberration;
	vec3 c;
	c.r = texture(screen_tex, uv + dir).r;
	c.g = texture(screen_tex, uv).g;
	c.b = texture(screen_tex, uv - dir).b;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	c = c * tint + lift * (1.0 - clamp(l, 0.0, 1.0));
	c *= 1.0 - scanlines * (0.5 + 0.5 * sin(SCREEN_UV.y / SCREEN_PIXEL_SIZE.y * 3.14159));
	float g = fract(sin(dot(SCREEN_UV * 1000.0 + time * 37.0, vec2(12.9898, 78.233))) * 43758.5453);
	c += (g - 0.5) * grain;
	vec2 v = SCREEN_UV - 0.5;
	c *= 1.0 - dot(v, v) * 0.5;
	COLOR = vec4(max(c, vec3(0.0)), 1.0);
}
