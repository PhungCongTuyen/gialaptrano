extends "res://scripts/mg_nen.gd"
## Việc "Scan hồ sơ" (quán photo): 20 bộ hồ sơ. Mỗi tờ đặt lên kính, đèn quét chạy từ đầu tới cuối trang;
## dưới màn hình là thanh căn giờ có 3-5 vạch trắng (càng về sau càng nhiều, càng hẹp, đèn chạy càng nhanh).
## Con trỏ đi qua vạch nào thì bấm Space / chuột trái đúng lúc đó. Bỏ sót vạch hoặc bấm lệch là đoạn đó bị
## mờ / nhoè -> tờ đó phải quét lại. Bên phải là màn hình máy tính hiện bản scan đang ra dần.
## xong_mot({"lan": số lần quét tờ đó}) khi một tờ đạt.

const TEN_HS: Array = [
	["ĐƠN XIN VIỆC", "don"], ["SƠ YẾU LÝ LỊCH", "cv"], ["GIẤY KHAI SINH", "khai_sinh"],
	["HỢP ĐỒNG THUÊ NHÀ", "hop_dong"], ["BẢNG ĐIỂM HỌC KỲ I", "bang"], ["GIẤY XÁC NHẬN CƯ TRÚ", "don"],
	["BIÊN BẢN BÀN GIAO", "hop_dong"], ["ĐƠN ĐỀ NGHỊ VAY VỐN", "don"], ["HOÁ ĐƠN BÁN HÀNG", "bang"],
	["GIẤY KHÁM SỨC KHOẺ", "cv"], ["HỢP ĐỒNG LAO ĐỘNG", "hop_dong"], ["BẰNG TỐT NGHIỆP (BẢN SAO)", "khai_sinh"],
]
const TU: Array = ["theo", "quy", "định", "của", "pháp", "luật", "hiện", "hành", "tôi", "xin", "cam", "đoan", "những",
	"nội", "dung", "trên", "là", "đúng", "sự", "thật", "nếu", "sai", "chịu", "trách", "nhiệm", "trước", "bên", "thuê",
	"nhà", "hợp", "đồng", "thời", "hạn", "tháng", "năm", "địa", "chỉ", "số", "điện", "thoại", "họ", "tên", "ngày", "sinh",
	"nơi", "cư", "trú", "công", "ty", "điều", "khoản", "thanh", "toán", "mỗi", "việt", "nam", "ông", "bà", "anh", "chị",
	"giấy", "tờ", "kèm", "theo", "xác", "nhận", "phường", "quận", "thành", "phố", "hà", "nội", "đề", "nghị", "được",
	"giải", "quyết", "kính", "gửi", "uỷ", "ban", "nhân", "dân", "các", "bên", "thống", "nhất", "ký", "kết", "với", "nhau"]
# bố cục (toạ độ thiết kế 1280x720)
const MAY: Rect2 = Rect2(56, 88, 640, 476)        # thân máy scan
const KINH: Rect2 = Rect2(86, 116, 580, 418)      # mặt kính
const TRANG: Rect2 = Rect2(234, 124, 284, 402)    # tờ giấy trên kính (A4 dọc)
const MH: Rect2 = Rect2(726, 88, 500, 476)        # màn hình máy tính
const XEM: Rect2 = Rect2(842, 160, 268, 378)      # bản xem trước trong màn hình
const THANH: Rect2 = Rect2(80, 618, 1120, 34)     # thanh căn giờ

var i_hs: int = 0               # số thứ tự tờ đang làm (0..)
var lan: int = 1                # lần quét của tờ hiện tại
var pha: String = "vao"         # vao | quet | kq
var pha_t: float = 0.0
var con_tro: float = 0.0        # 0..1 trên thanh = vị trí đèn quét trên trang
var toc: float = 0.3
var vach: Array = []            # {a, b, tt: 0 chưa / 1 trúng / 2 sót}
var nhoe: Array = []            # vị trí bấm lệch (0..1)
var dat: bool = false
var _hs: Array = []             # nội dung trang hiện tại


