extends "res://scripts/mg_nen.gd"
## Việc "Dán banner lên khung" (quán photo): 10 banner, mỗi cái một khung gỗ khác hình (chữ nhật, vuông, dải dài,
## tròn, tam giác, lục giác, vòm, bầu dục, thoi, ngôi sao). Mỗi banner 3 bước:
##   1) Bôi keo: giữ chuột trái rê dọc khung cho kín keo (lem ra ngoài khung bị tính lem).
##   2) Căng banner: banner đi theo chuột, lăn chuột / Q E để xoay; khớp khung thì bấm chuột trái đặt xuống.
##   3) Bắn ghim: lần lượt từng điểm ghim (đối xứng hai bên cho căng), vòng tròn co dần, bấm khi vòng chạm
##      vạch giữa là ghim chặt; sớm / muộn là lỏng; bấm trượt khỏi điểm là hỏng ghim.
## xong_mot({"q": 0..1}) khi xong một banner.

const TAM: Vector2 = Vector2(640, 372)        # tâm khung trên bàn (giữa màn hình)
const BANNER: Array = [
	["KHAI TRƯƠNG", Color(0.82, 0.1, 0.1), Color(1.0, 0.86, 0.2)],
	["SALE 50%", Color(1.0, 0.82, 0.1), Color(0.8, 0.08, 0.08)],
	["CHÚC MỪNG SINH NHẬT", Color(0.95, 0.45, 0.62), Color.WHITE],
	["TUYỂN NHÂN VIÊN", Color(0.12, 0.35, 0.75), Color.WHITE],
	["TRÀ SỮA TRÂN CHÂU", Color(0.55, 0.36, 0.22), Color(1.0, 0.93, 0.8)],
	["HỌC THÊM TOÁN VĂN", Color(0.15, 0.55, 0.3), Color.WHITE],
	["CẮT TÓC NAM", Color(0.12, 0.12, 0.14), Color(0.95, 0.75, 0.25)],
	["SỬA XE MÁY", Color(0.95, 0.5, 0.1), Color(0.1, 0.1, 0.12)],
	["CHO THUÊ NHÀ", Color(0.1, 0.55, 0.6), Color.WHITE],
	["BÚN CHẢ HÀ NỘI", Color(0.98, 0.95, 0.85), Color(0.75, 0.15, 0.1)],
]
const HINH_DE: Array = ["chu_nhat", "vuong", "dai"]
const HINH_KHO: Array = ["tron", "tam_giac", "luc_giac", "vom", "bau_duc", "thoi", "sao"]
const TEN_HINH: Dictionary = {"chu_nhat": "Chữ nhật", "vuong": "Vuông", "dai": "Dải dài", "tron": "Tròn",
	"tam_giac": "Tam giác", "luc_giac": "Lục giác", "vom": "Vòm cửa", "bau_duc": "Bầu dục", "thoi": "Thoi", "sao": "Ngôi sao"}

var thu_tu: Array = []          # hình theo thứ tự làm
var i_bn: int = 0
var buoc: String = "keo"        # keo | can | ghim | kq | het
var buoc_t: float = 0.0
var hinh: PackedVector2Array = PackedVector2Array()
var mau_vien: Array = []        # điểm mẫu dọc khung: Vector2
var keo: Array = []             # bool theo điểm mẫu
var lem: Array = []             # vết keo lem: Vector2
var lem_dai: float = 0.0
var chuot: Vector2 = TAM
var giu: bool = false
var _chuot_cu: Vector2 = Vector2.ZERO
# căng
var bn_pos: Vector2 = Vector2.ZERO
var bn_goc: float = 0.0
var q_can: float = 1.0
var lan_can: int = 0
# ghim
var diem_ghim: Array = []       # {p, tiep (hướng cạnh), q (-1 chưa)}
var thu_ghim: Array = []
var i_ghim: int = 0
var vong_t: float = 0.0
var ghim_hong: int = 0
var q_cuoi: float = 0.0


