// Fondos vivos: ocho escenas procedurales con detalles animados y fundido entre ellas.
// Coordenadas: p.x en [-aspect/2, aspect/2], p.y en [-0.5, 0.5] (arriba positivo).
// El pozo y los paneles tapan el centro, así que los detalles van sobre todo en las columnas exteriores.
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
	for (int i = 0; i < 5; i++) { v += a * n(p); p = m * p; a *= 0.5; }
	return v;
}
float stars(vec2 p, float d) {
	vec2 g = floor(p * d);
	vec2 f = fract(p * d) - 0.5;
	float r = h(g);
	vec2 o = vec2(h(g + 1.3), h(g + 7.1)) - 0.5;
	return step(0.982, r) * smoothstep(0.14, 0.0, length(f - o * 0.6)) * (0.55 + 0.45 * sin(T * 2.5 + r * 90.0));
}
float sbox(vec2 p, vec2 b) {
	vec2 d = abs(p) - b;
	return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0);
}
float sseg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float k = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * k);
}
float stri(vec2 p, vec2 p0, vec2 p1, vec2 p2) {
	vec2 e0 = p1 - p0; vec2 e1 = p2 - p1; vec2 e2 = p0 - p2;
	vec2 v0 = p - p0; vec2 v1 = p - p1; vec2 v2 = p - p2;
	vec2 q0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
	vec2 q1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
	vec2 q2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
	float s = sign(e0.x * e2.y - e0.y * e2.x);
	vec2 d = min(min(vec2(dot(q0, q0), s * (v0.x * e0.y - v0.y * e0.x)),
		vec2(dot(q1, q1), s * (v1.x * e1.y - v1.y * e1.x))),
		vec2(dot(q2, q2), s * (v2.x * e2.y - v2.y * e2.x)));
	return -sqrt(d.x) * sign(d.y);
}
float sell(vec2 p, vec2 r) {
	return (length(p / r) - 1.0) * min(r.x, r.y);
}
float fill(float d) {
	return smoothstep(0.0025, -0.0025, d);
}

