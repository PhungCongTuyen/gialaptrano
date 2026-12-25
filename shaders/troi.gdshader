shader_type sky;
// Trời theo giờ: ảnh HDRI ban ngày -> hoàng hôn -> đêm có sao và quầng sáng thành phố
uniform sampler2D anh : source_color, filter_linear, repeat_enable;
uniform float ngay = 1.0;      // 1 ban ngày, 0 đêm
uniform float hoang = 0.0;     // 1 lúc mặt trời sát chân trời
uniform vec3 huong_nang = vec3(0.0, 1.0, 0.0);
uniform float nang_luong = 1.0;

float bam(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void sky() {
	vec3 a = texture(anh, SKY_COORDS).rgb;
	float cao = clamp(EYEDIR.y, 0.0, 1.0);
	float may = clamp(dot(a, vec3(0.333)) * 1.1, 0.0, 1.6);
	// hoàng hôn: chân trời cam, trên cao tím xanh, mây bắt nắng
	float phia = pow(clamp(dot(normalize(EYEDIR + vec3(0.0, 0.05, 0.0)), huong_nang) * 0.5 + 0.5, 0.0, 1.0), 3.0);
	vec3 hh = mix(vec3(1.05, 0.46, 0.20), vec3(0.20, 0.24, 0.42), smoothstep(0.0, 0.55, cao));
	hh = mix(vec3(0.30, 0.27, 0.38), hh, 0.35 + 0.65 * phia) * (0.45 + 0.55 * may);
	// đêm: nền xanh đen, chân trời hắt sáng đèn phố
	vec3 d = mix(vec3(0.075, 0.062, 0.055), vec3(0.012, 0.017, 0.034), smoothstep(0.0, 0.4, cao)) * (0.6 + 0.5 * may);
	vec3 o = floor(EYEDIR * 190.0);
	float sao = step(0.9985, bam(o)) * smoothstep(0.12, 0.45, cao) * smoothstep(0.75, 0.3, may);
	d += vec3(0.5, 0.55, 0.65) * sao * bam(o + 3.0) * 0.6;
	vec3 c = mix(d, a, ngay);
	c = mix(c, hh * mix(0.25, 1.0, ngay), hoang);
	COLOR = c * nang_luong;
}