func _bat_dau() -> void:
	don_vi = "hồ sơ"
	nhan_dem = "Tờ"
	hd_dong = [
		"Mỗi tờ hồ sơ đặt lên kính, đèn quét chạy từ trên xuống dưới.",
		"Thanh dưới cùng có các vạch trắng. Con trỏ đi qua vạch nào thì bấm Space hoặc chuột trái.",
		"Bỏ sót vạch hoặc bấm lệch: bản scan bị mờ, phải quét lại tờ đó.",
		"Scan đủ 20 tờ là xong. Càng ít lần quét lại, tiền công càng cao (tối đa 2 triệu).",
	]
	goi_y = "Space hoặc chuột trái: bấm khi đèn quét đi qua vạch trắng. Bỏ sót hay bấm lệch là bản scan bị mờ, phải quét lại."
	i_hs = da_lam
	_to_moi()


func _to_moi() -> void:
	lan = 1
	_tao_trang()
	_dat_vach()


func _dat_vach() -> void:
	pha = "vao"
	pha_t = 0.0
	con_tro = 0.0
	nhoe = []
	var k: int = i_hs
	var so: int = 3 + (1 if k >= 6 else 0) + (1 if k >= 13 else 0)
	var rong: float = maxf(0.045, 0.078 - 0.0016 * float(k))
	toc = 0.26 + 0.011 * float(k)
	var r: RandomNumberGenerator = rng_tu(i_hs * 977 + lan * 31 + GameState.day * 7)
	vach = []
	var tries: int = 0
	while vach.size() < so and tries < 200:
		tries += 1
		var a: float = r.randf_range(0.1, 0.95 - rong)
		var ok: bool = true
		for v in vach:
			if a < float(v["b"]) + 0.06 and a + rong > float(v["a"]) - 0.06:
				ok = false
				break
		if ok:
			vach.append({"a": a, "b": a + rong, "tt": 0})
	vach.sort_custom(func(x, y): return float(x["a"]) < float(y["a"]))


## Nội dung trang: các phần tử có toạ độ tỉ lệ trong trang (x, y 0..1).
func _tao_trang() -> void:
	var r: RandomNumberGenerator = rng_tu(i_hs * 131 + 17 + GameState.day * 1009)
	var loai: Array = TEN_HS[(i_hs + GameState.day) % TEN_HS.size()]
	var kieu: String = str(loai[1])
	_hs = []
	_hs.append({"k": "chu", "x": 0.5, "y": 0.06, "t": "CỘNG HOÀ XÃ HỘI CHỦ NGHĨA VIỆT NAM", "co": 9, "w": 800})
	_hs.append({"k": "chu", "x": 0.5, "y": 0.09, "t": "Độc lập - Tự do - Hạnh phúc", "co": 9, "w": 600})
	_hs.append({"k": "gach", "x": 0.4, "y": 0.1, "r": 0.2})
	_hs.append({"k": "chu", "x": 0.5, "y": 0.17, "t": str(loai[0]), "co": 15, "w": 800})
	var y: float = 0.23
	if kieu == "cv":
		_hs.append({"k": "anh", "x": 0.09, "y": 0.21, "r": 0.18, "h": 0.15})
		for i in 6:
			var rc: float = r.randf_range(0.35, 0.58)
			_hs.append({"k": "dong", "x": 0.33, "y": y + i * 0.026, "r": rc, "t": _cau(r, rc)})
		y = 0.42
	while y < 0.8:
		if kieu == "bang" and y > 0.3 and y < 0.62:
			_hs.append({"k": "bang", "x": 0.08, "y": y, "r": 0.84, "h": 0.3, "n": r.randi_range(7, 10)})
			y += 0.33
			continue
		if r.randf() < 0.12:
			y += 0.02         # cách đoạn
		var lui: float = 0.05 if r.randf() < 0.15 else 0.0
		var rr: float = r.randf_range(0.55, 0.84) - lui
		_hs.append({"k": "dong", "x": 0.08 + lui, "y": y, "r": rr, "t": _cau(r, rr)})
		y += 0.024
	_hs.append({"k": "chu", "x": 0.72, "y": 0.83, "t": "Hà Nội, ngày %d tháng %d năm 2026" % [r.randi_range(1, 28), r.randi_range(1, 12)], "co": 8, "w": 500})
	_hs.append({"k": "ky", "x": 0.66, "y": 0.9, "hat": r.randi()})
	if kieu in ["khai_sinh", "hop_dong", "don"] or r.randf() < 0.4:
		_hs.append({"k": "dau", "x": 0.6 + r.randf_range(-0.05, 0.05), "y": 0.88, "goc": r.randf_range(-0.4, 0.4)})


