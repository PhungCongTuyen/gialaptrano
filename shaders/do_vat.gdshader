shader_type spatial;
render_mode cull_disabled;
// Đồ vật dựng tay: màu / ảnh nhãn + nhám loang, bụi mặt trên, vân sần mịn (nhựa nhám, da, vải), lớp bóng sơn.
uniform vec3 mau : source_color = vec3(0.5);
uniform sampler2D anh : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool co_anh = false;
uniform float tl_anh = 1.0;
uniform sampler2D nhieu : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float nham = 0.5;
uniform float kim = 0.0;
uniform float bong = 0.0;
uniform float ban = 0.25;
uniform float bui = 0.1;
uniform float van = 0.0;
uniform float bun = 0.0;   // bùn đất bám chân (theo chiều cao của món đồ)
uniform float vet = 0.0;   // vệt nước bẩn chảy dọc thành
instance uniform float trong_nha = 0.0;   // 1 = đồ đặt trong nhà dân
varying vec3 mp;
varying vec3 mn;
varying float wy;
varying float cao_dat;
global uniform vec4 sang_san : source_color;   // ánh sáng dội từ mặt đường, đổi theo giờ

void vertex() {
	mp = VERTEX;
	mn = NORMAL;
	wy = normalize(MODEL_NORMAL_MATRIX * NORMAL).y;
	cao_dat = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

vec2 mat_phang(vec3 n) {
	vec3 a = abs(n);
	return a.y > a.x && a.y > a.z ? mp.xz : (a.x > a.z ? mp.zy : mp.xy);
}

void fragment() {
	vec2 q = mat_phang(mn);
	vec4 n1 = texture(nhieu, q * 0.9);
	vec4 n2 = texture(nhieu, q * 3.7 + 0.31);
	float lon = n1.r * 0.6 + n2.g * 0.4;
	vec3 c = mau;
	if (co_anh) {
		c = texture(anh, UV * tl_anh).rgb;
	}
	c *= mix(1.0, 0.68 + 0.62 * lon, ban);
	float r = clamp(nham + (lon - 0.5) * 0.35 * ban + (n2.b - 0.5) * 0.12 * ban, 0.03, 1.0);
	float b = bui * smoothstep(0.35, 0.95, wy) * smoothstep(0.25, 0.75, n1.g * 0.6 + n2.r * 0.5);
	c = mix(c, vec3(0.30, 0.27, 0.23), b);
	r = mix(r, 0.9, b * 1.4 > 1.0 ? 1.0 : b * 1.4);
	if (vet > 0.0) {
		float s1 = texture(nhieu, vec2((q.x + q.y * 0.0) * 1.7, mp.y * 0.10)).g;
		float s2 = texture(nhieu, vec2(q.x * 6.1 + 0.37, mp.y * 0.22)).r;
		float ch = vet * (1.0 - smoothstep(0.2, 0.7, abs(mn.y))) * smoothstep(0.46, 0.74, s1 * 0.55 + s2 * 0.5);
		c = mix(c, c * vec3(0.50, 0.46, 0.40) + vec3(0.012, 0.010, 0.007), ch);
		r = mix(r, 0.8, ch * 0.6);
	}
	if (bun > 0.0) {
		float cao = mp.y * 7.5 - (n1.b + n2.r - 1.0) * 0.9;
		float d = bun * (1.0 - smoothstep(0.05, 1.0, cao));
		c = mix(c, vec3(0.115, 0.098, 0.078) * (0.7 + 0.6 * n2.g), d);
		r = mix(r, 0.95, d);
	}
	if (van > 0.0) {
		float xa = 1.0 - smoothstep(1.5, 5.0, -VERTEX.z);
		vec2 g = (texture(nhieu, q * 21.0).rg + texture(nhieu, q * 47.0 + 0.5).ba * 0.6) / 1.6 - 0.5;
		NORMAL = normalize(NORMAL + (TANGENT * g.x + BINORMAL * g.y) * van * 0.55 * xa);
	}
	ALBEDO = c;
	EMISSION = c * (1.0 - kim) * sang_san.rgb * (1.0 - smoothstep(0.15, 1.15, cao_dat)) * (1.0 - smoothstep(0.1, 0.8, wy));
	if (trong_nha > 0.5) {
		EMISSION = c * (1.0 - kim) * sang_san.rgb * 0.13;
	}
	ROUGHNESS = r;
	METALLIC = kim * (1.0 - b);
	SPECULAR = mix(0.5, 0.2, trong_nha);
	CLEARCOAT = bong * (1.0 - b) * (1.0 - 0.7 * trong_nha);
	CLEARCOAT_ROUGHNESS = 0.06;
}
