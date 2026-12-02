shader_type spatial;
// Quần áo nhân vật MPFB tô lại màu: màu đỉnh R = 1 phần áo (trên eo), 0 phần quần/váy (xuất từ Blender).
// Mỗi phần: đổi sắc độ (hue), độ bão hòa, độ sáng; hoặc phủ màu trơn giữ lại nếp vải (mix = solid).
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool co_normal = false;
uniform vec4 ao_hsv = vec4(0.0, 1.0, 1.0, 0.0);    // x: lệch hue, y: x bão hòa, z: x sáng, w: mức phủ màu trơn
uniform vec4 quan_hsv = vec4(0.0, 1.0, 1.0, 0.0);
uniform vec3 ao_mau : source_color = vec3(0.9);
uniform vec3 quan_mau : source_color = vec3(0.1);
uniform float chi_tiet = 0.35;                      // giữ lại bao nhiêu hoa văn gốc khi phủ màu trơn
uniform float do_nham = 0.82;
uniform float hoa_van = 0.0;                        // áo hoa nhí (0 = không): mức phủ hoa văn trên phần áo
uniform vec3 hoa_mau : source_color = vec3(0.5, 0.15, 0.2);
uniform float hoa_mat = 34.0;                       // số ô hoa theo UV

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// hoa nhí 5 cánh rải lệch theo ô, có lá nhỏ
float hoa_nhi(vec2 uv) {
	vec2 g = uv * hoa_mat;
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;
	f += (vec2(hash21(id), hash21(id + 7.3)) - 0.5) * 0.35;
	float a = atan(f.y, f.x) + hash21(id + 3.1) * 6.28;
	float r = length(f);
	float canh = 0.2 + 0.07 * cos(a * 5.0);
	float hoa = smoothstep(canh, canh - 0.04, r) * (1.0 - smoothstep(0.03, 0.05, r) * 0.0);
	float tam = smoothstep(0.06, 0.04, r);
	vec2 lf = f - vec2(0.24, -0.18);
	float la = smoothstep(0.09, 0.06, length(lf * vec2(1.0, 2.2)));
	return clamp(hoa * 0.9 + la * 0.55 - tam * 0.4, 0.0, 1.0);
}

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 t = texture(tex_albedo, UV);
	float m = clamp(COLOR.r, 0.0, 1.0);
	vec4 p = mix(quan_hsv, ao_hsv, m);
	vec3 hsv = rgb2hsv(t.rgb);
	hsv.x = fract(hsv.x + p.x);
	hsv.y = clamp(hsv.y * p.y, 0.0, 1.0);
	hsv.z = clamp(hsv.z * p.z, 0.0, 1.0);
	vec3 c = hsv2rgb(hsv);
	// màu trơn: độ sáng tương đối so với vùng lân cận (mip mờ) giữ nếp gấp, đường may
	float l = dot(t.rgb, vec3(0.299, 0.587, 0.114));
	float la = max(dot(textureLod(tex_albedo, UV, 5.0).rgb, vec3(0.299, 0.587, 0.114)), 0.04);
	float detail = clamp(mix(1.0, l / la, chi_tiet), 0.55, 1.35);
	vec3 solid = mix(quan_mau, ao_mau, m) * detail;
	ALBEDO = mix(c, solid, p.w);
	if (hoa_van > 0.0) {
		float h = hoa_nhi(UV) * m * hoa_van;
		ALBEDO = mix(ALBEDO, hoa_mau * detail, h);
	}
	ROUGHNESS = do_nham;
	SPECULAR = 0.3;
	if (co_normal) {
		NORMAL_MAP = texture(tex_normal, UV).rgb;
		NORMAL_MAP_DEPTH = 1.0;
	}
	BACKLIGHT = vec3(0.0);
}