func _bat_dau() -> void:
	don_vi = "banner"
	nhan_dem = "Banner"
	hd_dong = [
		"Mỗi banner có một khung gỗ hình khác nhau. Làm lần lượt 3 bước cho từng cái.",
		"Bôi keo: giữ chuột trái, rê dọc theo khung gỗ cho kín keo. Đừng để keo lem ra ngoài.",
		"Căng banner: banner đi theo chuột, lăn chuột hoặc Q / E để xoay. Khung sáng xanh là khớp, bấm chuột để đặt.",
		"Bắn ghim: bấm vào điểm ghim khi vòng tròn co lại chạm vạch xanh thì ghim chặt.",
		"Dán xong 10 banner là xong việc. Làm càng chuẩn, tiền công càng cao (tối đa 2 triệu).",
	]
	var de: Array = HINH_DE.duplicate()
	var kho: Array = HINH_KHO.duplicate()
	var r: RandomNumberGenerator = rng_tu(GameState.day * 313 + 5)
	_xao(de, r)
	_xao(kho, r)
	thu_tu = de + kho
	i_bn = da_lam
	_banner_moi()


func _xao(a: Array, r: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j: int = r.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t


func _banner_moi() -> void:
	hinh = _tao_hinh(str(thu_tu[i_bn % thu_tu.size()]))
	mau_vien = []
	for k in hinh.size():
		var a: Vector2 = hinh[k]
		var b: Vector2 = hinh[(k + 1) % hinh.size()]
		var n: int = maxi(1, int(a.distance_to(b) / 8.0))
		for j in n:
			mau_vien.append(TAM + a.lerp(b, float(j) / float(n)))
	keo = []
	keo.resize(mau_vien.size())
	keo.fill(false)
	lem = []
	lem_dai = 0.0
	lan_can = 0
	ghim_hong = 0
	_vao_buoc("keo")


func _vao_buoc(b: String) -> void:
	buoc = b
	buoc_t = 0.0
	match b:
		"keo":
			goi_y = "Giữ chuột trái và rê dọc theo khung gỗ để bôi keo. Bôi kín cả khung, đừng để keo lem ra ngoài."
		"can":
			goi_y = "Banner đi theo chuột. Lăn chuột hoặc Q / E để xoay cho thẳng, khớp khung thì bấm chuột trái để đặt."
			var r: RandomNumberGenerator = rng_tu(i_bn * 71 + GameState.day)
			bn_goc = deg_to_rad(r.randf_range(7.0, 15.0) * (1.0 if r.randf() < 0.5 else -1.0))
			bn_pos = chuot
		"ghim":
			goi_y = "Bấm chuột trái vào điểm ghim khi vòng tròn co lại chạm vạch giữa. Đóng đối xứng hai bên cho banner căng."
			_tao_ghim()
		"kq":
			goi_y = ""


func _tao_hinh(loai: String) -> PackedVector2Array:
	var p: PackedVector2Array = PackedVector2Array()
	match loai:
		"chu_nhat":
			p = PackedVector2Array([Vector2(-270, -160), Vector2(270, -160), Vector2(270, 160), Vector2(-270, 160)])
		"vuong":
			p = PackedVector2Array([Vector2(-185, -185), Vector2(185, -185), Vector2(185, 185), Vector2(-185, 185)])
		"dai":
			p = PackedVector2Array([Vector2(-360, -88), Vector2(360, -88), Vector2(360, 88), Vector2(-360, 88)])
		"tron":
			for i in 48:
				p.append(Vector2.from_angle(TAU * i / 48.0) * 195.0)
		"tam_giac":
			p = PackedVector2Array([Vector2(0, -215), Vector2(250, 175), Vector2(-250, 175)])
		"luc_giac":
			for i in 6:
				p.append(Vector2.from_angle(TAU * i / 6.0) * 210.0)
		"vom":
			p.append(Vector2(-190, 190))
			p.append(Vector2(190, 190))
			for i in 25:
				p.append(Vector2(0, -20) + Vector2.from_angle(-PI * i / 24.0) * 190.0)
		"bau_duc":
			for i in 48:
				var a: float = TAU * i / 48.0
				p.append(Vector2(cos(a) * 310.0, sin(a) * 185.0))
		"thoi":
			p = PackedVector2Array([Vector2(0, -215), Vector2(320, 0), Vector2(0, 215), Vector2(-320, 0)])
		"sao":
			for i in 10:
				var a2: float = -PI / 2.0 + TAU * i / 10.0
				p.append(Vector2.from_angle(a2) * (225.0 if i % 2 == 0 else 98.0))
	return p


func _tao_ghim() -> void:
	diem_ghim = []
	var chu_vi: float = 0.0
	for k in hinh.size():
		chu_vi += hinh[k].distance_to(hinh[(k + 1) % hinh.size()])
	var n: int = clampi(int(round(chu_vi / 120.0)), 6, 14)
	if n % 2 == 1:
		n += 1
	for i in n:
		var idx: int = int(float(i) / float(n) * mau_vien.size()) % mau_vien.size()
		var a: Vector2 = mau_vien[idx]
		var b: Vector2 = mau_vien[(idx + 2) % mau_vien.size()]
		diem_ghim.append({"p": a, "tiep": (b - a).normalized(), "q": -1.0})
	thu_ghim = []
	var h: int = n / 2
	for i in h:
		thu_ghim.append(i)
		thu_ghim.append(i + h)
	i_ghim = 0
	vong_t = 0.0


# ---------------------------------------------------------------- cập nhật / điều khiển

func _cap_nhat(d: float) -> void:
	buoc_t += d
	dem_hien = da_lam if buoc in ["kq", "het"] else -1
	match buoc:
		"can":
			bn_pos = bn_pos.lerp(chuot, minf(1.0, d * 14.0))
		"ghim":
			vong_t += d
		"kq":
			if buoc_t >= 1.8:
				i_bn += 1
				if da_lam < tong:
					_banner_moi()
				else:
					buoc = "het"


func _chuot(p: Vector2, e: InputEvent) -> void:
	chuot = p
	if e is InputEventMouseButton:
		var mb: InputEventMouseButton = e
		if mb.button_index == MOUSE_BUTTON_LEFT:
			giu = mb.pressed
			_chuot_cu = p
			if mb.pressed:
				match buoc:
					"keo":
						_quet_keo(p, p)
					"can":
						_dat_banner()
					"ghim":
						_ban_ghim(p)
		elif mb.pressed and buoc == "can":
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				bn_goc -= deg_to_rad(1.0)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				bn_goc += deg_to_rad(1.0)
	elif e is InputEventMouseMotion and giu and buoc == "keo":
		_quet_keo(_chuot_cu, p)
		_chuot_cu = p


func _phim(k: int) -> void:
	if buoc == "can":
		if k == KEY_Q:
			bn_goc -= deg_to_rad(1.0)
		elif k == KEY_E:
			bn_goc += deg_to_rad(1.0)


func _quet_keo(a: Vector2, b: Vector2) -> void:
	var dai: float = a.distance_to(b)
	var n: int = maxi(1, int(dai / 4.0))
	for s in n + 1:
		var p: Vector2 = a.lerp(b, float(s) / float(n))
		var gan: float = 1e9
		for i in mau_vien.size():
			var dd: float = p.distance_to(mau_vien[i])
			if dd < gan:
				gan = dd
			if dd <= 19.0:
				keo[i] = true
		if gan > 28.0 and s > 0:
			lem_dai += dai / float(n)
			if lem.size() < 400 and (lem.is_empty() or (lem[lem.size() - 1] as Vector2).distance_to(p) > 6.0):
				lem.append(p)
	if _phu_keo() >= 0.96:
		keo.fill(true)
		noi("Keo đủ rồi!", TAM + Vector2(0, -40), XANH, 34)
		bip(880.0, 0.1, 0.2)
		bip(1320.0, 0.15, 0.2)
		giu = false
		_vao_buoc("can")


func _phu_keo() -> float:
	var c: int = 0
	for v in keo:
		if v:
			c += 1
	return float(c) / float(maxi(keo.size(), 1))


func _lech() -> Vector2:
	# (khoảng cách px, góc độ)
	var g: float = absf(rad_to_deg(wrapf(bn_goc, -PI, PI)))
	if str(thu_tu[i_bn % thu_tu.size()]) == "tron":
		g = 0.0
	return Vector2(bn_pos.distance_to(TAM), g)


func _dat_banner() -> void:
	bn_pos = chuot
	var l: Vector2 = _lech()
	if l.x <= 30.0 and l.y <= 6.0:
		q_can = clampf(1.0 - l.x / 45.0 - l.y / 12.0, 0.35, 1.0) - 0.05 * float(lan_can)
		q_can = maxf(q_can, 0.3)
		var nhan: String = "Thẳng tắp!" if q_can >= 0.85 else ("Hơi lệch" if q_can >= 0.6 else "Lệch nhiều")
		noi(nhan, TAM + Vector2(0, -30), XANH if q_can >= 0.85 else VANG, 32)
		bip(700.0, 0.12, 0.25)
		bn_pos = TAM
		_vao_buoc("ghim")
	else:
		lan_can += 1
		noi("Lệch quá, căng lại!", chuot + Vector2(0, -30), DO, 28)
		bip(200.0, 0.2, 0.3, "vuong")


func _ban_ghim(p: Vector2) -> void:
	if i_ghim >= thu_ghim.size():
		return
	var g: Dictionary = diem_ghim[thu_ghim[i_ghim]]
	bip(90.0, 0.09, 0.5, "on")
	if p.distance_to(g["p"]) > 30.0:
		ghim_hong += 1
		noi("Trượt!", p + Vector2(0, -24), DO, 24)
		return
	var r: float = _ban_kinh_vong()
	var q: float
	var nhan: String
	if r >= 6.0 and r <= 17.0:
		q = 1.0
		nhan = "Chặt!"
	elif r <= 27.0:
		q = 0.6
		nhan = "Hơi lỏng"
	else:
		q = 0.3
		nhan = "Lỏng"
	g["q"] = q
	noi(nhan, (g["p"] as Vector2) + Vector2(0, -26), XANH if q >= 1.0 else (VANG if q >= 0.6 else DO), 24)
	i_ghim += 1
	vong_t = 0.0
	if i_ghim >= thu_ghim.size():
		_xong_banner()


func _ban_kinh_vong() -> float:
	var chu_ky: float = maxf(0.72, 1.05 - 0.03 * float(i_bn))
	var k: float = fmod(vong_t, chu_ky) / chu_ky
	return 52.0 * (1.0 - k)


func _xong_banner() -> void:
	var tq: float = 0.0
	for g in diem_ghim:
		tq += float(g["q"])
	var q_ghim: float = tq / float(maxi(diem_ghim.size(), 1)) - 0.04 * float(ghim_hong)
	var q_keo: float = clampf(1.0 - lem_dai / 900.0, 0.4, 1.0)
	q_cuoi = clampf(0.25 * q_keo + 0.3 * q_can + 0.45 * q_ghim, 0.2, 1.0)
	da_lam += 1
	bip(1046.0, 0.12, 0.25)
	bip(1568.0, 0.25, 0.2)
	xong_mot.emit({"q": q_cuoi})
	_vao_buoc("kq")


# ---------------------------------------------------------------- vẽ

func _ve() -> void:
	# ảnh nền render Blender: bàn gỗ sồi, cuộn bạt, băng dính, kéo, hộp ghim, bút chì
	draw_texture_rect(tex("nen_banner"), Rect2(0, 0, W, H), false)
	var dang_ve_bn: bool = buoc in ["ghim", "kq", "het"]
	_ve_khung_go()
	if buoc == "keo" or buoc == "can":
		_ve_keo()
	if dang_ve_bn:
		_ve_banner(TAM, 0.0, 1.0, 0.0)
		_ve_ghim()
	if buoc == "can":
		var l: Vector2 = _lech()
		var khop: bool = l.x <= 8.0 and l.y <= 1.5
		draw_polyline(_dong(hinh, TAM, 0.0), Color(0.4, 1.0, 0.5, 0.9) if khop else Color(1, 1, 1, 0.35), 3.0 if khop else 2.0)
		_ve_banner(bn_pos, bn_goc, 0.94, 26.0)
	_ve_chip()
	_ve_con_tro()


func _dong(pts: PackedVector2Array, tam: Vector2, goc: float) -> PackedVector2Array:
	var o: PackedVector2Array = PackedVector2Array()
	for p in pts:
		o.append(tam + p.rotated(goc))
	o.append(tam + pts[0].rotated(goc))
	return o


## Hai đường viền (ngoài / trong) của thanh gỗ rộng w quanh đa giác, nối góc vát (miter).
func _vien_doi(pts: PackedVector2Array, w: float) -> Array:
	var n: int = pts.size()
	var ngoai: PackedVector2Array = PackedVector2Array()
	var trong: PackedVector2Array = PackedVector2Array()
	# chiều đa giác: dương = theo chiều kim đồng hồ trên màn hình (y xuống)
	var dt: float = 0.0
	for i in n:
		dt += pts[i].cross(pts[(i + 1) % n])
	var dau: float = 1.0 if dt > 0.0 else -1.0
	for i in n:
		var a: Vector2 = pts[(i - 1 + n) % n]
		var b: Vector2 = pts[i]
		var c: Vector2 = pts[(i + 1) % n]
		var n1: Vector2 = (b - a).normalized().orthogonal() * dau
		var n2: Vector2 = (c - b).normalized().orthogonal() * dau
		var mt: Vector2 = (n1 + n2).normalized()
		var dai: float = clampf((w / 2.0) / maxf(mt.dot(n2), 0.3), 0.0, w * 1.8)
		ngoai.append(b + mt * dai)
		trong.append(b - mt * dai)
	return [ngoai, trong]


func _ve_khung_go() -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for p in hinh:
		pts.append(TAM + p)
	var vd: Array = _vien_doi(pts, 26.0)
	var ngoai: PackedVector2Array = vd[0]
	var trong: PackedVector2Array = vd[1]
	var n: int = pts.size()
	# bóng đổ mềm của khung trên bàn
	for k in 4:
		var o: Vector2 = Vector2(3 + k * 2.5, 5 + k * 3.0)
		for i in n:
			var q: PackedVector2Array = PackedVector2Array([ngoai[i] + o, ngoai[(i + 1) % n] + o, trong[(i + 1) % n] + o, trong[i] + o])
			draw_colored_polygon(q, Color(0, 0, 0, 0.09))
	# từng thanh gỗ: texture chạy dọc thanh, mỗi thanh lệch vân một chút
	var t: Texture2D = tex("thanh_go")
	var ts: Vector2 = t.get_size()
	for i in n:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % n]
		var dai: float = a.distance_to(b)
		var u0: float = float(i) * 0.37
		var q2: PackedVector2Array = PackedVector2Array([ngoai[i], ngoai[(i + 1) % n], trong[(i + 1) % n], trong[i]])
		var huong: Vector2 = (b - a).normalized()
		var uvs: PackedVector2Array = PackedVector2Array()
		for v in q2:
			var dd: float = (v - a).dot(huong)
			var ngang: float = 0.5 + (v - a).dot(huong.orthogonal()) / 30.0
			uvs.append(Vector2(u0 + dd / ts.x * 1.4, ngang))
		var sang: float = 0.92 + 0.16 * absf(huong.x)          # thanh ngang hứng sáng hơn thanh dọc
		draw_colored_polygon(q2, Color(sang, sang, sang), uvs, t)
		# mối ghép góc
		draw_line(ngoai[i], trong[i], Color(0.2, 0.12, 0.05, 0.55), 1.5)
	# gờ cạnh: mép ngoài tối, mép trong có bóng, đường sáng chạy giữa
	var dong_ngoai: PackedVector2Array = ngoai.duplicate()
	dong_ngoai.append(ngoai[0])
	var dong_trong: PackedVector2Array = trong.duplicate()
	dong_trong.append(trong[0])
	draw_polyline(dong_ngoai, Color(0.22, 0.13, 0.06, 0.85), 2.0, true)
	draw_polyline(dong_trong, Color(0.22, 0.13, 0.06, 0.85), 2.0, true)
	var giua: PackedVector2Array = PackedVector2Array()
	for i in n + 1:
		giua.append(ngoai[i % n].lerp(trong[i % n], 0.25))
	draw_polyline(giua, Color(1, 0.95, 0.85, 0.18), 2.0, true)
	# đinh ở các góc (khung ít cạnh)
	if n <= 10:
		for i in n:
			var dn: Vector2 = ngoai[i].lerp(trong[i], 0.5)
			draw_circle(dn + Vector2(0.6, 0.8), 3.2, Color(0, 0, 0, 0.35))
			draw_circle(dn, 3.0, Color(0.55, 0.56, 0.58))
			draw_circle(dn - Vector2(0.8, 0.8), 1.2, Color(1, 1, 1, 0.6))


