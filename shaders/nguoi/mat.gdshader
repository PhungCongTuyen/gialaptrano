shader_type spatial;
// Nhãn cầu: mống mắt lõm sau giác mạc, lòng trắng tối dần dưới mí, mặt ướt
uniform sampler2D mau : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D phap : hint_normal, filter_linear_mipmap_anisotropic;
uniform float mong = 0.158;           // bán kính mống mắt trong UV
uniform float dong_tu = 1.0;          // co giãn đồng tử
uniform float mi_tren = 0.10;         // bóng mí trên (đổi theo độ mở mắt)
uniform float mi_duoi = -0.105;
uniform float do_mat = 0.22;          // độ đỏ lòng trắng: 1 = như ảnh gốc, 0 = không đỏ
varying vec3 vi;
void vertex() { vi = VERTEX; }
void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p);
	// khúc xạ: nhìn nghiêng thì mống mắt lệch sâu vào trong
	vec3 v = normalize(vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), max(dot(VIEW, NORMAL), 0.25)));
	float trong = 1.0 - smoothstep(mong * 0.92, mong * 1.04, r);
	vec2 q = p - v.xy / v.z * 0.022 * trong * (1.0 - r / mong);
	float rq = length(q);
	float co = mix(1.0, mix(dong_tu, 1.0, smoothstep(0.0, mong, rq)), trong);
	vec3 c = texture(mau, 0.5 + q / co).rgb;
	// lòng trắng: ảnh gốc hồng và nhiều gân máu, rút bớt đỏ, chỉ giữ hồng nhẹ sát khoé
	float xam = dot(c, vec3(0.45, 0.35, 0.20));
	float giu = mix(do_mat, max(do_mat, 0.6), smoothstep(0.33, 0.46, r));
	vec3 trang = mix(xam * vec3(1.13, 1.05, 0.93), c, giu);
	c = mix(trang * vec3(1.02, 0.99, 0.94), c * vec3(1.15, 0.95, 0.85), trong);
	vec3 w = (MODEL_MATRIX * vec4(vi, 0.0)).xyz;       // cao thấp theo đầu, không xoay theo mắt
	float bt = smoothstep(mi_tren - 0.075, mi_tren + 0.02, w.y / 0.0125 * 0.1) * mix(0.58, 0.72, trong);
	float bd = smoothstep(mi_duoi + 0.05, mi_duoi - 0.02, w.y / 0.0125 * 0.1) * 0.35;
	float bn = smoothstep(0.17, 0.32, abs(p.x)) * 0.28;
	ALBEDO = c * (1.0 - bt) * (1.0 - bd) * (1.0 - bn);
	NORMAL_MAP = mix(texture(phap, UV).xyz, vec3(0.5, 0.5, 1.0), max(trong, 0.4));
	NORMAL_MAP_DEPTH = 0.6;
	ROUGHNESS = mix(0.13, 0.035, trong);
	SPECULAR = 0.62 * (1.0 - bt * 0.8);
	AO = 1.0 - bt * 0.8; AO_LIGHT_AFFECT = 0.6;
}
