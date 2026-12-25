shader_type canvas_item;
// Nền sau bảng tùy chọn / tạm dừng: nhòe khung cảnh rồi phủ tối.
uniform sampler2D man : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec4 mau : source_color = vec4(0.05, 0.05, 0.06, 1.0);
uniform float toi = 0.8;
void fragment() {
	vec3 c = vec3(0.0);
	float t = 0.0;
	for (int i = -2; i <= 2; i++) {
		for (int j = -2; j <= 2; j++) {
			float w = exp(-float(i * i + j * j) * 0.25);
			c += textureLod(man, SCREEN_UV + vec2(float(i), float(j)) * SCREEN_PIXEL_SIZE * 7.0, 3.2).rgb * w;
			t += w;
		}
	}
	COLOR = vec4(mix(c / t, mau.rgb, toi), COLOR.a);
}
