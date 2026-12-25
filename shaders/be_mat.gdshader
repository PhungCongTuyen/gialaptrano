shader_type spatial;
// Bề mặt PBR 2 lớp: lớp A (vật liệu chính) bị lớp B (bong tróc / rêu / gỉ) ăn vào theo nhiễu, thêm ố chân tường, vệt nước chảy, bụi bẩn loang.
uniform sampler2D a_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D a_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D a_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_mau : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D b_arm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nhieu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 a_tl = vec2(0.5);
uniform vec2 b_tl = vec2(0.5);
uniform vec3 a_nhuom = vec3(1.0);
uniform vec3 b_nhuom = vec3(1.0);
uniform float b_phu : hint_range(0, 1) = 0.0;
uniform float nor_manh = 1.0;
uniform float mono = 0.0;   // khử sắc gốc của ảnh, chỉ giữ độ đậm nhạt
uniform float nham = 1.0;
uniform float kim = 0.0;
uniform float chan = 0.0;   // ố ẩm chân tường
uniform float nen = 0.15;   // cao độ chân tường
uniform float vet = 0.0;    // vệt nước chảy dọc
uniform float ban = 0.2;    // bụi bẩn loang
uniform float son_cao = -1.0;  // chân tường sơn màu khác tới cao độ này
uniform vec3 son_mau : source_color = vec3(0.3, 0.45, 0.42);
uniform float trong = 0.0;   // 1 = mặt trong nhà dân: không ăn ánh dội mặt đường, bớt phản chiếu trời
varying vec3 wp;
varying vec3 wn;
global uniform vec4 sang_san : source_color;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	float dung = 1.0 - smoothstep(0.5, 0.75, abs(wn.y));
	vec4 n1 = texture(nhieu, UV * 0.11 + wp.xz * 0.013);
	vec4 n2 = texture(nhieu, UV * 0.47);
	vec4 n3 = texture(nhieu, UV * 1.9);
	float lon = n1.r * 0.6 + n2.g * 0.28 + n3.b * 0.12;
	vec3 a = texture(a_mau, UV * a_tl).rgb;
	vec3 arm = texture(a_arm, UV * a_tl).rgb;
	vec3 nr = texture(a_nor, UV * a_tl).rgb;
	a = mix(a, vec3(dot(a, vec3(0.2126, 0.7152, 0.0722))), mono);
	vec3 mau = a * a_nhuom;
	if (son_cao > 0.0 && dung > 0.5 && wp.y < son_cao) {
		float l = dot(mau, vec3(0.33)) * 1.45;
		mau = son_mau * l;
		arm.g *= 0.72;
		mau *= mix(0.55, 1.0, smoothstep(0.0, 0.012, son_cao - wp.y));
	}
	if (b_phu > 0.0) {
		float nguong = 1.0 - b_phu;
		float cao = dung * chan * 0.16 * (1.0 - smoothstep(0.0, 1.1, wp.y - nen));
		float m = smoothstep(nguong - 0.045, nguong + 0.045, lon * 1.25 - 0.1 + cao + (n3.r - 0.5) * 0.12);
		mau = mix(mau, texture(b_mau, UV * b_tl).rgb * b_nhuom, m);
		arm = mix(arm, texture(b_arm, UV * b_tl).rgb, m);
		nr = mix(nr, texture(b_nor, UV * b_tl).rgb, m);
	}
	// loang cũ kỹ
	mau *= mix(1.0, 0.62 + 0.62 * lon, ban);
	arm.g = clamp(arm.g * nham + (0.5 - lon) * 0.25 * ban, 0.04, 1.0);
	// ố ẩm + bắn bẩn ở chân tường, có chút rêu
	float h = wp.y - nen;
	float am = dung * chan * (1.0 - smoothstep(0.02, 0.25 + 0.75 * n2.r, h)) * step(-0.02, h);
	mau = mix(mau, mau * vec3(0.42, 0.40, 0.32) + vec3(0.004, 0.008, 0.002), am * 0.8);
	// vệt nước chảy
	float s = texture(nhieu, vec2(UV.x * 0.55, UV.y * 0.025)).g;
	float s2 = texture(nhieu, vec2(UV.x * 2.3, UV.y * 0.06)).r;
	float ch = dung * vet * smoothstep(0.52, 0.8, s * 0.65 + s2 * 0.4) * (0.35 + 0.65 * n1.g);
	mau *= mix(vec3(1.0), vec3(0.45, 0.43, 0.38), ch);
	ALBEDO = mau;
	EMISSION = mau * (1.0 - kim) * sang_san.rgb * 1.3 * (1.0 - smoothstep(0.12, 0.50, wp.y)) * (1.0 - smoothstep(0.1, 0.8, wn.y));
	if (trong > 0.5) {
		EMISSION = mau * sang_san.rgb * 0.13;
	}
	NORMAL_MAP = nr;
	NORMAL_MAP_DEPTH = nor_manh;
	ROUGHNESS = mix(arm.g, max(arm.g, 0.55), trong);
	METALLIC = kim;
	AO = arm.r;
	AO_LIGHT_AFFECT = 0.25;
	SPECULAR = mix(0.45, 0.12, trong);
}