// ---------- 0 · Lo-fi nocturno: ventana con lluvia, ciudad, gato y planta ----------
vec3 lofi(vec2 p) {
	vec2 lamp = vec2(-0.85, 0.2);
	vec3 c = vec3(0.08, 0.05, 0.07) + vec3(0.4, 0.2, 0.09) * exp(-length(p - lamp) * 2.4);
	vec2 wc = vec2(0.0, 0.08);
	float win = sbox(p - wc, vec2(0.8, 0.36));
	if (win < 0.0) {
		vec3 o = mix(vec3(0.2, 0.09, 0.24), vec3(0.04, 0.05, 0.14), smoothstep(-0.2, 0.45, p.y));
		o += stars(p, 70.0) * 0.4 * smoothstep(0.1, 0.4, p.y);
		// edificios con ventanas que se encienden y apagan
		float bx = floor((p.x + 3.0) * 7.0);
		float bh = -0.16 + 0.26 * h(vec2(bx, 3.0));
		if (p.y < bh) {
			o = vec3(0.03, 0.03, 0.07);
			vec2 g = vec2((p.x + 3.0) * 7.0 * 5.0, p.y * 45.0);
			vec2 wid = floor(g);
			vec2 wf = fract(g);
			float lit = step(0.6, h(wid + floor(T * 0.08 + h(wid) * 10.0)));
			float wm = step(0.25, wf.x) * step(wf.x, 0.75) * step(0.3, wf.y) * step(wf.y, 0.75);
			o += mix(vec3(1.0, 0.72, 0.4), vec3(0.6, 0.75, 1.0), h(wid + 2.0)) * lit * wm * 0.5;
		}
		// luces desenfocadas
		for (int i = 0; i < 12; i++) {
			float fi = float(i);
			vec2 bp = vec2(h(vec2(fi, 1.0)) * 1.6 - 0.8, h(vec2(fi, 2.0)) * 0.3 - 0.22);
			float sz = 0.02 + 0.035 * h(vec2(fi, 3.0));
			vec3 col = mix(vec3(1.0, 0.55, 0.3), vec3(0.4, 0.6, 1.0), h(vec2(fi, 4.0)));
			o += col * smoothstep(sz, sz * 0.75, length(p - bp)) * 0.22 * (0.8 + 0.2 * sin(T + fi));
		}
		// gotas fijas en el cristal
		vec2 g2 = (p - wc) * 34.0;
		vec2 id = floor(g2);
		vec2 f = fract(g2) - 0.5;
		float rh = h(id);
		if (rh > 0.72) {
			vec2 off = (vec2(h(id + 3.1), h(id + 5.7)) - 0.5) * 0.5;
			float r = 0.1 + 0.16 * h(id + 9.0);
			float dd = length(f - off);
			o = mix(o, o * 1.5 + vec3(0.04, 0.04, 0.07), smoothstep(r, r * 0.6, dd) * 0.8);
			o += vec3(0.8, 0.85, 1.0) * smoothstep(r * 0.5, 0.0, length(f - off - vec2(-r * 0.3, r * 0.3))) * 0.3;
		}
		// gotas que resbalan dejando un rastro
		float colx = floor(p.x * 16.0);
		float ch = h(vec2(colx, 11.0));
		if (ch > 0.55) {
			float yy = 0.44 - fract(T * 0.05 * (0.5 + ch) + ch) * 0.8;
			float xx = (colx + 0.5) / 16.0 + 0.006 * sin(p.y * 40.0 + ch * 6.0);
			o += vec3(0.75, 0.82, 1.0) * smoothstep(0.011, 0.005, length((p - vec2(xx, yy)) * vec2(1.0, 0.75))) * 0.55;
			o += vec3(0.5, 0.6, 0.85) * smoothstep(0.003, 0.0, abs(p.x - xx)) * step(yy, p.y) * smoothstep(yy + 0.22, yy, p.y) * 0.15;
		}
		c = o;
		if (min(abs(p.x - wc.x) - 0.007, abs(p.y - 0.14) - 0.007) < 0.0) {
			c = vec3(0.13, 0.08, 0.07);
		}
	}
	c = mix(c, vec3(0.17, 0.1, 0.08), fill(abs(win) - 0.016));
	// alféizar
	vec3 wood = vec3(0.22, 0.13, 0.09) + vec3(0.3, 0.14, 0.05) * exp(-length(p - lamp) * 2.0);
	c = mix(c, wood, fill(sbox(p - vec2(0.0, -0.3), vec2(0.86, 0.025))));
	// gato sentado a la izquierda, mueve la cola
	vec2 cp = p - vec2(-0.7, -0.24);
	float cat = sell(cp - vec2(0.0, 0.0), vec2(0.045, 0.04));
	cat = min(cat, length(cp - vec2(0.02, 0.055)) - 0.025);
	cat = min(cat, stri(cp, vec2(0.0, 0.07), vec2(0.015, 0.072), vec2(0.004, 0.1)));
	cat = min(cat, stri(cp, vec2(0.025, 0.072), vec2(0.042, 0.068), vec2(0.04, 0.098)));
	float sw = sin(T * 1.3) * 0.02;
	cat = min(cat, sseg(cp, vec2(-0.04, -0.02), vec2(-0.08, -0.025 + sw)) - 0.007);
	cat = min(cat, sseg(cp, vec2(-0.08, -0.025 + sw), vec2(-0.085 + sw, 0.025 + sw)) - 0.006);
	c = mix(c, vec3(0.015, 0.012, 0.02), fill(cat));
	// ojos del gato que parpadean
	float blink = step(0.06, fract(T * 0.17));
	c += vec3(0.9, 0.8, 0.2) * blink * (smoothstep(0.005, 0.002, length(cp - vec2(0.012, 0.058))) + smoothstep(0.005, 0.002, length(cp - vec2(0.03, 0.058))));
	// planta en maceta a la derecha
	vec2 pp = p - vec2(0.72, -0.24);
	float pot = stri(pp, vec2(-0.04, 0.02), vec2(0.04, 0.02), vec2(0.0, -0.05));
	pot = min(pot, sbox(pp - vec2(0.0, -0.025), vec2(0.028, 0.03)));
	c = mix(c, vec3(0.35, 0.16, 0.1), fill(pot));
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		float ang = -1.2 + fk * 0.48 + 0.04 * sin(T * 0.8 + fk);
		vec2 dir = vec2(sin(ang), cos(ang));
		vec2 q = pp - vec2(0.0, 0.02) - dir * 0.05;
		vec2 qr = vec2(dot(q, vec2(dir.y, -dir.x)), dot(q, dir));
		c = mix(c, vec3(0.08, 0.2, 0.1) + vec3(0.1, 0.12, 0.04) * exp(-length(p - lamp) * 1.5), fill(sell(qr, vec2(0.014, 0.05))));
	}
	// taza humeante en el alféizar
	vec2 mg = p - vec2(0.6, -0.255);
	float mug = sbox(mg, vec2(0.016, 0.02));
	float handle = abs(length(mg - vec2(0.02, 0.002)) - 0.009) - 0.003;
	c = mix(c, vec3(0.85, 0.78, 0.68) + vec3(0.2, 0.1, 0.0) * exp(-length(p - lamp) * 2.0), fill(min(mug, handle)));
	for (int k = 0; k < 3; k++) {
		float fk = float(k);
		float sy = mg.y - 0.025;
		float sx = mg.x + 0.008 * (fk - 1.0) + 0.012 * sin(sy * 28.0 - T * 1.6 + fk * 2.0) * smoothstep(0.0, 0.15, sy);
		c += vec3(0.6, 0.55, 0.5) * exp(-abs(sx) * 260.0) * smoothstep(0.0, 0.02, sy) * smoothstep(0.17, 0.02, sy) * 0.18;
	}
	// cortinas a los lados, iluminadas por la lámpara
	float side = abs(p.x) - 0.8;
	if (side > 0.0) {
		float fold = 0.5 + 0.5 * sin(p.x * 95.0 + sin(p.y * 4.0 + T * 0.3) * 2.0);
		vec3 cur = mix(vec3(0.22, 0.05, 0.07), vec3(0.42, 0.11, 0.12), fold) + vec3(0.35, 0.15, 0.05) * exp(-length(p - lamp) * 2.0);
		c = mix(c, cur, smoothstep(0.0, 0.012, side));
	}
	// guirnalda de bombillas sobre la ventana
	float cy = 0.46 - 0.05 * (1.0 - pow(p.x / 0.82, 2.0));
	c = mix(c, vec3(0.05, 0.03, 0.03), fill(abs(p.y - cy) - 0.0016) * step(abs(p.x), 0.82));
	for (int i = 0; i < 22; i++) {
		float fi = float(i);
		float x = -0.82 + fi * 0.078;
		float y = 0.46 - 0.05 * (1.0 - pow(x / 0.82, 2.0)) - 0.012;
		vec3 lc = mix(vec3(1.0, 0.75, 0.35), vec3(1.0, 0.45, 0.6), h(vec2(fi, 3.0)));
		float tw = 0.55 + 0.45 * sin(T * 1.8 + fi * 1.7);
		float d = length(p - vec2(x, y));
		c += lc * (exp(-d * 110.0) * 1.2 + exp(-d * 18.0) * 0.12) * tw;
	}
	return c;
}

