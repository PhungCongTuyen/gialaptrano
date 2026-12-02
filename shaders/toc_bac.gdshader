shader_type spatial;
// Tóc bạc cho người già (model MPFB): giữ độ trong suốt sợi tóc từ ảnh gốc, đổi màu sang xám bạc,
// vẫn giữ một phần sáng tối của sợi tóc gốc để không bị bệt màu.
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mau : source_color = vec3(0.62, 0.6, 0.57);
uniform float bac = 0.85;

void fragment() {
	vec4 t = texture(tex_albedo, UV);
	float l = dot(t.rgb, vec3(0.3333));
	ALBEDO = mix(t.rgb, mau * (0.7 + l * 1.4), bac);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.22;
	ROUGHNESS = 0.48;
	SPECULAR = 0.45;
}