func _ve_keo() -> void:
	# keo sữa ướt: vệt trắng đục, mép hơi tối, ánh bóng
	for i in mau_vien.size():
		if keo[i]:
			draw_circle(mau_vien[i] + Vector2(0.5, 1.0), 8.0, Color(0.55, 0.5, 0.4, 0.25))
	for i in mau_vien.size():
		if keo[i]:
			draw_circle(mau_vien[i], 7.0, Color(0.96, 0.95, 0.88, 0.88))
	for i in mau_vien.size():
		if keo[i] and i % 2 == 0:
			draw_circle(mau_vien[i] + Vector2(-2, -2), 2.2, Color(1, 1, 1, 0.85))
	for p in lem:
		draw_circle(p + Vector2(0.5, 1.0), 6.0, Color(0.55, 0.5, 0.4, 0.2))
		draw_circle(p, 5.5, Color(0.96, 0.95, 0.88, 0.7))


## Banner hiflex: nền in màu (nhân vân bạt), viền gấp mép, chữ in có viền, ánh sáng phủ.
## nang: banner đang được nhấc lên (bóng đổ xa, mềm).
func _ve_banner(tam: Vector2, goc: float, a: float, nang: float) -> void:
	var bn: Array = BANNER[i_bn % BANNER.size()]
	var nen: Color = bn[1]
	var mau_chu: Color = bn[2]
	var pts: PackedVector2Array = PackedVector2Array()
	for p in hinh:
		pts.append(tam + (p * 1.03).rotated(goc))
	# bóng
	for k in 5:
		var o: Vector2 = Vector2(4 + nang * 0.5 + k * (1.5 + nang * 0.12), 6 + nang * 0.8 + k * (2.0 + nang * 0.15))
		var b2: PackedVector2Array = PackedVector2Array()
		for p in pts:
			b2.append(p + o)
		draw_colored_polygon(b2, Color(0, 0, 0, 0.07 * a))
	var c: Color = nen
	c.a = a
	da_giac_tex(pts, "hiflex", c, 1.0, tam)
	# viền gấp mép (dày hơn, tối hơn chút)
	var vien: PackedVector2Array = pts.duplicate()
	vien.append(pts[0])
	draw_polyline(vien, Color(nen.r * 0.75, nen.g * 0.75, nen.b * 0.75, a), 5.0, true)
	# viền trang trí in bên trong
	var trong: PackedVector2Array = PackedVector2Array()
	for p in hinh:
		trong.append(tam + (p * 0.86).rotated(goc))
	trong.append(trong[0])
	draw_polyline(trong, Color(mau_chu.r, mau_chu.g, mau_chu.b, 0.75 * a), 4.0, true)
	# chữ
	var loai: String = str(thu_tu[i_bn % thu_tu.size()])
	var ti_le: float = {"tam_giac": 0.42, "sao": 0.34, "thoi": 0.5, "tron": 0.74, "luc_giac": 0.7, "vom": 0.8, "bau_duc": 0.66}.get(loai, 0.82)
	var y_lech: float = {"tam_giac": 70.0, "vom": 30.0}.get(loai, 0.0)
	var bx: Rect2 = Rect2()
	for p in hinh:
		bx = bx.expand(p)
	var rong: float = bx.size.x * ti_le
	var t: String = str(bn[0])
	var dong_chu: Array = [t]
	var co: int = 64
	while co > 22 and rong_chu(t, co, 800) > rong:
		co -= 2
	if co < 34 and t.contains(" "):
		var giua: int = t.length() / 2
		var cat: int = t.find(" ", giua)
		if cat < 0:
			cat = t.rfind(" ", giua)
		dong_chu = [t.substr(0, cat), t.substr(cat + 1)]
		co = 64
		while co > 20 and (rong_chu(dong_chu[0], co, 800) > rong or rong_chu(dong_chu[1], co, 800) > rong):
			co -= 2
	dat_xoay(tam, goc)
	var cc: Color = mau_chu
	cc.a = a
	var vc: Color = Color(nen.r * 0.45, nen.g * 0.45, nen.b * 0.45, 0.9 * a)
	var n: int = dong_chu.size()
	var f: Font = font(800)
	for k in n:
		var yy: float = y_lech + (float(k) - float(n - 1) / 2.0) * float(co) * 1.1 + float(co) * 0.36
		var tx: String = str(dong_chu[k])
		var rr: float = f.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
		draw_string_outline(f, Vector2(-rr / 2.0, yy), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, co, maxi(4, co / 9), vc)
		draw_string(f, Vector2(-rr / 2.0, yy), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, co, cc)
	bo_xoay()
	# ánh sáng: sáng góc trên trái, tối dần xuống dưới phải; vệt bóng nhựa
	var anh: PackedColorArray = PackedColorArray()
	for p in pts:
		var k2: float = clampf(((p - tam).dot(Vector2(0.6, 0.8).normalized()) / maxf(bx.size.length() * 0.5, 1.0)) * 0.5 + 0.5, 0.0, 1.0)
		anh.append(Color(1, 1, 1, 0.14 * (1.0 - k2) * a) if k2 < 0.5 else Color(0, 0, 0, 0.16 * (k2 - 0.5) * 2.0 * a))
	draw_polygon(pts, anh)