// ---------- 1 · Dark fantasy: castillo, luna roja, niebla y árboles muertos ----------
float dead_tree(vec2 p, float s) {
	p /= s;
	float d = sseg(p, vec2(0.0, 0.0), vec2(0.01, 0.3)) - 0.012;
	d = min(d, sseg(p, vec2(0.005, 0.15), vec2(-0.09, 0.26)) - 0.006);
	d = min(d, sseg(p, vec2(0.008, 0.2), vec2(0.1, 0.3)) - 0.005);
	d = min(d, sseg(p, vec2(-0.05, 0.21), vec2(-0.06, 0.29)) - 0.003);
	d = min(d, sseg(p, vec2(0.06, 0.25), vec2(0.05, 0.33)) - 0.003);
	d = min(d, sseg(p, vec2(0.01, 0.28), vec2(0.03, 0.36)) - 0.004);
	return d * s;
}
vec3 dark(vec2 p) {
	vec3 c = mix(vec3(0.3, 0.04, 0.06), vec3(0.02, 0.0, 0.03), smoothstep(-0.2, 0.5, p.y));
	c += stars(p, 80.0) * 0.4 * smoothstep(0.0, 0.4, p.y);
	vec2 mp = vec2(0.68, 0.27);
	float md = length(p - mp);
	c += vec3(0.7, 0.08, 0.05) * exp(-md * 5.0) * 0.6;
	c = mix(c, vec3(0.95, 0.3, 0.18) * (0.75 + 0.35 * fbm(p * 14.0)), smoothstep(0.1, 0.096, md));
	float cl = fbm(vec2(p.x * 2.4 + T * 0.025, p.y * 5.0));
	c = mix(c, vec3(0.07, 0.01, 0.03), smoothstep(0.5, 0.78, cl) * 0.85 * smoothstep(-0.1, 0.2, p.y));
	// montañas lejanas
	c = mix(c, vec3(0.08, 0.01, 0.03), fill(p.y - (-0.06 + 0.12 * fbm(vec2(p.x * 1.6, 7.0)))));
	// castillo en la colina de la izquierda
	vec2 q = p - vec2(-0.72, -0.08);
	float cs = sbox(q - vec2(0.0, 0.0), vec2(0.1, 0.07));
	cs = min(cs, sbox(q - vec2(-0.1, 0.05), vec2(0.022, 0.12)));
	cs = min(cs, stri(q, vec2(-0.13, 0.17), vec2(-0.07, 0.17), vec2(-0.1, 0.26)));
	cs = min(cs, sbox(q - vec2(0.1, 0.06), vec2(0.026, 0.13)));
	cs = min(cs, stri(q, vec2(0.068, 0.19), vec2(0.132, 0.19), vec2(0.1, 0.3)));
	cs = min(cs, sbox(q - vec2(0.0, 0.1), vec2(0.016, 0.08)));
	cs = min(cs, stri(q, vec2(-0.02, 0.18), vec2(0.02, 0.18), vec2(0.0, 0.25)));
	if (q.y > 0.07 && q.y < 0.085 && abs(q.x) < 0.1 && fract(q.x * 45.0) < 0.5) { cs = -1.0; }
	float hill = q.y - (-0.06 + 0.05 * exp(-q.x * q.x * 20.0));
	c = mix(c, vec3(0.02, 0.0, 0.015), fill(min(cs, hill)));
	// ventanas con vela que parpadean
	for (int i = 0; i < 8; i++) {
		float fi = float(i);
		vec2 wp = vec2(h(vec2(fi, 4.0)) * 0.2 - 0.1, h(vec2(fi, 5.0)) * 0.12 - 0.03);
		if (i < 2) { wp = vec2(-0.1, 0.06 + fi * 0.05); }
		if (i >= 2 && i < 4) { wp = vec2(0.1, 0.08 + (fi - 2.0) * 0.06); }
		float fl = 0.6 + 0.4 * n(vec2(T * 4.0, fi * 7.0));
		c += vec3(1.0, 0.55, 0.15) * fill(sbox(q - wp, vec2(0.004, 0.007))) * fl * step(0.0, -cs + 0.001);
	}
	// niebla baja que se desplaza
	float fog = fbm(vec2(p.x * 3.0 - T * 0.04, p.y * 6.0 + 3.0));
	c = mix(c, vec3(0.35, 0.08, 0.1), smoothstep(0.4, 0.8, fog) * smoothstep(0.05, -0.3, p.y) * 0.45);
	// suelo y árboles muertos en primer plano
	float ground = p.y - (-0.4 + 0.02 * n(vec2(p.x * 9.0, 2.0)));
	float trees = min(dead_tree(p - vec2(0.62, -0.42), 0.9), dead_tree(p - vec2(-0.82, -0.42), 1.1));
	trees = min(trees, dead_tree(p - vec2(0.85, -0.42), 0.7));
	c = mix(c, vec3(0.01, 0.0, 0.01), fill(min(ground, trees)));
	// halo alrededor de la luna
	c += vec3(0.6, 0.1, 0.08) * smoothstep(0.02, 0.0, abs(md - 0.16)) * 0.2;
	// ojos que brillan entre los árboles y parpadean
	for (int k = 0; k < 4; k++) {
		float fk = float(k);
		vec2 ep = vec2(mix(-0.86, 0.86, step(1.5, fk)) + (h(vec2(fk, 1.0)) - 0.5) * 0.12, -0.36 + h(vec2(fk, 2.0)) * 0.05);
		float bl = step(0.08, fract(T * (0.11 + 0.05 * fk) + fk * 0.3));
		float e = min(length(p - ep - vec2(-0.008, 0.0)), length(p - ep - vec2(0.008, 0.0)));
		c += vec3(1.0, 0.75, 0.15) * (exp(-e * 900.0) * 1.5 + exp(-e * 120.0) * 0.15) * bl;
	}
	// relámpago cada pocos segundos: rayo en zigzag y destello de todo el cielo
	float cyc = floor(T / 7.0);
	float ph = fract(T / 7.0);
	float flash = step(ph, 0.035) + step(abs(ph - 0.065), 0.012) * 0.7;
	if (flash > 0.0) {
		vec2 a = vec2(mix(-0.8, 0.78, step(0.5, h(vec2(cyc, 3.0)))), 0.5);
		float bd = 10.0;
		for (int k = 0; k < 7; k++) {
			vec2 b = a + vec2((h(vec2(cyc, float(k))) - 0.5) * 0.12, -0.1);
			bd = min(bd, sseg(p, a, b));
			a = b;
		}
		c += vec3(0.9, 0.8, 1.0) * (exp(-bd * 350.0) * 2.5 + exp(-bd * 25.0) * 0.35) * flash;
		c += vec3(0.22, 0.14, 0.24) * flash * smoothstep(-0.4, 0.4, p.y);
	}
	return c;
}

