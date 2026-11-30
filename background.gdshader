// Fondos vivos: cinco escenarios procedurales con fundido entre ellos.
shader_type canvas_item;

uniform float scene_a = 0.0;
uniform float scene_b = 0.0;
uniform float mix_t = 0.0;
uniform float aspect = 1.7778;
uniform vec2 res = vec2(800.0, 450.0);
uniform float T = 0.0;       // tiempo propio: corre más rápido en niveles altos
uniform float pulse = 0.0;   // destello al completar líneas
uniform float danger = 0.0;  // viñeta roja cuando la pila llega arriba

float h(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float n(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 m = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6));
	for (int i = 0; i < 6; i++) { v += a * n(p); p = m * p; a *= 0.5; }
	return v;
}
float stars(vec2 p, float d) {
	vec2 g = floor(p * d);
	vec2 f = fract(p * d) - 0.5;
	float r = h(g);
	vec2 o = vec2(h(g + 1.3), h(g + 7.1)) - 0.5;
	return step(0.982, r) * smoothstep(0.14, 0.0, length(f - o * 0.6)) * (0.55 + 0.45 * sin(T * 2.5 + r * 90.0));
}

vec3 nebula(vec2 p) {
	float t = T * 0.015;
	vec2 q = vec2(fbm(p * 1.5 + t), fbm(p * 1.5 + vec2(5.2, 1.3) - t));
	float f = fbm(p * 1.8 + q * 2.2);
	vec3 c = vec3(0.01, 0.01, 0.03);
	c = mix(c, vec3(0.38, 0.05, 0.45), smoothstep(0.3, 0.8, f));
	c = mix(c, vec3(0.05, 0.35, 0.75), smoothstep(0.45, 0.95, q.y * f * 1.7));
	c += vec3(1.0, 0.65, 0.45) * pow(f, 6.0) * 1.6;
	return c + stars(p + t * 0.1, 60.0) * vec3(0.9, 0.95, 1.0) + stars(p, 150.0) * 0.5;
}

vec3 aurora(vec2 p) {
	vec3 c = mix(vec3(0.0, 0.05, 0.09), vec3(0.01, 0.02, 0.06), smoothstep(-0.4, 0.5, p.y));
	c += stars(p, 90.0) * 0.8 * smoothstep(-0.1, 0.4, p.y);
	for (int i = 0; i < 4; i++) {
		float fi = float(i);
		float y0 = 0.1 + 0.07 * fi + 0.08 * sin(p.x * 1.7 + T * 0.12 + fi * 1.3) + 0.05 * fbm(vec2(p.x * 2.0 + T * 0.05, fi));
		float d = p.y - y0;
		float curtain = smoothstep(0.0, 0.03, d) * exp(-d * 6.0) * (0.35 + 0.9 * fbm(vec2(p.x * 9.0 + fi * 3.0 + T * 0.15, d * 2.0)));
		c += mix(vec3(0.1, 1.0, 0.5), vec3(0.6, 0.2, 1.0), fi / 3.0) * curtain * 0.5;
	}
	float m = -0.2 + 0.1 * fbm(vec2(p.x * 2.5, 1.0)) + 0.03 * n(vec2(p.x * 14.0, 3.0));
	vec3 rock = vec3(0.004, 0.008, 0.012) + vec3(0.0, 0.02, 0.015) * smoothstep(m - 0.15, m, p.y);
	return mix(c, rock, smoothstep(m + 0.004, m - 0.004, p.y));
}

vec3 sunset(vec2 p) {
	float hz = -0.05;
	vec2 sp = vec2(0.0, 0.06);
	vec3 sky = mix(vec3(1.0, 0.55, 0.25), vec3(0.3, 0.13, 0.35), smoothstep(hz, 0.3, p.y));
	sky = mix(sky, vec3(0.04, 0.04, 0.13), smoothstep(0.25, 0.6, p.y));
	float sd = length(p - sp);
	sky += vec3(1.0, 0.85, 0.6) * smoothstep(0.075, 0.07, sd) + vec3(1.0, 0.5, 0.2) * exp(-sd * 5.0) * 0.6;
	float cl = fbm(vec2(p.x * 2.0 + T * 0.01, p.y * 7.0));
	sky = mix(sky, vec3(0.75, 0.32, 0.32), smoothstep(0.55, 0.8, cl) * smoothstep(hz, 0.25, p.y) * 0.75);
	if (p.y > hz) { return sky; }
	float dep = 1.0 / (hz - p.y + 0.02);
	vec2 wp = vec2(p.x * dep * 0.6, dep * 0.8 + T * 0.25);
	float w = fbm(wp * 2.0) + 0.5 * n(wp * 8.0 + T);
	vec3 sea = mix(vec3(0.02, 0.04, 0.09), vec3(0.2, 0.12, 0.2), smoothstep(-0.55, hz, p.y));
	sea += vec3(1.0, 0.6, 0.3) * exp(-abs(p.x - sp.x) * 6.0) * smoothstep(0.45, 0.8, w) * smoothstep(-0.7, hz, p.y) * 1.3;
	return sea + vec3(1.0, 0.5, 0.3) * 0.12 * smoothstep(-0.25, hz, p.y);
}

