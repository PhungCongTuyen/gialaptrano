shader_type spatial;
// Khăn lau bằng vải bông đỏ đã cũ: sợi dệt nổi, viền kẻ trắng ngà, chỗ bạc chỗ sẫm vì ướt
render_mode cull_disabled, diffuse_burley;
uniform vec3 mau : source_color = vec3(0.56, 0.12, 0.13);
uniform vec3 ke : source_color = vec3(0.80, 0.70, 0.60);
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1, 0), vec2(127.1, 311.7)), dot(i + vec2(0, 1), vec2(127.1, 311.7)), dot(i + vec2(1, 1), vec2(127.1, 311.7)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void fragment() {
	vec2 p = UV * vec2(0.230, 0.190);
	vec2 m = min(p, vec2(0.230, 0.190) - p);
	float b = min(m.x, m.y);
	float xa = length(VERTEX);
	float gan = 1.0 - smoothstep(0.8, 2.5, xa);
	float soi = sin(p.x * 3400.0) * sin(p.y * 3400.0);
	float vet = n2(p * 45.0) * 0.6 + n2(p * 130.0) * 0.4;
	vec3 c = mau * mix(0.62, 1.15, vet);
	float k = smoothstep(0.0012, 0.0004, abs(b - 0.014)) + smoothstep(0.0022, 0.0014, abs(b - 0.020));
	c = mix(c, ke, clamp(k, 0.0, 1.0) * 0.72);
	c *= mix(1.0, 0.80, smoothstep(0.004, 0.0025, b));          // mép vắt sổ
	c *= 1.0 + soi * 0.16 * gan;
	ALBEDO = c;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
	vec3 N = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = N;
	BACKLIGHT = c * 0.10;
	SSS_STRENGTH = 0.0;
}
