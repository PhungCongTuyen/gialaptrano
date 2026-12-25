shader_type spatial;
// chụp đèn trần / đèn tuýp trong nhà dân: từng bóng bật tắt riêng
instance uniform float bat = 0.0;
instance uniform vec4 mau_den : source_color = vec4(1.0, 0.95, 0.85, 1.0);
void fragment() {
	ALBEDO = vec3(0.86, 0.86, 0.83);
	ROUGHNESS = 0.4;
	EMISSION = mau_den.rgb * bat;
}
