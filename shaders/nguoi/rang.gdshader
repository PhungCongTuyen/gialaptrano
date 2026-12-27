shader_type spatial;
// Răng, lưỡi, lợi: càng sâu trong miệng càng tối (COLOR.b = 1 ở răng cửa, 0 ở họng)
uniform sampler2D mau : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D phap : hint_normal, filter_linear_mipmap_anisotropic;
void fragment() {
	vec3 c = texture(mau, UV).rgb;
	float s = mix(0.05, 1.0, smoothstep(0.15, 1.0, COLOR.b));
	float rang = smoothstep(0.30, 0.55, c.g / max(c.r, 0.01));
	ALBEDO = mix(c * vec3(0.80, 0.62, 0.60), max(c, vec3(0.26, 0.22, 0.17)) * vec3(0.80, 0.70, 0.60), rang) * s;
	NORMAL_MAP = texture(phap, UV).xyz;
	NORMAL_MAP_DEPTH = 0.7;
	ROUGHNESS = 0.25;
	SPECULAR = 0.45 * s;
	AO = s * 0.75; AO_LIGHT_AFFECT = 0.7;
}