// ---------- 2 · Synthwave: sol a rayas, rejilla que avanza, montañas de neón y palmeras ----------
float palm(vec2 p, float s) {
	p /= s;
	float d = sseg(p, vec2(0.0, 0.0), vec2(0.03, 0.18)) - 0.008;
	d = min(d, sseg(p, vec2(0.03, 0.18), vec2(0.04, 0.3)) - 0.006);
	vec2 top = vec2(0.04, 0.3);
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		float ang = fk * 1.05 + 0.3;
		vec2 tip = top + vec2(cos(ang), sin(ang) * 0.6) * 0.12 - vec2(0.0, 0.05 * abs(cos(ang)));
		vec2 mid = mix(top, tip, 0.5) + vec2(0.0, 0.025);
		d = min(d, sseg(p, top, mid) - 0.006);
		d = min(d, sseg(p, mid, tip) - 0.004);
	}
	return d * s;
}
vec3 synth(vec2 p) {
	float hz = -0.06;
	vec3 sky = mix(vec3(1.0, 0.42, 0.4), vec3(0.4, 0.08, 0.45), smoothstep(hz, 0.22, p.y));
	sky = mix(sky, vec3(0.04, 0.02, 0.14), smoothstep(0.18, 0.5, p.y));
	sky += stars(p, 90.0) * smoothstep(0.15, 0.4, p.y) * 0.8;
	vec2 sp = vec2(0.0, 0.1);
	float sd = length(p - sp);
	float r = 0.26;
	vec3 sunc = mix(vec3(1.0, 0.18, 0.55), vec3(1.0, 0.9, 0.35), clamp((p.y - sp.y + r) / (2.0 * r), 0.0, 1.0));
	float cut = 0.0;
	if (p.y < sp.y) {
		float wv = clamp((sp.y - p.y) / r, 0.0, 1.0) * 0.55;
		cut = step(fract((p.y - T * 0.025) * 30.0), wv);
	}
	sky += vec3(1.0, 0.3, 0.5) * exp(-sd * 4.0) * 0.4;
	sky = mix(sky, sunc, smoothstep(r, r - 0.004, sd) * (1.0 - cut));
	// montañas con borde de neón
	float m = hz + 0.02 + 0.13 * max(0.0, 1.0 - abs(fract(p.x * 1.2 + 0.35) - 0.5) * 3.2) * (0.6 + 0.4 * n(vec2(floor(p.x * 1.2 + 0.35), 1.0)));
	sky = mix(sky, vec3(0.08, 0.02, 0.15), fill(p.y - m));
	sky += vec3(0.2, 0.9, 1.0) * exp(-abs(p.y - m) * 260.0) * 0.7 * step(hz, p.y);
	vec3 c = sky;
	if (p.y < hz) {
		float z = 0.3 / (hz - p.y + 0.002);
		float gx = abs(fract(p.x * z * 0.9) - 0.5);
		float gz = abs(fract(z * 0.6 + T * 0.9) - 0.5);
		float fade = exp(-z * 0.05);
		float line = smoothstep(0.03 + 0.02 * fade, 0.0, gx * fade * 3.0) + smoothstep(0.04, 0.0, gz * fade * 2.5);
		c = vec3(0.05, 0.0, 0.1) + vec3(1.0, 0.2, 0.8) * clamp(line, 0.0, 1.0) * (0.3 + 0.7 * fade);
		c += vec3(1.0, 0.3, 0.6) * exp(-(hz - p.y) * 30.0) * 0.4;
	}
	float palms = min(palm(p - vec2(-0.78, -0.5), 1.4), palm(vec2(-p.x, p.y) - vec2(-0.8, -0.5), 1.2));
	// reflejo del sol en el suelo y línea del horizonte encendida
	if (p.y < hz) {
		float rs = exp(-abs(p.x) * 5.0) * smoothstep(-0.5, hz, p.y);
		float wob = step(0.5, fract((p.y + T * 0.05) * 40.0 + sin(p.x * 30.0) * 0.1));
		c += vec3(1.0, 0.35, 0.55) * rs * wob * 0.35;
	}
	c += vec3(1.0, 0.45, 0.75) * exp(-abs(p.y - hz) * 140.0) * 0.9;
	// estrellas grandes con destello en cruz
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		vec2 sp2 = vec2(mix(-0.85, 0.85, step(2.5, fk)) + (h(vec2(fk, 5.0)) - 0.5) * 0.2, 0.25 + h(vec2(fk, 6.0)) * 0.22);
		vec2 d = abs(p - sp2);
		float tw = 0.5 + 0.5 * sin(T * 2.0 + fk * 3.0);
		c += vec3(1.0, 0.8, 1.0) * (exp(-length(d) * 300.0) + exp(-d.x * 600.0 - d.y * 60.0) * 0.5 + exp(-d.y * 600.0 - d.x * 60.0) * 0.5) * tw;
	}
	c = mix(c, vec3(0.02, 0.0, 0.05), fill(palms));
	return c;
}

