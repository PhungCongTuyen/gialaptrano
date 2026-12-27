shader_type spatial;
// Vải bông mặc nhà: hoa in lặp theo mảnh rập, sợi dệt, đường may; nếp gấp là hình thật (blend shape học từ mô phỏng vải),
// ở đây chỉ thêm bóng trong khe nếp, ánh lụa mờ ở rìa và chỗ vải mỏng ăn sáng
render_mode cull_disabled, diffuse_burley;
uniform sampler2D hoa : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D phap : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm : filter_linear_mipmap;
uniform sampler2D vien : hint_default_black, filter_linear_mipmap;
uniform float lap = 4.0;
uniform vec3 mau_vien : source_color = vec3(0.24, 0.10, 0.14);
uniform float phap_manh = 0.45;
uniform float sang = 1.0;
uniform float no = 0.0;
uniform float bung = 0.0;
varying vec3 vp;
varying vec3 vn;
void vertex() {
	VERTEX += NORMAL * no;
	vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vn = MODELVIEW_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	vec3 c = texture(hoa, UV * lap).rgb;
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.94);
	c = c * 1.55 / (1.0 + 1.15 * c);          // vải giặt nhiều: nền bạc bớt, hoa trắng bớt gắt để thấy khối và nếp
	c = mix(c, mau_vien, smoothstep(0.35, 0.65, texture(vien, UV).r) * 0.9);
	float xa = length(vp);
	float gan = 1.0 - smoothstep(0.7, 2.2, xa);
	vec2 s = UV * 2100.0;
	c *= 1.0 + (sin(s.x) * sin(s.y)) * 0.10 * gan;          // sợi dọc sợi ngang
	// độ cong của mặt vải nhìn thấy: khe nếp tối đi, sống nếp sáng lên một chút (bằng mắt thấy vải dày mỏng)
	vec3 n = normalize(vn);
	vec3 px = dFdx(vp), py = dFdy(vp);
	float k = (dot(dFdx(n), px) + dot(dFdy(n), py)) / max(dot(px, px) + dot(py, py), 1e-9);
	k = clamp(k * 0.012, -1.0, 1.0) * (1.0 - smoothstep(3.0, 7.0, xa));
	float ao = clamp(1.0 + min(k, 0.0) * 0.60, 0.42, 1.0);
	ALBEDO = c * sang * mix(0.55, 1.0, ao) * (1.0 + max(k, 0.0) * 0.22) * (FRONT_FACING ? 1.0 : 0.55);
	NORMAL_MAP = texture(phap, UV).xyz;
	NORMAL_MAP_DEPTH = phap_manh;
	ROUGHNESS = 0.90;
	SPECULAR = 0.22;
	AO = ao;
	AO_LIGHT_AFFECT = 0.35;
	RIM = 0.14;
	RIM_TINT = 0.8;
	BACKLIGHT = c * 0.13;
}