## Một dòng chữ ngẫu nhiên vừa bề rộng ti_le (theo bề ngang trang, cỡ chữ 6 như khi vẽ).
func _cau(r: RandomNumberGenerator, ti_le: float) -> String:
	var rong: float = ti_le * TRANG.size.x
	var t: String = ""
	for _i in 40:
		var tu: String = str(TU[r.randi_range(0, TU.size() - 1)])
		if t == "" and r.randf() < 0.3:
			tu = tu.substr(0, 1).to_upper() + tu.substr(1)
		var thu: String = (t + " " + tu) if t != "" else tu
		if rong_chu(thu, 6) > rong:
			break
		t = thu
	return t


func _cap_nhat(d: float) -> void:
	pha_t += d
	dem_hien = da_lam if (pha == "kq" and dat) or pha == "het" else -1
	match pha:
		"vao":
			if pha_t >= 0.9:
				pha = "quet"
				pha_t = 0.0
				bip(900.0, 0.06, 0.12, "vuong")
		"quet":
			con_tro += toc * d
			for v in vach:
				if int(v["tt"]) == 0 and con_tro > float(v["b"]):
					v["tt"] = 2
					noi("Sót!", _x_thanh((float(v["a"]) + float(v["b"])) / 2.0) + Vector2(0, -24), DO, 26)
					bip(180.0, 0.18, 0.3, "vuong")
			if con_tro >= 1.0:
				con_tro = 1.0
				_ket_qua()
		"kq":
			if pha_t >= 1.25:
				if dat:
					i_hs += 1
					if da_lam < tong:
						_to_moi()
					else:
						pha = "het"
				else:
					lan += 1
					_dat_vach()


func _ket_qua() -> void:
	pha = "kq"
	pha_t = 0.0
	dat = nhoe.is_empty()
	for v in vach:
		if int(v["tt"]) != 1:
			dat = false
	if dat:
		bip(1320.0, 0.12, 0.25)
		bip(1760.0, 0.2, 0.2)
		da_lam += 1
		xong_mot.emit({"lan": lan})
	else:
		bip(220.0, 0.3, 0.3, "vuong")


func _phim(k: int) -> void:
	if k == KEY_SPACE:
		_bam()