// ---------- 3 · Japón samurái: Fuji, colinas con niebla, pagoda, torii, samurái y cerezo ----------
vec3 samurai(vec2 p) {
	vec3 c = mix(vec3(1.0, 0.6, 0.45), vec3(0.22, 0.17, 0.4), smoothstep(-0.12, 0.45, p.y));
	vec2 sp = vec2(-0.6, 0.15);
	float sd = length(p - sp);
	c += vec3(1.0, 0.6, 0.4) * exp(-sd * 4.5) * 0.25;
	c = mix(c, vec3(1.0, 0.92, 0.82), smoothstep(0.1, 0.096, sd));
	// Fuji con nieve
	float fx = p.x - 0.65;
	float fuji = min(0.2 - abs(fx) * 0.8, 0.16 + 0.006 * sin(fx * 60.0));
	float snow = step(0.075 + 0.025 * n(vec2(fx * 30.0, 1.0)), p.y);
	c = mix(c, mix(vec3(0.38, 0.32, 0.55), vec3(0.95, 0.92, 0.98), snow), fill(p.y - fuji));
	// tres capas de colinas con niebla
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float hy = -0.06 - fi * 0.09 + 0.06 * fbm(vec2(p.x * (1.4 + fi) + fi * 7.0, fi));
		vec3 hc = mix(vec3(0.6, 0.42, 0.55), vec3(0.12, 0.07, 0.14), fi / 2.0);
		c = mix(c, hc, fill(p.y - hy));
		c = mix(c, vec3(1.0, 0.82, 0.78), 0.18 * smoothstep(0.05, 0.0, abs(p.y - hy - 0.015)) * (1.0 - fi * 0.3));
	}
	// pagoda en la colina derecha
	vec2 pg = p - vec2(0.74, -0.16);
	float pd = sbox(pg - vec2(0.0, 0.06), vec2(0.01, 0.07));
	for (int k = 0; k < 4; k++) {
		float fk = float(k);
		float y = fk * 0.032;
		float w = 0.045 - fk * 0.008;
		pd = min(pd, stri(pg, vec2(-w - 0.014, y + 0.01), vec2(w + 0.014, y + 0.01), vec2(0.0, y + 0.03)));
		pd = min(pd, sbox(pg - vec2(0.0, y + 0.006), vec2(w, 0.004)));
	}
	pd = min(pd, sseg(pg, vec2(0.0, 0.13), vec2(0.0, 0.18)) - 0.002);
	c = mix(c, vec3(0.1, 0.05, 0.1), fill(pd));
	// suelo en primer plano
	float ground = p.y - (-0.4 + 0.012 * sin(p.x * 5.0));
	// torii rojo a la izquierda
	vec2 tp = p - vec2(-0.72, -0.4);
	float to = sbox(tp - vec2(-0.09, 0.15), vec2(0.011, 0.15));
	to = min(to, sbox(tp - vec2(0.09, 0.15), vec2(0.011, 0.15)));
	to = min(to, sbox(tp - vec2(0.0, 0.25), vec2(0.13, 0.009)));
	to = min(to, sbox(tp - vec2(0.0, 0.305 + 0.25 * tp.x * tp.x), vec2(0.165, 0.013)));
	to = min(to, sbox(tp - vec2(0.0, 0.278), vec2(0.007, 0.025)));
	c = mix(c, vec3(0.6, 0.06, 0.05), fill(to));
	// samurái con sombrero de paja y la capa al viento
	vec2 sm = p - vec2(0.6, -0.4);
	float body = stri(sm, vec2(-0.022, 0.0), vec2(0.022, 0.0), vec2(0.0, 0.055));
	body = min(body, sbox(sm - vec2(0.0, 0.055), vec2(0.011, 0.02)));
	body = min(body, length(sm - vec2(0.0, 0.082)) - 0.009);
	body = min(body, stri(sm, vec2(-0.032, 0.085), vec2(0.032, 0.085), vec2(0.0, 0.103)));
	body = min(body, sseg(sm, vec2(0.006, 0.05), vec2(0.05, 0.02)) - 0.0022);
	float wv = sin(T * 2.2) * 0.008;
	body = min(body, stri(sm, vec2(-0.01, 0.07), vec2(-0.01, 0.035), vec2(-0.06, 0.045 + wv)));
	c = mix(c, vec3(0.05, 0.02, 0.05), fill(min(body, ground)));
	// rama de cerezo con flores arriba a la derecha
	vec2 bp = p - vec2(0.89, 0.46);
	float br = sseg(bp, vec2(0.1, 0.05), vec2(-0.3, -0.09)) - 0.008;
	br = min(br, sseg(bp, vec2(-0.12, -0.03), vec2(-0.22, -0.16)) - 0.004);
	br = min(br, sseg(bp, vec2(-0.06, -0.01), vec2(-0.1, 0.06)) - 0.004);
	br = min(br, sseg(bp, vec2(-0.2, -0.065), vec2(-0.32, -0.04)) - 0.003);
	float near = exp(-max(br, 0.0) * 30.0);
	float bm = smoothstep(0.5, 0.56, fbm(p * 26.0) * 0.55 + near * 0.6);
	c = mix(c, vec3(0.13, 0.05, 0.06), fill(br));
	c = mix(c, mix(vec3(1.0, 0.68, 0.8), vec3(1.0, 0.9, 0.94), fbm(p * 70.0)), bm * step(-0.4, bp.x) * 0.6);
	// flores de cerezo de cinco pétalos a lo largo de la rama
	for (int k = 0; k < 26; k++) {
		float fk = float(k);
		float t = h(vec2(fk, 7.0));
		vec2 fp = mix(vec2(0.99, 0.5), vec2(0.59, 0.37), t) + (vec2(h(vec2(fk, 8.0)), h(vec2(fk, 9.0))) - 0.5) * vec2(0.05, 0.06);
		vec2 q = p - fp;
		float a = atan(q.y, q.x) + fk;
		float petal = length(q) - (0.011 + 0.004 * cos(a * 5.0));
		c = mix(c, mix(vec3(1.0, 0.72, 0.82), vec3(1.0, 0.92, 0.95), h(vec2(fk, 10.0))), fill(petal));
		c = mix(c, vec3(0.85, 0.3, 0.45), fill(length(q) - 0.003));
	}
	// rayos de sol entre la niebla
	vec2 rd = p - sp;
	float ra = atan(rd.y, rd.x);
	float ray = pow(n(vec2(ra * 9.0, T * 0.08)), 3.0) * exp(-length(rd) * 1.6) * smoothstep(0.08, 0.2, length(rd));
	c += vec3(1.0, 0.8, 0.6) * ray * 0.35;
	// farolillos de papel que suben despacio
	for (int k = 0; k < 6; k++) {
		float fk = float(k);
		vec2 lp = vec2(mix(-0.86, 0.86, step(2.5, fk)) + (h(vec2(fk, 11.0)) - 0.5) * 0.2, fract(T * 0.008 * (1.0 + h(vec2(fk, 12.0))) + h(vec2(fk, 13.0))) * 1.2 - 0.55);
		lp.x += 0.01 * sin(T * 0.5 + fk);
		float ld = sbox(p - lp, vec2(0.009, 0.013)) - 0.004;
		c += vec3(1.0, 0.55, 0.2) * exp(-max(ld, 0.0) * 45.0) * 0.35;
		c = mix(c, vec3(1.0, 0.7, 0.35), fill(ld));
		c = mix(c, vec3(1.0, 0.92, 0.6), fill(ld + 0.006));
	}
	return c;
}

