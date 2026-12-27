shader_type spatial;
// Tóc / mày / mi dạng tấm: vệt sáng theo hướng sợi, tóc bạc xen từng sợi. anh: R độ phủ, G sắc từng sợi, B gốc -> ngọn
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D anh : filter_linear_mipmap_anisotropic;
uniform sampler2D huong : filter_linear_mipmap;
uniform bool co_huong = false;
uniform vec3 nen = vec3(0.021, 0.0175, 0.0155);
uniform vec3 bac = vec3(0.30, 0.29, 0.275);
uniform float ti_bac = 0.0;
uniform bool tu_da = false;
uniform float bong = 0.36;
uniform float dam = 1.0;
varying vec3 soi;
varying vec3 huong_soi;
void vertex() { soi = (MODELVIEW_MATRIX * vec4(BINORMAL, 0.0)).xyz; }
void fragment() {
	vec3 sv = soi;
	vec4 t = texture(anh, UV);
	float lod = max(textureQueryLod(anh, UV).x, 0.0);
	if (co_huong) {
		vec3 h = texture(huong, UV).rgb * 2.0 - 1.0;
		sv = (VIEW_MATRIX * MODEL_MATRIX * vec4(h.x, h.z, h.y, 0.0)).xyz;
	}
	float f = fract(t.g * 4.3 + floor(UV.x * 40.0) * 0.137);
	float r = 0.10;
	float b = mix(1.0 - smoothstep(ti_bac - r, ti_bac + r, f), ti_bac, clamp(0.25 + lod * 0.35, 0.0, 1.0));
	ALBEDO = mix(nen, bac, ti_bac > 0.0 ? b : 0.0) * (0.55 + 0.9 * t.g);
	ALPHA = clamp(t.r * dam * (1.0 + lod * 0.4), 0.0, 1.0);
	if (tu_da) {                      // từng sợi bắt đầu so le trong 2 cm đầu, gốc sẫm hơn
		float dai = COLOR.r * 5.0;       // cm tính từ gốc
		float n = fract(t.g * 3.1 + COLOR.g * 7.7);
		ALPHA *= smoothstep(n * 1.5, n * 1.5 + 0.7, dai + 0.12);
		ALBEDO *= mix(0.72, 1.0, smoothstep(0.0, 2.5, dai));
	}
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ROUGHNESS = 0.75; SPECULAR = 0.05;
	huong_soi = sv;
	AO = 0.75; AO_LIGHT_AFFECT = 0.25;
}
float ks(vec3 T, vec3 H, float e) { float d = dot(T, H); return smoothstep(-1.0, 0.0, d) * pow(sqrt(max(0.0, 1.0 - d * d)), e); }
void light() {
	float nl = clamp(dot(NORMAL, LIGHT) * 0.7 + 0.3, 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * nl / PI;
	vec3 T = normalize(huong_soi + vec3(1e-4)); vec3 H = normalize(LIGHT + VIEW);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * nl * bong * (vec3(0.016) * ks(normalize(T + NORMAL * 0.12), H, 90.0) + ALBEDO * 0.55 * ks(normalize(T - NORMAL * 0.15), H, 22.0));
}