func _chuot(_p: Vector2, e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_bam()


func _bam() -> void:
	if pha != "quet":
		return
	for v in vach:
		if int(v["tt"]) == 0 and con_tro >= float(v["a"]) - 0.004 and con_tro <= float(v["b"]) + 0.004:
			v["tt"] = 1
			noi("Nét!", _x_thanh(con_tro) + Vector2(0, -24), XANH, 26)
			bip(1046.0, 0.07, 0.25)
			return
	nhoe.append(con_tro)
	noi("Lệch!", _x_thanh(con_tro) + Vector2(0, -24), DO, 26)
	bip(150.0, 0.2, 0.3, "vuong")


func _x_thanh(f: float) -> Vector2:
	return Vector2(THANH.position.x + THANH.size.x * f, THANH.position.y)


# ---------------------------------------------------------------- vẽ

func _ve() -> void:
	# ảnh nền render Blender (tools/blender/minigame_nen.py): bàn gỗ, máy scan, máy tính bảng, dây, bút
	draw_texture_rect(tex("nen_scan"), Rect2(0, 0, W, H), false)
	_ve_may()
	_ve_man_hinh()
	_ve_thanh()


func _ve_may() -> void:
	# đèn báo trên dải nút
	var led: Vector2 = Vector2(560, 550)
	var bat: bool = pha == "quet"
	if bat:
		draw_circle(led, 9.0, Color(0.3, 1.0, 0.4, 0.25))
	draw_circle(led, 3.5, Color(0.35, 1.0, 0.45) if bat else Color(0.2, 0.35, 0.25))
	# tờ giấy (trượt vào khi mới đặt)
	var lech: float = 0.0
	if pha == "vao" and lan == 1:
		var k2: float = clampf(pha_t / 0.55, 0.0, 1.0)
		lech = pow(1.0 - k2, 3.0) * -420.0
	var tr: Rect2 = Rect2(TRANG.position + Vector2(lech, 0), TRANG.size)
	draw_rect(Rect2(tr.position + Vector2(3, 4), tr.size), Color(0, 0, 0, 0.45))
	_ve_trang(tr, 2.0, false, [])
	# đèn quét: dải sáng xanh trắng, hắt sáng lên giấy
	if pha == "quet" or (pha == "kq" and pha_t < 0.3):
		var y: float = KINH.position.y + 4.0 + (KINH.size.y - 8.0) * con_tro
		for k3 in 5:
			var cao: float = 6.0 + k3 * 10.0
			draw_rect(Rect2(KINH.position.x, y - cao / 2.0, KINH.size.x, cao), Color(0.6, 0.92, 1.0, 0.07))
		draw_rect(Rect2(KINH.position.x, y - 2, KINH.size.x, 4), Color(0.92, 1.0, 1.0, 0.85))
	# phản chiếu kính + bụi
	draw_colored_polygon(PackedVector2Array([KINH.position + Vector2(360, 0), KINH.position + Vector2(470, 0),
		KINH.position + Vector2(300, KINH.size.y), KINH.position + Vector2(190, KINH.size.y)]), Color(1, 1, 1, 0.045))
	draw_colored_polygon(PackedVector2Array([KINH.position + Vector2(500, 0), KINH.position + Vector2(520, 0),
		KINH.position + Vector2(460, KINH.size.y), KINH.position + Vector2(440, KINH.size.y)]), Color(1, 1, 1, 0.035))
	var rb: RandomNumberGenerator = rng_tu(99)
	for _i in 40:
		draw_circle(KINH.position + Vector2(rb.randf() * KINH.size.x, rb.randf() * KINH.size.y), rb.randf_range(0.5, 1.4), Color(1, 1, 1, rb.randf_range(0.05, 0.18)))


func _ve_man_hinh() -> void:
	var sc: Rect2 = Rect2(738, 100, 476, 446)        # mặt màn hình máy tính bảng trong ảnh nền
	draw_rect(sc, Color(0.2, 0.21, 0.23))
	# cửa sổ phần mềm scan: thanh tiêu đề, thanh công cụ
	draw_rect(Rect2(sc.position, Vector2(sc.size.x, 24)), Color(0.94, 0.94, 0.95))
	chu("Scan_%03d.pdf - ScanGear" % (i_hs + 1), sc.position + Vector2(10, 16), 12, Color(0.15, 0.15, 0.17), 600)
	for k in 3:
		var bx: float = sc.end.x - 16 - k * 26
		draw_line(Vector2(bx - 4, sc.position.y + 8), Vector2(bx + 4, sc.position.y + 16), Color(0.3, 0.3, 0.32), 1.2)
		if k == 0:
			draw_line(Vector2(bx + 4, sc.position.y + 8), Vector2(bx - 4, sc.position.y + 16), Color(0.3, 0.3, 0.32), 1.2)
	draw_rect(Rect2(sc.position + Vector2(0, 24), Vector2(sc.size.x, 26)), Color(0.86, 0.87, 0.89))
	var tt: String = ("Đang quét %d%%   ·   lần %d" % [int(con_tro * 100.0), lan]) if pha == "quet" else ("300 dpi   ·   lần %d" % lan)
	chu_phai(tt, sc.end.x - 10, sc.position.y + 42, 12, Color(0.2, 0.3, 0.5), 600)
	for k in 5:
		hop(Rect2(sc.position.x + 10 + k * 26, sc.position.y + 29, 18, 16), Color(0.7, 0.72, 0.75), 3)
	if pha == "quet":
		thanh(Rect2(sc.position.x + 160, sc.position.y + 32, 120, 10), con_tro, Color(0.2, 0.5, 0.9), Color(0, 0, 0, 0.15))
	# bản scan ra dần từ trên xuống
	var den: float = con_tro if pha != "vao" else 0.0
	if pha == "kq":
		den = 1.0
	draw_rect(Rect2(XEM.position + Vector2(4, 5), XEM.size), Color(0, 0, 0, 0.35))
	draw_rect(XEM, Color(0.3, 0.31, 0.33))
	if den > 0.0:
		lat(Rect2(XEM.position, Vector2(XEM.size.x, XEM.size.y * den)), "giay", Color(1, 1, 1))
	_ve_trang(XEM, 1.9, true, [den])
	if pha == "quet":
		draw_line(XEM.position + Vector2(0, XEM.size.y * den), XEM.position + Vector2(XEM.size.x, XEM.size.y * den), Color(0.3, 0.6, 1.0, 0.9), 2.0)
	if pha == "kq":
		var tren: Color = XANH.darkened(0.15) if dat else DO
		var chu_dau: String = "ĐẠT" if dat else "MỜ – QUÉT LẠI"
		dat_xoay(XEM.get_center() + Vector2(0, 40), -0.22)
		var rr: float = rong_chu(chu_dau, 34, 800) + 40.0
		hop(Rect2(-rr / 2.0, -32, rr, 56), Color(1, 1, 1, 0.0), 8, tren, 5)
		chu_giua(chu_dau, 0, 12, 34, tren, 800)
		bo_xoay()
	# lóa màn hình
	draw_colored_polygon(PackedVector2Array([sc.position, sc.position + Vector2(sc.size.x * 0.45, 0), sc.position + Vector2(0, sc.size.y * 0.6)]), Color(1, 1, 1, 0.035))


## Vẽ nội dung trang trong khung r. xem = bản trên màn hình (chỉ phần đã quét, đoạn sót / lệch bị nhoè).
func _ve_trang(r: Rect2, ty: float, xem: bool, tham: Array) -> void:
	if not xem:
		lat(r, "giay", Color(1, 1, 1))
		# mép giấy hơi cong: bóng mờ ở góc dưới phải
		draw_polygon(PackedVector2Array([r.end - Vector2(60, 0), r.end, r.end - Vector2(0, 60)]),
			PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.12), Color(0, 0, 0, 0.0)]))
	var den: float = float(tham[0]) if xem else 2.0
	for e in _hs:
		var y: float = float(e["y"])
		if y > den:
			continue
		var mo: bool = xem and _bi_mo(y)
		var p: Vector2 = r.position + Vector2(float(e["x"]) * r.size.x, y * r.size.y)
		var ox: Array = [Vector2.ZERO]
		var mau_a: float = 1.0
		if mo:
			ox = [Vector2(-3, 0), Vector2(2, 1), Vector2(5, -1)]
			mau_a = 0.32
		for o in ox:
			_ve_phan_tu(e, p + o, r, ty, mau_a)
	if xem:
		for v in vach:
			if int(v["tt"]) == 2 and float(v["a"]) <= den:
				_vet_mo(r, float(v["a"]), minf(float(v["b"]), den))
		for n in nhoe:
			if float(n) <= den:
				_vet_mo(r, float(n) - 0.015, float(n) + 0.015)


