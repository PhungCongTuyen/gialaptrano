// Đổi màu quần áo cho nhân vật Tripo (ảnh màu đã nướng sẵn, không có mặt nạ vùng quần áo).
// Vùng được đổi = những điểm ảnh có sắc xanh dương (áo sơ mi xanh nhạt, quần xanh than của model gốc):
//   sáng -> áo, tối -> quần. Da (cam), tóc (đen, không sắc), giày / thắt lưng (nâu) giữ nguyên.
// Mỗi vùng: sắc mới (hue tuyệt đối 0..1), nhân độ đậm (sat), nhân độ sáng (val); bat = 0 thì giữ nguyên.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_orm : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool co_normal = false;
uniform bool co_orm = false;
uniform float nham_toi_thieu = 0.62;

// x = hue mới, y = nhân sat, z = nhân val, w = bật (0/1)
uniform vec4 ao = vec4(0.0, 1.0, 1.0, 0.0);
uniform vec4 quan = vec4(0.0, 1.0, 1.0, 0.0);
// ranh giới sáng/tối giữa áo và quần (độ sáng của điểm ảnh gốc)
uniform float nguong_sang = 0.38;

vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv2rgb(vec3 c) {
	vec3 p = abs(fract(c.xxx + vec3(1.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0);
	return c.z * mix(vec3(1.0), clamp(p - 1.0, 0.0, 1.0), c.y);
}

void fragment() {
	vec3 col = texture(tex_albedo, UV).rgb;
	vec3 hsv = rgb2hsv(col);
	// sắc xanh dương: hue 0,50..0,72, có độ đậm tối thiểu (xám / trắng / đen không bị đổi)
	float xanh = smoothstep(0.47, 0.52, hsv.x) * (1.0 - smoothstep(0.70, 0.75, hsv.x)) * smoothstep(0.06, 0.13, hsv.y);
	float sang = smoothstep(nguong_sang - 0.06, nguong_sang + 0.06, hsv.z);
	vec3 ra = col;
	if (ao.w > 0.5) {
		vec3 h = vec3(ao.x, clamp(hsv.y * ao.y, 0.0, 1.0), clamp(hsv.z * ao.z, 0.0, 1.0));
		ra = mix(ra, hsv2rgb(h), xanh * sang);
	}
	if (quan.w > 0.5) {
		vec3 h = vec3(quan.x, clamp(hsv.y * quan.y, 0.0, 1.0), clamp(hsv.z * quan.z, 0.0, 1.0));
		ra = mix(ra, hsv2rgb(h), xanh * (1.0 - sang));
	}
	ALBEDO = ra;
	if (co_orm) {
		vec3 orm = texture(tex_orm, UV).rgb;
		ROUGHNESS = max(orm.g, nham_toi_thieu);
		METALLIC = 0.0;
	} else {
		ROUGHNESS = 0.8;
	}
	if (co_normal) {
		NORMAL_MAP = texture(tex_normal, UV).rgb;
	}
}