func _ve_ghim() -> void:
	for gi in diem_ghim.size():
		var g: Dictionary = diem_ghim[gi]
		var p: Vector2 = g["p"]
		var tiep: Vector2 = g["tiep"]
		if float(g["q"]) >= 0.0:
			# ghim chữ U: thân bạc có gờ sáng, hai chân lõm xuống bạt (ghim lỏng thì vênh, lệch màu)
			var nghieng: Vector2 = tiep.orthogonal() * (0.0 if float(g["q"]) >= 1.0 else 2.5)
			var a2: Vector2 = p - tiep * 9.0
			var b2: Vector2 = p + tiep * 9.0 + nghieng
			draw_line(a2 + Vector2(1, 1.5), b2 + Vector2(1, 1.5), Color(0, 0, 0, 0.45), 4.0)
			draw_line(a2, b2, Color(0.62, 0.64, 0.68), 3.2)
			draw_line(a2 - tiep.orthogonal() * 0.8, b2 - tiep.orthogonal() * 0.8, Color(0.95, 0.96, 1.0, 0.8), 1.0)
			draw_circle(a2, 1.8, Color(0.25, 0.25, 0.27))
			draw_circle(b2, 1.8, Color(0.25, 0.25, 0.27))
		elif buoc == "ghim":
			draw_circle(p, 5.0, Color(1, 1, 1, 0.35))
	if buoc == "ghim" and i_ghim < thu_ghim.size():
		var g2: Dictionary = diem_ghim[thu_ghim[i_ghim]]
		var p2: Vector2 = g2["p"]
		draw_circle(p2, 17.0, Color(0, 0, 0, 0.25))
		draw_arc(p2, 11.5, 0, TAU, 32, Color(0.4, 1.0, 0.5, 0.9), 11.0)    # vùng "chặt"
		draw_circle(p2, 4.0, Color.WHITE)
		var r: float = _ban_kinh_vong()
		draw_arc(p2, r, 0, TAU, 40, Color(1, 1, 1, 0.95), 3.0)
		# điểm kế tiếp (mờ) để biết thứ tự đối xứng
		if i_ghim + 1 < thu_ghim.size():
			draw_arc(diem_ghim[thu_ghim[i_ghim + 1]]["p"], 10.0, 0, TAU, 24, Color(1, 1, 1, 0.35), 2.0)


