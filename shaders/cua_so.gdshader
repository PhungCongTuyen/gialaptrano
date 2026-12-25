shader_type spatial;
// Kính cửa sổ nhà không vào được: ban ngày tối và bóng, ban đêm một số phòng sáng đèn (rèm, màu đèn khác nhau)
uniform float toi = 0.0;
uniform float ti_le = 0.5;
varying vec3 wp;
varying vec3 wn;

float bam(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	// mỗi ô 4,1 m x 3,3 m coi như một phòng
	vec3 o = floor(vec3(wp.x / 4.1 + 0.3, (wp.y - 0.4) / 3.35, wp.z / 4.1 + 0.3) + wn * 0.02);
	float a = bam(o);
	float sang = step(a, ti_le) * toi * step(3.2, wp.y);
	float ngang = abs(wn.x) > 0.5 ? wp.z : wp.x;
	float rem = 0.72 + 0.28 * sin(ngang * 38.0 + a * 20.0);
	float cao = fract((wp.y - 0.4) / 3.35);
	vec3 m = mix(vec3(1.0, 0.68, 0.36), vec3(0.80, 0.90, 1.0), step(0.62, bam(o + 7.0)));
	ALBEDO = vec3(0.035, 0.042, 0.047);
	ROUGHNESS = 0.08;
	METALLIC = 0.2;
	SPECULAR = 0.8;
	EMISSION = m * rem * mix(0.35, 1.1, smoothstep(0.1, 0.8, cao)) * sang * mix(0.35, 1.2, bam(o + 3.0));
}