float caustic(vec2 uv) {
	vec2 p = mod(uv * 6.28318, 6.28318) - 250.0;
	vec2 i = p;
	float c = 1.0;
	for (int k = 0; k < 5; k++) {
		float t = T * 0.3 * (1.0 - 3.5 / float(k + 1));
		i = p + vec2(cos(t - i.x) + sin(t + i.y), sin(t - i.y) + cos(t + i.x));
		c += 1.0 / length(vec2(p.x / (sin(i.x + t) / 0.005), p.y / (cos(i.y + t) / 0.005)));
	}
	c /= 5.0;
	c = 1.17 - pow(c, 1.4);
	return pow(abs(c), 8.0);
}

vec3 abyss(vec2 p) {
	vec3 c = mix(vec3(0.0, 0.02, 0.06), vec3(0.0, 0.28, 0.42), smoothstep(-0.6, 0.6, p.y));
	c += vec3(0.3, 0.8, 1.0) * caustic(p * 0.7) * 0.45 * smoothstep(-0.5, 0.5, p.y);
	float r = pow(max(0.0, sin(p.x * 6.0 + p.y * 2.5 + sin(T * 0.15) * 2.0) * 0.5 + 0.5), 7.0)
		* smoothstep(-0.6, 0.6, p.y) * (0.6 + 0.4 * n(vec2(p.x * 3.0, T * 0.3)));
	c += vec3(0.4, 0.8, 1.0) * r * 0.16;
	vec2 b = p * 7.0;
	b.y -= T * 0.45;
	vec2 id = floor(b);
	vec2 f = fract(b) - 0.5;
	float rh = h(id);
	f.x += 0.25 * sin(T + rh * 20.0);
	float l = length(f);
	c += vec3(0.6, 0.9, 1.0) * step(0.86, rh) * (smoothstep(0.07, 0.055, l) - smoothstep(0.05, 0.03, l) * 0.7) * 0.5;
	return c;
}

vec3 city(vec2 p) {
	vec3 c = mix(vec3(0.02, 0.02, 0.05), vec3(0.09, 0.04, 0.11), smoothstep(0.5, -0.5, p.y));
	for (int i = 0; i < 36; i++) {
		float fi = float(i);
		vec2 pos = vec2(h(vec2(fi, 1.0)) * 2.6 - 1.3, h(vec2(fi, 2.0)) * 1.1 - 0.6);
		pos.x += sin(T * 0.05 + fi) * 0.05;
		float sz = 0.03 + 0.09 * h(vec2(fi, 3.0));
		vec3 col = mix(vec3(1.0, 0.55, 0.2), vec3(0.2, 0.6, 1.0), h(vec2(fi, 4.0)));
		if (h(vec2(fi, 5.0)) > 0.75) { col = vec3(1.0, 0.25, 0.55); }
		float d = length(p - pos);
		float a = smoothstep(sz, sz * 0.86, d) * (0.35 + 0.3 * smoothstep(sz * 0.55, sz, d));
		c += col * a * 0.33 * (0.8 + 0.2 * sin(T * 0.6 + fi * 7.0));
	}
	float cx = floor(p.x * 80.0);
	float rh = h(vec2(cx, 7.0));
	float y = fract(p.y * 1.3 + T * (1.1 + rh) + rh * 10.0);
	c += vec3(0.6, 0.7, 0.9) * step(0.55, rh) * smoothstep(0.0, 0.08, y) * smoothstep(0.22, 0.08, y)
		* smoothstep(0.2, 0.0, abs(fract(p.x * 80.0) - 0.5)) * 0.12;
	return c;
}

vec3 scene(float id, vec2 p) {
	if (id < 0.5) { return nebula(p); }
	if (id < 1.5) { return aurora(p); }
	if (id < 2.5) { return sunset(p); }
	if (id < 3.5) { return abyss(p); }
	return city(p);
}

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * aspect, 0.5 - UV.y);
	vec3 c;
	if (mix_t < 0.001) { c = scene(scene_a, p); }
	else if (mix_t > 0.999) { c = scene(scene_b, p); }
	else { c = mix(scene(scene_a, p), scene(scene_b, p), mix_t); }
	c *= 1.0 + pulse * 0.6;
	c *= 1.0 - 0.5 * pow(length(UV - 0.5) * 1.25, 2.0);
	c = mix(c, vec3(0.55, 0.02, 0.06), danger * smoothstep(0.3, 0.75, length(UV - 0.5)) * 0.75);
	c += (h(UV * res + fract(T * 7.0) * 100.0) - 0.5) * 0.008;
	COLOR = vec4(max(c, vec3(0.0)), 1.0);
}