func _ve_con_tro() -> void:
	match buoc:
		"keo":
			draw_arc(chuot, 19.0, 0, TAU, 32, Color(1, 1, 1, 0.6), 1.5)
			# chai keo sữa nghiêng, vòi nhọn chạm đúng con trỏ
			dat_xoay(chuot, 0.6)
			bong(Rect2(-8, -66, 30, 56), 14.0, 0.4)
			hop(Rect2(-13, -70, 26, 50), Color(0.95, 0.95, 0.93), 8)
			draw_rect(Rect2(-13, -58, 26, 22), Color(0.15, 0.45, 0.85))
			chu_giua("KEO", 0, -42, 10, Color.WHITE, 800)
			draw_line(Vector2(-8, -68), Vector2(-8, -24), Color(1, 1, 1, 0.7), 3.0)
			hop(Rect2(-8, -20, 16, 8), Color(0.95, 0.55, 0.12), 3)
			draw_colored_polygon(PackedVector2Array([Vector2(-5, -12), Vector2(5, -12), Vector2(0, 0)]), Color(0.95, 0.55, 0.12))
			bo_xoay()
		"ghim":
			# súng bắn ghim nhìn từ trên: thân thép đen, cò đỏ, mũi chạm con trỏ
			dat_xoay(chuot, -0.35)
			bong(Rect2(-6, -14, 86, 30), 16.0, 0.45)
			hop(Rect2(-6, -11, 84, 22), Color(0.14, 0.14, 0.16), 6)
			lat(Rect2(-2, -8, 70, 16), "inox", Color(0.6, 0.62, 0.66, 0.55))
			hop(Rect2(50, 8, 22, 30), Color(0.78, 0.14, 0.1), 6)
			draw_line(Vector2(0, -9), Vector2(74, -9), Color(1, 1, 1, 0.25), 2.0)
			draw_rect(Rect2(-6, -4, 6, 8), Color(0.55, 0.57, 0.6))
			bo_xoay()
			draw_circle(chuot, 2.0, Color.WHITE)