// ---------- 4 · Manga: líneas de velocidad, tramas y viñetas entintadas ----------
vec3 manga(vec2 p) {
	vec3 paper = vec3(0.9, 0.88, 0.83);
	vec3 ink = vec3(0.07, 0.06, 0.08);
	vec2 cp = p - vec2(0.0, 0.04);
	float ang = atan(cp.y, cp.x);
	float r = length(cp);
	float lines = step(0.7, n(vec2(ang * 55.0, floor(T * 8.0) * 3.1)));
	vec3 c = mix(paper, ink, lines * smoothstep(0.2, 0.75, r) * 0.9);
	// trama de puntos que se oscurece hacia abajo
	vec2 f = fract(p * 75.0) - 0.5;
	float tone = smoothstep(-0.05, -0.5, p.y) * 0.5;
	c = mix(c, ink, smoothstep(tone, tone - 0.06, length(f)) * 0.7);
	// viñeta izquierda: sol entintado, rayos y montañas
	vec2 lp = p - vec2(-0.72, 0.18);
	float lb = sbox(lp, vec2(0.14, 0.2));
	if (lb < 0.0) {
		c = paper;
		c = mix(c, ink, step(0.5, fract((p.x + p.y) * 110.0)) * smoothstep(-0.05, 0.2, lp.y) * 0.35);
		float sd = length(lp - vec2(0.02, 0.07));
		float ra = atan(lp.y - 0.07, lp.x - 0.02);
		c = mix(c, ink, step(0.82, fract(ra * 3.0 + T * 0.08)) * smoothstep(0.06, 0.08, sd) * 0.6);
		c = mix(c, paper, smoothstep(0.055, 0.05, sd));
		c = mix(c, ink, smoothstep(0.004, 0.0, abs(sd - 0.055)));
		c = mix(c, ink, fill(lp.y - (-0.12 + 0.07 * abs(sin(lp.x * 14.0)))));
	}
	c = mix(c, ink, smoothstep(0.005, 0.0, abs(lb) - 0.004));
	// viñeta derecha: explosión roja de impacto con líneas
	vec2 rp = p - vec2(0.72, -0.12);
	float rb = sbox(rp, vec2(0.14, 0.24));
	if (rb < 0.0) {
		c = paper;
		float a2 = atan(rp.y, rp.x);
		float sp = 0.07 + 0.03 * sin(a2 * 11.0 + T * 3.0) + 0.012 * sin(a2 * 29.0);
		float burst = length(rp) - sp;
		c = mix(c, ink, step(0.8, h(vec2(floor(a2 * 40.0), floor(T * 8.0)))) * step(0.0, burst) * 0.7);
		c = mix(c, vec3(0.92, 0.15, 0.15), fill(burst));
		c = mix(c, ink, fill(abs(burst) - 0.004));
		c = mix(c, vec3(1.0, 0.95, 0.6), fill(length(rp) - sp * 0.4));
	}
	c = mix(c, ink, smoothstep(0.005, 0.0, abs(rb) - 0.004));
	// viñeta pequeña arriba a la derecha: ojos decididos
	vec2 ep = p - vec2(0.72, 0.3);
	float eb = sbox(ep, vec2(0.14, 0.07));
	if (eb < 0.0) {
		c = paper;
		for (int k = 0; k < 2; k++) {
			vec2 e = ep - vec2(-0.05 + float(k) * 0.1, 0.0);
			float eye = sell(e, vec2(0.035, 0.018));
			c = mix(c, ink, fill(abs(eye) - 0.003));
			c = mix(c, ink, fill(length(e - vec2(0.004 * sin(T), 0.0)) - 0.011));
			c = mix(c, paper, fill(length(e - vec2(-0.004, 0.005)) - 0.003));
			c = mix(c, ink, fill(sseg(e, vec2(-0.04, 0.03), vec2(0.04, 0.022 + 0.01 * float(k))) - 0.004));
		}
	}
	c = mix(c, ink, smoothstep(0.005, 0.0, abs(eb) - 0.004));
	c *= 0.95 + 0.05 * n(p * 400.0);
	return c * 0.82;
}

// ---------- 5 · Cielo de ballenas: ballenas entre nubes, isla flotante con cascada ----------
float whale(vec2 p, float flap) {
	float d = sell(p, vec2(0.13, 0.042));
	d = min(d, sseg(p, vec2(-0.08, 0.0), vec2(-0.2, 0.012 * flap)) - 0.016);
	float ty = 0.02 * flap;
	d = min(d, stri(p, vec2(-0.19, ty), vec2(-0.25, ty + 0.045), vec2(-0.235, ty - 0.004)));
	d = min(d, stri(p, vec2(-0.19, ty), vec2(-0.235, ty - 0.004), vec2(-0.25, ty - 0.04)));
	d = min(d, stri(p, vec2(0.02, -0.03), vec2(0.06, -0.035), vec2(-0.02, -0.085 - 0.01 * flap)));
	return d;
}
vec3 whales(vec2 p) {
	vec3 c = mix(vec3(1.0, 0.82, 0.72), vec3(0.42, 0.62, 0.95), smoothstep(-0.3, 0.5, p.y));
	vec2 sun = vec2(0.7, 0.22);
	c += vec3(1.0, 0.85, 0.6) * exp(-length(p - sun) * 4.0) * 0.5;
	// nubes lejanas
	float cl = fbm(vec2(p.x * 2.0 + T * 0.01, p.y * 4.0));
	c = mix(c, vec3(1.0, 0.96, 0.95), smoothstep(0.55, 0.75, cl) * 0.6);
	// isla flotante con árboles y cascada
	vec2 ip = p - vec2(-0.72, 0.02 + 0.01 * sin(T * 0.4));
	float rock = stri(ip, vec2(-0.12, 0.0), vec2(0.12, 0.0), vec2(0.01, -0.15)) - 0.01 * fbm(ip * 20.0);
	float grass = sell(ip - vec2(0.0, 0.005), vec2(0.125, 0.018));
	c = mix(c, vec3(0.45, 0.35, 0.38), fill(rock));
	c = mix(c, vec3(0.3, 0.55, 0.35), fill(grass));
	for (int k = 0; k < 3; k++) {
		vec2 tc = ip - vec2(-0.06 + float(k) * 0.05, 0.035 + 0.008 * float(k % 2));
		c = mix(c, vec3(0.2, 0.42, 0.28), fill(length(tc) - 0.022));
	}
	float fall = abs(ip.x - 0.06) - 0.006;
	float fw = step(ip.y, -0.01) * step(-0.35, ip.y) * (0.6 + 0.4 * n(vec2(ip.x * 80.0, ip.y * 30.0 + T * 6.0)));
	c = mix(c, vec3(0.85, 0.95, 1.0), fill(fall) * fw * smoothstep(-0.35, -0.2, ip.y));
	// tres ballenas que cruzan despacio a distintas alturas
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float s = 0.7 + 0.35 * fi;
		float x = fract(T * (0.006 + 0.003 * fi) + fi * 0.37) * 2.6 - 1.3;
		vec2 wp = vec2(x, 0.25 - fi * 0.2 + 0.03 * sin(T * 0.25 + fi * 2.0));
		vec2 q = (p - wp) / s;
		float flap = sin(T * 1.1 + fi * 1.7);
		float d = whale(q, flap) * s;
		vec3 body = mix(vec3(0.35, 0.45, 0.62), vec3(0.78, 0.84, 0.92), smoothstep(0.01, -0.03, q.y));
		body = mix(body, body * 0.85, step(fract(q.y * 160.0), 0.4) * step(q.y, -0.012) * step(-0.04, q.y));
		body = mix(body, c, 0.45 - fi * 0.18);
		c = mix(c, body, fill(d));
		c = mix(c, vec3(0.05), fill(length(q - vec2(0.085, 0.004)) - 0.004) * step(d, 0.0));
	}
	// banco de nubes cercanas abajo
	float cb = fbm(vec2(p.x * 3.0 - T * 0.02, p.y * 3.0)) + smoothstep(-0.25, -0.5, p.y) * 0.6;
	c = mix(c, vec3(1.0, 0.95, 0.94), smoothstep(0.65, 0.8, cb));
	c = mix(c, vec3(0.85, 0.82, 0.9), smoothstep(0.82, 0.95, cb) * 0.4);
	// borde dorado de las nubes del lado del sol
	c += vec3(1.0, 0.75, 0.45) * smoothstep(0.6, 0.66, cb) * smoothstep(0.72, 0.66, cb) * smoothstep(-0.2, 0.6, p.x) * 0.35;
	// rayos de sol entre las nubes
	vec2 rd = p - sun;
	float ra = atan(rd.y, rd.x);
	c += vec3(1.0, 0.9, 0.7) * pow(n(vec2(ra * 7.0, T * 0.05)), 3.0) * exp(-length(rd) * 1.2) * 0.4;
	// destellos sueltos en el aire
	vec2 sg = floor(p * 60.0);
	float sh = h(sg);
	c += vec3(1.0, 0.95, 0.8) * step(0.993, sh) * pow(0.5 + 0.5 * sin(T * 3.0 + sh * 50.0), 8.0) * smoothstep(0.3, 0.0, length(fract(p * 60.0) - 0.5)) * 1.2;
	return c * 0.92;
}

