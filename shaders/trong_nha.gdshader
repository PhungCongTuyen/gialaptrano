shader_type spatial;
render_mode cull_back, specular_disabled;
// Phòng giả sau ô cửa: dò tia vào một hộp phòng (tường, trần, sàn, tủ, tranh, đèn tuýp) + rèm hai bên.
// INSTANCE_CUSTOM = (hạt ngẫu nhiên, bệ cửa cao bao nhiêu so với sàn, độ kéo rèm, số ngẫu nhiên bật đèn)
uniform float toi = 0.0;
uniform float ti_le = 0.5;
varying vec3 lp;
varying vec3 vd;
varying flat vec4 cd;
varying flat vec2 kt;
varying flat float gan;

float bam(float a, float b) { return fract(sin(a * 127.1 + b * 311.7) * 43758.5453); }

void vertex() {
	mat3 m = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	kt = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz));
	lp = vec3(VERTEX.xy * kt, 0.0);
	vd = transpose(m) * ((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
	cd = INSTANCE_CUSTOM;
	// gần thì nhường cho phòng thật, chỉ giữ rèm; cd.x >= 2: nhà đặc, luôn vẽ phòng giả
	gan = cd.x >= 2.0 ? 0.0 : 1.0 - smoothstep(19.0, 24.0, distance(CAMERA_POSITION_WORLD, MODEL_MATRIX[3].xyz));
}

void fragment() {
	float h = fract(cd.x);
	vec3 d = normalize(vd);
	d.z = min(d.z, -0.02);
	float san = -kt.y * 0.5 - cd.y;
	float tran = san + 3.02;
	float lech = (bam(h, 1.0) - 0.5) * 0.9;
	vec2 bx = vec2(-1.75 + lech, 1.75 + lech);
	float sau = 3.0 + bam(h, 2.0) * 1.2;
	float tx = (d.x > 0.0 ? bx.y - lp.x : bx.x - lp.x) / (abs(d.x) < 0.0001 ? 0.0001 : d.x);
	float ty = (d.y > 0.0 ? tran - lp.y : san - lp.y) / (abs(d.y) < 0.0001 ? 0.0001 : d.y);
	float tz = -sau / d.z;
	float t = min(tx, min(ty, tz));
	vec3 q = lp + d * t;
	// màu tường phòng
	float k = bam(h, 3.0);
	vec3 tuong = k < 0.3 ? vec3(0.80, 0.76, 0.64) : (k < 0.55 ? vec3(0.62, 0.74, 0.70) : (k < 0.8 ? vec3(0.82, 0.81, 0.78) : vec3(0.78, 0.68, 0.62)));
	vec3 c = tuong;
	float phat = 0.0;
	if (t == ty && d.y > 0.0) {
		c = vec3(0.84, 0.83, 0.80);
		vec2 u = vec2(q.x - lech, q.z + sau * 0.45);
		if (bam(h, 4.0) < 0.5) {
			phat = step(abs(u.x), 0.60) * step(abs(u.y), 0.035);
		} else {
			phat = 1.0 - smoothstep(0.13, 0.15, length(u));
		}
	} else if (t == ty) {
		vec2 g = abs(fract(q.xz / 0.4) - 0.5);
		c = mix(vec3(0.50, 0.40, 0.30), vec3(0.62, 0.58, 0.52), bam(h, 5.0)) * (max(g.x, g.y) > 0.49 ? 0.75 : 1.0);
	} else if (t == tz) {
		float y = q.y - san;
		float x = q.x - lech;
		float s = bam(h, 6.0) < 0.5 ? -1.0 : 1.0;
		vec2 tu = vec2(x * s - 0.85, y);
		if (abs(tu.x) < 0.62 && tu.y < 2.05) {          // tủ quần áo
			c = mix(vec3(0.34, 0.20, 0.11), vec3(0.62, 0.54, 0.42), bam(h, 7.0));
			c *= abs(tu.x) < 0.008 || abs(abs(tu.x) - 0.6) < 0.015 ? 0.45 : 0.9 + 0.1 * sin(tu.x * 60.0);
		}
		vec2 tr = vec2(x * s + 0.75, y - 1.75);
		if (abs(tr.x) < 0.34 && abs(tr.y) < 0.25) {     // tranh / lịch
			c = abs(tr.x) > 0.31 || abs(tr.y) > 0.22 ? vec3(0.22, 0.14, 0.08) : mix(vec3(0.70, 0.30, 0.22), vec3(0.30, 0.48, 0.55), step(0.5, bam(h, 8.0))) * (0.8 + 0.3 * sin(tr.x * 25.0 + tr.y * 13.0));
		}
	}
	// ánh sáng: ban ngày hắt từ cửa vào, tối dần về phía sau; ban đêm theo đèn trần
	float xa = -q.z / sau;
	float ngay_s = mix(0.42, 0.10, smoothstep(0.0, 0.95, xa)) * (0.75 + 0.35 * smoothstep(tran, san, q.y));
	vec3 den = vec3(lech, tran - 0.25, -sau * 0.45);
	float kc = length(q - den);
	float bat = step(cd.w, ti_le) * toi;
	vec3 md = mix(vec3(1.0, 0.70, 0.40), vec3(0.86, 0.94, 1.0), step(0.55, bam(h, 9.0)));
	vec3 e = c * ngay_s * (1.0 - toi) * 1.15 + c * md * bat * 0.62 / (0.7 + kc * kc * 0.55) + c * 0.0025 * toi;
	e += md * phat * bat * 2.5;
	// rèm hai bên, trước phòng 6 cm
	vec3 r = lp + d * (-0.06 / d.z);
	float keo = clamp(cd.z + toi * 0.28 * step(0.4, bam(h, 10.0)), 0.0, 1.0);
	float mep = kt.x * 0.5 * (1.0 - keo);
	if (keo > 0.02 && abs(r.x) > mep) {
		float kr = bam(h, 11.0);
		vec3 mr = kr < 0.25 ? vec3(0.72, 0.66, 0.54) : (kr < 0.5 ? vec3(0.42, 0.55, 0.60) : (kr < 0.75 ? vec3(0.62, 0.30, 0.28) : vec3(0.78, 0.78, 0.74)));
		float gap = 0.72 + 0.28 * sin(r.x * 62.0 + sin(r.y * 3.0) * 0.8);
		mr *= gap * (bam(h, 12.0) < 0.4 ? 0.85 + 0.25 * step(0.0, sin(r.x * 40.0) * sin(r.y * 26.0)) : 1.0);
		e = mr * 0.40 * (1.0 - toi) + mr * md * bat * 0.30 + mr * 0.004 * toi;
	}
	else if (gan > 0.0) {
		float ng = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		if (gan > ng) {
			discard;
		}
	}
	ALBEDO = vec3(0.0);
	EMISSION = e;
	ROUGHNESS = 1.0;
}
