shader_type spatial;
// Da mặt: ánh sáng thấm qua da, khe nhăn đỏ và tối hơn, lỗ chân lông, độ bóng theo vùng, chân tóc sẫm dưới lớp tóc
render_mode sss_mode_skin;
uniform sampler2D mau : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D phap : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D srm : filter_linear_mipmap;          // G nhám, B chân tóc
uniform vec3 nhuom = vec3(1.0);
uniform vec3 mau_toc : source_color = vec3(0.10, 0.09, 0.085);
uniform sampler2D chan_toc : hint_default_black, filter_linear_mipmap_anisotropic;    // R sợi tóc con, G sắc sợi
uniform vec3 toc_den = vec3(0.046, 0.041, 0.037);
uniform vec3 toc_bac = vec3(0.155, 0.148, 0.14);
uniform float phap_manh = 0.75;
uniform float khe_manh = 0.42;
uniform float sss = 0.30;
uniform float moi_sang = 0.8;
uniform float vien_mi = 1.0;                           // bớt hồng viền mí trong
uniform float kin = 0.0;                               // thân: B màu điểm = độ kín (dưới tay áo, kẽ ngón)
uniform float hong = 0.0;                              // ửng má khi cười, mệt
uniform float bung = 0.0;              // giống vai.gdshader: bụng xẹp theo vạt áo khi đứng thẳng
void vertex() {
	float bh = smoothstep(0.66, 0.80, VERTEX.y) * (1.0 - smoothstep(0.98, 1.10, VERTEX.y));
	VERTEX.z -= bung * UV2.x * bh * max(0.0, VERTEX.z - 0.055) * 0.54;
}
void fragment() {
	vec3 c = texture(mau, UV).rgb * nhuom;
	vec3 s = texture(srm, UV).rgb;
	float k = COLOR.r * khe_manh;
	c *= mix(vec3(1.0), vec3(0.66, 0.44, 0.38), k);
	vec2 m = vec2(abs(UV.x - 0.5) - 0.135, UV.y - 0.53) / vec2(0.075, 0.06);
	c = mix(c, c * vec3(1.05, 0.80, 0.76), hong * exp(-dot(m, m)));
	// môi: ảnh gốc thâm, đưa về màu môi người lớn tuổi
	float moi = smoothstep(0.52, 0.64, (c.r - c.g) / max(c.r, 0.01)) * step(0.545, UV.y) * step(UV.y, 0.63) * step(abs(UV.x - 0.5), 0.1);
	c = mix(c, c * vec3(1.45, 1.75, 1.65), moi * moi_sang);
	// viền mí trong: ảnh gốc hồng gắt, đưa về gần màu da
	float vm = smoothstep(0.066, 0.076, abs(UV.x - 0.5)) * (1.0 - smoothstep(0.166, 0.172, abs(UV.x - 0.5))) * smoothstep(0.3735, 0.3765, UV.y) * (1.0 - smoothstep(0.390, 0.3935, UV.y)) * vien_mi;
	c = mix(c, c * vec3(0.84, 0.85, 0.76), vm);
	float t = smoothstep(0.05, 0.95, COLOR.g);
	vec2 tc = texture(chan_toc, UV).rg;
	c = mix(c, mix(c * vec3(0.62, 0.55, 0.52), mau_toc, 0.55), t * 0.75);          // da đầu sẫm dưới tóc
	ALBEDO = mix(c, mix(toc_den, toc_bac, tc.g * tc.g), clamp(tc.r * 1.1, 0.0, 1.0));
	NORMAL_MAP = texture(phap, UV).xyz;
	NORMAL_MAP_DEPTH = phap_manh;
	ROUGHNESS = clamp(mix(0.30, 0.66, s.g) + t * 0.3, 0.28, 0.95);
	SPECULAR = 0.38 * (1.0 - 0.7 * k);
	SSS_STRENGTH = sss * (1.0 - 0.45 * vm) * (1.0 - t) * (1.0 - tc.r);
	float kn = kin * smoothstep(0.05, 0.8, COLOR.b);
	ALBEDO *= mix(vec3(1.0), vec3(0.62, 0.48, 0.44), kn);
	AO = (1.0 - 0.5 * k) * (1.0 - 0.7 * kn); AO_LIGHT_AFFECT = 0.3;
}