// ---------- 6 · Espacio profundo: nebulosa, planeta con anillos y estrellas fugaces ----------
vec3 space(vec2 p) {
	float t = T * 0.015;
	vec2 q = vec2(fbm(p * 1.5 + t), fbm(p * 1.5 + vec2(5.2, 1.3) - t));
	float f = fbm(p * 1.8 + q * 2.2);
	vec3 c = vec3(0.01, 0.01, 0.03);
	c = mix(c, vec3(0.38, 0.05, 0.45), smoothstep(0.3, 0.8, f));
	c = mix(c, vec3(0.05, 0.35, 0.75), smoothstep(0.45, 0.95, q.y * f * 1.7));
	c += vec3(1.0, 0.65, 0.45) * pow(f, 6.0) * 1.6;
	c += stars(p + t * 0.1, 60.0) * vec3(0.9, 0.95, 1.0) + stars(p, 150.0) * 0.5;
	// planeta con anillo
	vec2 pp = p - vec2(0.7, -0.2);
	float pr = 0.1;
	vec2 rq = vec2(pp.x * 0.95 + pp.y * 0.3, pp.y * 0.95 - pp.x * 0.3) * vec2(1.0, 3.2);
	float ring = abs(length(rq) - 0.17) - 0.025;
	float behind = step(0.0, rq.y);
	c = mix(c, vec3(0.75, 0.62, 0.5), fill(ring) * 0.85 * behind);
	float pd = length(pp) - pr;
	vec3 n3 = normalize(vec3(pp, sqrt(max(0.0, pr * pr - dot(pp, pp)))));
	float lit = clamp(dot(n3, normalize(vec3(-0.6, 0.5, 0.6))), 0.0, 1.0);
	vec3 pc = mix(vec3(0.85, 0.5, 0.3), vec3(0.95, 0.8, 0.6), n(vec2(pp.y * 40.0, 1.0))) * (0.08 + lit);
	c = mix(c, pc, fill(pd));
	c = mix(c, vec3(0.75, 0.62, 0.5) * 1.1, fill(ring) * 0.85 * (1.0 - behind));
	// estrella fugaz cada pocos segundos
	float cyc = floor(T / 6.0);
	float ph = fract(T / 6.0);
	vec2 a = vec2(h(vec2(cyc, 1.0)) * 1.4 - 0.7, 0.42);
	vec2 dir = normalize(vec2(-0.8, -0.35));
	vec2 head = a + dir * ph * 1.2;
	float trail = sseg(p, head, head - dir * 0.15);
	c += vec3(1.0, 0.95, 0.85) * exp(-trail * 400.0) * step(ph, 0.35) * smoothstep(0.35, 0.0, ph) * 1.5;
	// galaxia espiral lejana arriba a la izquierda
	vec2 gp = (p - vec2(-0.74, 0.25)) * mat2(vec2(1.0, 0.0), vec2(0.0, 2.2));
	float gr = length(gp);
	float ga = atan(gp.y, gp.x);
	float arms = pow(0.5 + 0.5 * sin(ga * 2.0 - log(gr + 0.001) * 6.0 + T * 0.05), 3.0);
	c += vec3(0.75, 0.7, 1.0) * arms * exp(-gr * 14.0) * 0.8 + vec3(1.0, 0.9, 0.75) * exp(-gr * 60.0) * 0.9;
	// luna que orbita el planeta
	vec2 mo = vec2(0.7, -0.2) + vec2(cos(T * 0.15), sin(T * 0.15) * 0.35) * 0.19;
	float mdist = length(p - mo) - 0.018;
	float front = step(0.0, sin(T * 0.15));
	if (front > 0.5 || pd > 0.0) {
		c = mix(c, vec3(0.75, 0.75, 0.8) * (0.4 + 0.6 * clamp(dot(normalize(p - mo + 0.0001), normalize(vec2(-0.6, 0.5))), 0.0, 1.0)), fill(mdist));
	}
	// estrellas grandes con destello en cruz
	for (int k = 0; k < 7; k++) {
		float fk = float(k);
		vec2 sp2 = vec2(mix(-0.86, 0.86, step(3.0, fk)) + (h(vec2(fk, 5.0)) - 0.5) * 0.2, h(vec2(fk, 6.0)) * 0.9 - 0.45);
		vec2 d = abs(p - sp2);
		float tw = 0.5 + 0.5 * sin(T * 1.5 + fk * 3.0);
		c += vec3(0.9, 0.95, 1.0) * (exp(-length(d) * 250.0) + exp(-d.x * 500.0 - d.y * 50.0) * 0.6 + exp(-d.y * 500.0 - d.x * 50.0) * 0.6) * tw;
	}
	return c;
}

