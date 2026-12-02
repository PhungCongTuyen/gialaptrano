// Bầu trời: dải màu theo giờ, mặt trời, sao, mặt trăng có pha thật (phần sáng tính theo hướng mặt trời),
// mây trôi (độ phủ theo thời tiết từng ngày), trời mưa thì xám và mờ. Điều khiển từ scripts/thoi_tiet.gd.
shader_type sky;
render_mode use_debanding;

uniform vec3 mau_dinh : source_color = vec3(0.28, 0.52, 0.85);
uniform vec3 mau_chan : source_color = vec3(0.72, 0.82, 0.92);
uniform vec3 mau_dat : source_color = vec3(0.2, 0.18, 0.16);
uniform vec3 huong_mt = vec3(0.0, 1.0, 0.0);      // hướng tới mặt trời
uniform vec3 mau_mt : source_color = vec3(1.0, 0.93, 0.82);
uniform vec3 huong_trang = vec3(0.0, -1.0, 0.0);  // hướng tới mặt trăng
uniform float dem : hint_range(0.0, 1.0) = 0.0;
uniform float may : hint_range(0.0, 1.0) = 0.3;   // độ phủ mây
uniform float mua : hint_range(0.0, 1.0) = 0.0;   // cường độ mưa
uniform vec2 gio = vec2(1.0, 0.35);               // hướng mây trôi
uniform float chop = 0.0;                         // chớp (sấm sét)
uniform vec3 mau_may_sang : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 mau_may_toi : source_color = vec3(0.6, 0.64, 0.7);

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float h31(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p, int n) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < n; i++) {
		s += a * vnoise(p);
		p = p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return s;
}

