shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform sampler2D mau : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 nhuom = vec3(0.62, 0.78, 0.5);
varying float v;

uniform vec4 o_nha[16];      // các dãy nhà (x0, z0, x1, z1): lá lọt vào trong thì bỏ
varying vec3 wp_nha;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float cao = smoothstep(0.2, 1.0, VERTEX.y * 0.25);
	VERTEX.x += sin(TIME * 1.3 + w.x * 0.7 + w.z) * 0.014 * cao + sin(TIME * 3.1 + w.y * 5.0 + w.x * 3.0) * 0.004;
	VERTEX.z += cos(TIME * 1.1 + w.z * 0.6) * 0.012 * cao;
	v = fract(sin(dot(floor(w * 1.7), vec3(12.9, 78.2, 37.7))) * 43758.5);
	wp_nha = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	for (int i = 0; i < 16; i++) {
		vec4 o = o_nha[i];
		if (wp_nha.x > o.x && wp_nha.x < o.z && wp_nha.z > o.y && wp_nha.z < o.w) {
			discard;
		}
	}
	vec4 t = texture(mau, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	ALBEDO = t.rgb * nhuom * mix(0.75, 1.15, v);
	ROUGHNESS = 0.85;
	SPECULAR = 0.12;
	BACKLIGHT = t.rgb * vec3(0.28, 0.36, 0.10);
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