// ---------- 7 · Abismo marino: cáusticas, rayos, medusas y burbujas ----------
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
	// medusas que laten y suben despacio
	for (int i = 0; i < 4; i++) {
		float fi = float(i);
		float side = sign(mod(fi, 2.0) - 0.5);
		vec2 jp = vec2(side * (0.62 + 0.18 * h(vec2(fi, 2.0))), fract(T * 0.012 * (1.0 + fi * 0.3) + fi * 0.27) * 1.3 - 0.65);
		vec2 q = p - jp;
		float pulse_j = 1.0 + 0.12 * sin(T * 2.0 + fi * 2.0);
		vec2 bq = q / vec2(0.035 * pulse_j, 0.03 / pulse_j);
		float bell = (length(bq) - 1.0) * 0.03;
		bell = max(bell, -q.y);
		vec3 jc = mix(vec3(1.0, 0.45, 0.8), vec3(0.4, 0.8, 1.0), h(vec2(fi, 9.0)));
		c += jc * exp(-max(bell, 0.0) * 120.0) * 0.5;
		c = mix(c, jc * 1.3, fill(bell) * 0.6);
		for (int k = 0; k < 4; k++) {
			float fk = float(k);
			float tx = -0.025 + fk * 0.017;
			float wave = 0.008 * sin(q.y * 60.0 - T * 3.0 + fk);
			float tl = abs(q.x - tx - wave) - 0.0015;
			c += jc * fill(tl) * step(q.y, 0.0) * smoothstep(-0.14, 0.0, q.y) * 0.5;
		}
	}
	vec2 b = p * 7.0;
	b.y -= T * 0.45;
	vec2 id = floor(b);
	vec2 f = fract(b) - 0.5;
	float rh = h(id);
	f.x += 0.25 * sin(T + rh * 20.0);
	float l = length(f);
	c += vec3(0.6, 0.9, 1.0) * step(0.86, rh) * (smoothstep(0.07, 0.055, l) - smoothstep(0.05, 0.03, l) * 0.7) * 0.5;
	// bancos de peces que cruzan en grupo
	for (int k = 0; k < 14; k++) {
		float fk = float(k);
		float gx = fract(T * 0.02 + 0.3) * 2.4 - 1.2;
		vec2 fpos = vec2(gx + (h(vec2(fk, 20.0)) - 0.5) * 0.25, 0.22 + 0.04 * sin(T * 0.6 + gx * 3.0) + (h(vec2(fk, 21.0)) - 0.5) * 0.12);
		vec2 q = p - fpos;
		float fish = sell(q, vec2(0.014, 0.005));
		fish = min(fish, stri(q, vec2(-0.012, 0.0), vec2(-0.022, 0.006), vec2(-0.022, -0.006)));
		c = mix(c, vec3(0.02, 0.1, 0.16), fill(fish) * 0.85);
	}
	// algas que se mecen en el fondo, a los lados
	for (int k = 0; k < 10; k++) {
		float fk = float(k);
		float x0 = mix(-0.88, 0.62, step(4.5, fk)) + fk * 0.03 - step(4.5, fk) * 0.15;
		float top = -0.5 + 0.25 + 0.2 * h(vec2(fk, 30.0));
		float sway = 0.025 * sin(p.y * 7.0 + T * 0.9 + fk) * (p.y + 0.5);
		float kd = abs(p.x - x0 - sway) - 0.006 * (1.0 - (p.y + 0.5) / (top + 0.5));
		c = mix(c, mix(vec3(0.02, 0.12, 0.1), vec3(0.05, 0.3, 0.22), h(vec2(fk, 31.0))), fill(kd) * step(p.y, top));
	}
	// plancton que brilla
	vec2 pg = floor(p * 45.0 + vec2(0.0, T * 0.3));
	float pl = h(pg);
	c += vec3(0.3, 1.0, 0.9) * step(0.985, pl) * smoothstep(0.35, 0.0, length(fract(p * 45.0 + vec2(0.0, T * 0.3)) - 0.5)) * (0.5 + 0.5 * sin(T * 2.0 + pl * 40.0)) * 0.9;
	return c;
}

vec3 scene(float id, vec2 p) {
	if (id < 0.5) { return lofi(p); }
	if (id < 1.5) { return dark(p); }
	if (id < 2.5) { return synth(p); }
	if (id < 3.5) { return samurai(p); }
	if (id < 4.5) { return manga(p); }
	if (id < 5.5) { return whales(p); }
	if (id < 6.5) { return space(p); }
	return abyss(p);
}

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * aspect, 0.5 - UV.y);
	vec3 c;
	if (mix_t < 0.001) { c = scene(scene_a, p); }
	else if (mix_t > 0.999) { c = scene(scene_b, p); }
	else { c = mix(scene(scene_a, p), scene(scene_b, p), mix_t); }
	c *= 1.0 + pulse * 0.6;
	c *= 1.0 - 0.45 * pow(length(UV - 0.5) * 1.25, 2.0);
	c = mix(c, vec3(0.55, 0.02, 0.06), danger * smoothstep(0.3, 0.75, length(UV - 0.5)) * 0.75);
	c += (h(UV * res + fract(T * 7.0) * 100.0) - 0.5) * 0.008;
	COLOR = vec4(max(c, vec3(0.0)), 1.0);
}