void sky() {
	vec3 d = EYEDIR;
	float h = d.y;
	bool tho = AT_CUBEMAP_PASS;   // lượt nướng ánh sáng môi trường: bỏ chi tiết nhỏ cho nhẹ

	// ---- dải màu trời
	vec3 col;
	if (h >= 0.0) {
		col = mix(mau_chan, mau_dinh, pow(clamp(h, 0.0, 1.0), 0.55));
	} else {
		col = mix(mau_chan, mau_dat, clamp(-h * 5.0, 0.0, 1.0));
	}
	float troi_xam = clamp(may * 0.7 + mua * 0.6, 0.0, 1.0);
	vec3 xam = mix(vec3(0.62, 0.65, 0.68), vec3(0.07, 0.07, 0.08), dem);
	col = mix(col, mix(xam, mau_chan, 0.25), troi_xam * 0.75);

	// ---- mặt trời: quầng + đĩa
	float sd = dot(d, huong_mt);
	float thay_mt = clamp(huong_mt.y * 6.0 + 0.6, 0.0, 1.0) * (1.0 - dem);
	col += mau_mt * (pow(max(sd, 0.0), 300.0) * 0.8 + pow(max(sd, 0.0), 10.0) * 0.18) * thay_mt * (1.0 - troi_xam * 0.8);
	vec3 nen = vec3(0.0);   // những thứ nằm sau mây
	nen += mau_mt * 12.0 * smoothstep(0.99955, 0.99975, sd) * thay_mt;

	// ---- sao
	if (!tho && h > 0.0 && dem > 0.05) {
		vec3 q = floor(d * 900.0);
		float s = h31(q);
		float sao = step(0.99935, s) * pow(h31(q + 7.0), 2.0);
		sao *= 0.75 + 0.25 * sin(TIME * (2.0 + s * 9.0) + s * 40.0);
		nen += vec3(0.85, 0.9, 1.0) * sao * dem * smoothstep(0.0, 0.25, h) * 1.1;
	}

	// ---- mặt trăng: đĩa có pha (phần được mặt trời chiếu), vết biển trăng, ánh sáng tro; quầng mờ
	float R = 0.022;
	float md = dot(d, huong_trang);
	if (md > 0.99) {
		vec3 tr = normalize(cross(huong_trang, vec3(0.0, 1.0, 0.0)) + vec3(1e-4));
		vec3 tu = cross(tr, huong_trang);
		vec2 p = vec2(dot(d, tr), dot(d, tu)) / R;
		float r2 = dot(p, p);
		if (r2 < 1.0) {
			vec3 n = p.x * tr + p.y * tu - sqrt(1.0 - r2) * huong_trang;   // pháp tuyến mặt cầu hướng về phía mình
			float sang = smoothstep(-0.04, 0.06, dot(n, huong_mt));
			float bien = fbm(p * 2.2 + 3.0, 4);
			vec3 mat_trang = vec3(0.92, 0.9, 0.84) * (0.72 + 0.28 * smoothstep(0.35, 0.65, bien));
			float vien = smoothstep(1.0, 0.94, r2);
			nen += mat_trang * (sang * 1.05 + 0.03) * vien * smoothstep(-0.02, 0.05, huong_trang.y);
		}
	}
	// quầng sáng quanh trăng (mạnh theo phần sáng: trăng tròn sáng hơn trăng khuyết)
	float sang_tong = clamp(0.5 - 0.5 * dot(huong_trang, huong_mt), 0.0, 1.0);
	col += vec3(0.55, 0.6, 0.7) * pow(max(md, 0.0), 2500.0) * sang_tong * 0.35 * dem * smoothstep(-0.02, 0.05, huong_trang.y);
	col += vec3(0.25, 0.28, 0.35) * pow(max(md, 0.0), 80.0) * sang_tong * 0.07 * dem * smoothstep(-0.02, 0.05, huong_trang.y);

	// ---- mây
	float che = 0.0;
	vec3 mau_may = mau_may_toi;
	if (h > 0.0) {
		vec2 uv = d.xz / (h + 0.18) * 2.2 + gio * TIME * 0.012;
		int oc = tho ? 3 : 6;
		vec2 un = vec2(fbm(uv * 0.7 + 3.1, 3), fbm(uv * 0.7 + 8.7, 3));
		uv += (un - 0.5) * 0.9;
		float n = fbm(uv * 1.3, oc);
		// fbm tập trung quanh 0,5: ngưỡng 0,62 (nắng, lác đác vài cụm) .. 0,36 (gần kín trời)
		float nguong = mix(0.62, 0.36, may);
		che = smoothstep(nguong, nguong + 0.1, n);
		// lớp mây tầng phủ kín khi trời âm u / mưa
		float tang = smoothstep(0.62, 1.0, may) * (0.8 + 0.2 * fbm(uv * 0.6 + 5.0, oc));
		che = max(che, tang);
		che *= smoothstep(0.0, 0.12, h);
		// đổ bóng trong mây: lấy mẫu dịch về phía mặt trời / trăng
		vec3 nguon = dem > 0.5 ? huong_trang : huong_mt;
		float n2 = fbm((uv + nguon.xz * 0.06) * 1.3, oc);
		float bong = clamp((n - n2) * 4.0 + 0.55, 0.0, 1.0);
		bong = mix(bong, 0.3 + 0.5 * smoothstep(0.35, 0.7, n), smoothstep(0.62, 1.0, may) * 0.7);   // tầng mây xám có mảng sáng tối
		mau_may = mix(mau_may_toi, mau_may_sang, bong);
		mau_may = mix(mau_may, mau_may_toi * 0.55, mua * 0.8);
		// viền bạc khi mây đi qua gần mặt trời
		mau_may += mau_mt * pow(max(sd, 0.0), 14.0) * 0.5 * (1.0 - che) * thay_mt;
	}
	col = mix(col + nen, mau_may, che);
	// mưa: hơi nước làm mờ nhạt cả bầu trời, gần chân trời đặc hơn
	col = mix(col, mix(xam, mau_chan, 0.3) * 0.9, mua * (0.35 + 0.4 * (1.0 - clamp(h * 3.0, 0.0, 1.0))));
	// chớp sấm
	col += vec3(0.75, 0.78, 0.95) * chop * (0.6 + 0.4 * che);
	COLOR = col;
}