func _bi_mo(y: float) -> bool:
	for v in vach:
		if int(v["tt"]) == 2 and y >= float(v["a"]) - 0.01 and y <= float(v["b"]) + 0.01:
			return true
	for n in nhoe:
		if absf(y - float(n)) < 0.02:
			return true
	return false


func _vet_mo(r: Rect2, a: float, b: float) -> void:
	var y0: float = r.position.y + r.size.y * a
	var y1: float = r.position.y + r.size.y * b
	draw_rect(Rect2(r.position.x, y0, r.size.x, maxf(2.0, y1 - y0)), Color(0.35, 0.36, 0.38, 0.28))
	for i in 5:
		var yy: float = lerpf(y0, y1, float(i) / 4.0)
		draw_line(Vector2(r.position.x, yy), Vector2(r.end.x, yy + 1.5), Color(0.2, 0.2, 0.22, 0.25), 1.0)


func _ve_phan_tu(e: Dictionary, p: Vector2, r: Rect2, ty: float, a: float) -> void:
	var den: Color = Color(0.13, 0.13, 0.15, a)
	var xam: Color = Color(0.5, 0.51, 0.53, a * 0.85)
	var co_ty: float = r.size.x / 300.0
	match str(e["k"]):
		"chu":
			chu_giua(str(e["t"]), p.x, p.y, maxi(6, int(float(e["co"]) * co_ty)), den, int(e["w"]))
		"gach":
			draw_line(p, p + Vector2(float(e["r"]) * r.size.x, 0), den, 1.0)
		"dong":
			draw_string(font(500), p + Vector2(0, 2.5), str(e["t"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.2, 0.2, 0.23, a * 0.95))
		"anh":
			var ar: Rect2 = Rect2(p, Vector2(float(e["r"]) * r.size.x, float(e["h"]) * r.size.y))
			draw_rect(ar, Color(0.62, 0.72, 0.85, a))
			draw_circle(ar.get_center() + Vector2(0, -ar.size.y * 0.12), ar.size.x * 0.22, Color(0.25, 0.22, 0.2, a))
			draw_rect(Rect2(ar.position + Vector2(ar.size.x * 0.18, ar.size.y * 0.62), Vector2(ar.size.x * 0.64, ar.size.y * 0.38)), Color(0.2, 0.25, 0.38, a))
		"bang":
			var br: Rect2 = Rect2(p, Vector2(float(e["r"]) * r.size.x, float(e["h"]) * r.size.y))
			var n: int = int(e["n"])
			for i in n + 1:
				var yy: float = br.position.y + br.size.y * float(i) / float(n)
				draw_line(Vector2(br.position.x, yy), Vector2(br.end.x, yy), xam, 1.0)
			for cx in [0.0, 0.1, 0.62, 0.8, 1.0]:
				draw_line(Vector2(br.position.x + br.size.x * cx, br.position.y), Vector2(br.position.x + br.size.x * cx, br.end.y), xam, 1.0)
			for i in n - 1:
				var yy2: float = br.position.y + br.size.y * (float(i) + 1.55) / float(n)
				draw_line(Vector2(br.position.x + br.size.x * 0.13, yy2), Vector2(br.position.x + br.size.x * 0.5, yy2), xam, 1.5)
		"ky":
			var rr: RandomNumberGenerator = rng_tu(int(e["hat"]))
			var pts: PackedVector2Array = PackedVector2Array()
			for i in 14:
				pts.append(p + Vector2(i * 4.0 * co_ty, rr.randf_range(-6, 6) * co_ty))
			draw_polyline(pts, Color(0.12, 0.2, 0.55, a), 1.5)
		"dau":
			var dm: Color = Color(0.85, 0.12, 0.12, a * 0.75)
			draw_arc(p, 26.0 * co_ty, 0, TAU, 32, dm, 2.0)
			draw_arc(p, 19.0 * co_ty, 0, TAU, 32, dm, 1.2)
			draw_circle(p, 5.0 * co_ty, dm)


func _ve_thanh() -> void:
	hop(Rect2(THANH.position - Vector2(16, 34), THANH.size + Vector2(32, 52)), Color(0.06, 0.06, 0.065, 0.92), 12, Color(1, 1, 1, 0.06), 1)
	var ten: String = str(TEN_HS[(i_hs + GameState.day) % TEN_HS.size()][0])
	chu("Tờ %d/%d   ·   %s" % [mini(i_hs + 1, tong), tong, ten], THANH.position + Vector2(0, -12), 15, CHU, 700)
	chu_phai("Vạch: %d" % vach.size(), THANH.end.x, THANH.position.y - 12, 15, MO, 600)
	hop(THANH, Color(0.16, 0.17, 0.19), 8)
	for v in vach:
		var x0: float = THANH.position.x + THANH.size.x * float(v["a"])
		var x1: float = THANH.position.x + THANH.size.x * float(v["b"])
		var mau: Color = Color(0.96, 0.96, 0.94)
		match int(v["tt"]):
			1:
				mau = XANH
			2:
				mau = DO
		hop(Rect2(x0, THANH.position.y + 4, x1 - x0, THANH.size.y - 8), mau, 4)
	for n in nhoe:
		var xn: float = THANH.position.x + THANH.size.x * float(n)
		draw_line(Vector2(xn, THANH.position.y + 2), Vector2(xn, THANH.end.y - 2), DO, 3.0)
	if pha == "quet" or pha == "kq":
		var xc: float = THANH.position.x + THANH.size.x * con_tro
		draw_rect(Rect2(xc - 5, THANH.position.y - 6, 10, THANH.size.y + 12), Color(0.6, 0.95, 1.0, 0.25))
		draw_line(Vector2(xc, THANH.position.y - 6), Vector2(xc, THANH.end.y + 6), Color(0.85, 1.0, 1.0), 3.0)
		draw_colored_polygon(PackedVector2Array([Vector2(xc - 8, THANH.end.y + 14), Vector2(xc + 8, THANH.end.y + 14), Vector2(xc, THANH.end.y + 5)]), Color(0.85, 1.0, 1.0))
	elif pha == "vao":
		chu_giua("Chuẩn bị...", THANH.get_center().x, THANH.position.y + 23, 17, MO, 700)