## Dải thông tin nhỏ giữa phía trên: bước đang làm và chỉ số của bước đó.
func _ve_chip() -> void:
	var t: String = ""
	var phu: String = ""
	var mau_phu: Color = MO
	match buoc:
		"keo":
			t = "Bước 1/3  ·  Bôi keo kín khung"
			phu = "%d%%" % int(_phu_keo() * 100.0)
			if lem_dai > 30.0:
				phu += "   ·   lem %d cm" % int(lem_dai / 10.0)
				mau_phu = DO
		"can":
			t = "Bước 2/3  ·  Căng banner cho thẳng"
			var l: Vector2 = _lech()
			phu = "Khớp!" if l.x <= 8.0 and l.y <= 1.5 else "lệch %.1f°" % l.y
			mau_phu = XANH if phu == "Khớp!" else MO
		"ghim":
			t = "Bước 3/3  ·  Bắn ghim"
			phu = "%d/%d" % [i_ghim, thu_ghim.size()]
			if ghim_hong > 0:
				phu += "   ·   hỏng %d" % ghim_hong
				mau_phu = DO
		"kq", "het":
			t = "Xong banner  ·  %s" % TEN_HINH[str(thu_tu[i_bn % thu_tu.size()])].to_lower()
			phu = "chất lượng %d%%" % int(q_cuoi * 100.0)
			mau_phu = XANH if q_cuoi >= 0.8 else VANG
	var rong: float = rong_chu(t, 17, 700) + rong_chu(phu, 17, 700) + 60.0
	var r: Rect2 = Rect2(W / 2.0 - rong / 2.0, 70, rong, 36)
	hop(r, Color(0.04, 0.04, 0.045, 0.72), 18)
	chu(t, r.position + Vector2(20, 24), 17, CHU, 700)
	chu_phai(phu, r.end.x - 20, r.position.y + 24, 17, mau_phu if mau_phu != MO else VANG, 700)
