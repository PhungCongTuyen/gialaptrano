shader_type spatial;
// Cốc thuỷ tinh vỉa hè: trong, viền sáng, thành dày hơi xanh, có vệt mờ nước đọng nên nhìn rõ trên tay và trong chậu
render_mode cull_back, specular_schlick_ggx;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	float soc = 0.5 + 0.5 * sin(UV.x * 150.0);
	ALBEDO = mix(vec3(0.60, 0.72, 0.70), vec3(0.93, 0.98, 0.97), f);
	ALPHA = clamp(0.20 + 0.72 * f + 0.05 * soc, 0.0, 0.92);
	ROUGHNESS = 0.08;
	SPECULAR = 0.75;
	RIM = 0.4;
}
