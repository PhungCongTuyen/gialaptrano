extends "res://scripts/mg_nen.gd"
## Việc "Cắt giấy theo yêu cầu" (quán photo): 10 tập giấy trên máy xén. Khách đặt cắt lấy một phần theo % chiều
## dài tờ giấy. Rê chuột trái / phải để đẩy thước chặn giấy, vạch laser đỏ (chỗ dao sẽ xuống) đi theo; căn
## xong bấm chuột trái (hoặc Space) để kéo dao. Không có thước số: ước lượng % bằng mắt (mép trái 0%, mép phải 100%).
## Tay hơi run (các tập sau run hơn) nên phải giữ chuột cho chắc. Lệch quá sai số cho phép (±2% với 5 tập đầu, ±1% với 5 tập sau) là hỏng cả tập giấy, khách
## đặt lại tập mới (anh Thắng trừ 50k tiền giấy).
## xong_mot({"ok": bool, "lech": %}) sau mỗi nhát cắt.

const MAY: Rect2 = Rect2(230, 92, 820, 556)       # khớp ảnh nền nen_cat.png (tools/blender/minigame_nen.py)
const GIAY: Rect2 = Rect2(310, 262, 660, 318)
const THUOC: Rect2 = Rect2(310, 196, 660, 46)
const DON: Array = [
	["Thiệp mời đám cưới", Color(0.98, 0.94, 0.84)], ["Phiếu bé ngoan", Color(0.98, 0.8, 0.85)],
	["Tem nhãn chai nước mắm", Color(0.97, 0.97, 0.96)], ["Vé gửi xe tháng", Color(0.99, 0.9, 0.45)],
	["Bìa màu làm thủ công", Color(0.62, 0.8, 0.98)], ["Card visit", Color(0.96, 0.96, 0.94)],
	["Menu quán cà phê", Color(0.8, 0.66, 0.46)], ["Tờ rơi khai trương", Color(0.72, 0.92, 0.7)],
	["Giấy khen học sinh", Color(0.99, 0.93, 0.78)], ["Phiếu thu tiền điện", Color(0.75, 0.88, 0.97)],
]

var i_don: int = 0              # số thứ tự đơn (tăng cả khi cắt hỏng, để mỗi tập mới một đề)
var lan_hong: int = 0
var muc_tieu: float = 0.5       # phần cần lấy (0..1)
var sai_so: float = 0.02
var pha: String = "cho"         # cho | chay | cat | tach | het
var pha_t: float = 0.0
var t_chay: float = 0.0
var muc_chuot: float = 0.5      # vị trí chuột trên tờ giấy (0..1)
var run: float = 0.001          # biên độ run tay (tỉ lệ chiều dài giấy)
var p: float = 0.5              # vị trí vạch laser (0..1)
var p_cat: float = 0.5
var dat: bool = false


func _bat_dau() -> void:
	don_vi = "tập"
	nhan_dem = "Đơn"
	hd_dong = [
		"Đọc phiếu đơn bên trái: khách cần lấy bao nhiêu % chiều dài tờ giấy, tính từ mép trái.",
		"Rê chuột để đưa vạch laser đỏ tới chỗ cắt. Máy không có thước, phải ước lượng bằng mắt.",
		"Bấm chuột trái để kéo dao. Lệch quá ±2% (5 tập sau chỉ ±1%) là hỏng tập giấy, trừ 50 nghìn.",
		"Cắt đạt 10 tập là xong việc, tiền công 2 triệu trừ tiền giấy hỏng.",
	]
	goi_y = "Rê chuột để căn vạch laser đỏ đúng phần khách cần (ước lượng bằng mắt, tính từ mép trái tờ giấy), rồi bấm chuột trái để cắt."
	_don_moi()


func _don_moi() -> void:
	var r: RandomNumberGenerator = rng_tu(i_don * 389 + GameState.day * 41 + 3)
	muc_tieu = float(r.randi_range(15, 85)) / 100.0
	if r.randf() < 0.5:
		muc_tieu += 0.005 * float(r.randi_range(0, 1))
	sai_so = 0.02 if da_lam < 5 else 0.01
	run = 0.001 + 0.0004 * float(da_lam)
	t_chay = 0.0
	pha = "cho"
	pha_t = 0.0


func _cap_nhat(d: float) -> void:
	pha_t += d
	dem_hien = da_lam if (pha == "tach" and dat) or pha == "het" else -1
	match pha:
		"cho", "chay":
			if pha == "cho" and pha_t >= 0.6:
				pha = "chay"
				pha_t = 0.0
			t_chay += d
			# thước chặn đi theo chuột có quán tính nhẹ, cộng chút run tay
			var rung: float = run * (sin(t_chay * 7.3) + 0.6 * sin(t_chay * 12.9 + 1.1))
			p = clampf(lerpf(p, muc_chuot, minf(1.0, d * 10.0)) + rung * d * 8.0, 0.02, 0.98)
		"cat":
			if pha_t >= 0.22:
				pha = "tach"
				pha_t = 0.0
		"tach":
			if pha_t >= 1.5:
				if da_lam >= tong:
					pha = "het"
				else:
					_don_moi()


func _phim(k: int) -> void:
	if k == KEY_SPACE:
		_keo_dao()


func _chuot(q: Vector2, e: InputEvent) -> void:
	muc_chuot = clampf((q.x - GIAY.position.x) / GIAY.size.x, 0.02, 0.98)
	if e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_keo_dao()


func _keo_dao() -> void:
	if pha != "chay":
		return
	p_cat = p
	pha = "cat"
	pha_t = 0.0
	bip(70.0, 0.25, 0.55, "on")
	var lech: float = absf(p_cat - muc_tieu)
	dat = lech <= sai_so + 0.0005
	if dat:
		da_lam += 1
		bip(1175.0, 0.15, 0.22)
	else:
		lan_hong += 1
		phu_goc = "Hỏng %d  ·  −%s" % [lan_hong, GameState.fmt_money(50000 * lan_hong)]
		bip(180.0, 0.35, 0.3, "vuong")
	i_don += 1
	xong_mot.emit({"ok": dat, "lech": lech * 100.0})


# ---------------------------------------------------------------- vẽ

func _x(f: float) -> float:
	return GIAY.position.x + GIAY.size.x * f


func _ve() -> void:
	# ảnh nền render Blender: bàn gỗ, thân máy xén sơn búa, thảm cắt, thanh chặn inox, ray dao, tem tên máy
	draw_texture_rect(tex("nen_cat"), Rect2(0, 0, W, H), false)
	_ve_giay()
	_ve_laser()
	_ve_phieu()


## Thanh chặn giấy bằng kim loại phía trên (không có vạch số: người chơi phải ước lượng bằng mắt).
func _ve_thuoc() -> void:
	var tc: Rect2 = Rect2(THUOC.position - Vector2(14, 6), THUOC.size + Vector2(28, 12))
	bong(tc, 6.0, 0.5)
	hop(tc, Color(0.45, 0.46, 0.47), 6)
	lat(tc.grow(-3), "inox", Color(1, 1, 1))
	draw_line(tc.position + Vector2(6, 4), Vector2(tc.end.x - 6, tc.position.y + 4), Color(1, 1, 1, 0.7), 1.5)
	draw_line(Vector2(tc.position.x + 6, tc.end.y - 3), tc.end - Vector2(6, 3), Color(0, 0, 0, 0.45), 2.0)
	for xx in [THUOC.position.x + 8.0, THUOC.end.x - 8.0]:
		draw_circle(Vector2(xx, THUOC.get_center().y), 6.0, Color(0.4, 0.41, 0.4))
		draw_circle(Vector2(xx, THUOC.get_center().y), 3.0, Color(0.25, 0.26, 0.25))


func _so(f: float) -> String:
	var v: float = f * 100.0
	return ("%d%%" % int(round(v))) if absf(v - round(v)) < 0.01 else ("%.1f%%" % v)


func _ve_giay() -> void:
	var mau: Color = DON[i_don % DON.size()][1] if pha != "tach" else DON[(i_don - 1) % DON.size()][1]
	if pha == "tach":
		var k: float = clampf(pha_t / 0.6, 0.0, 1.0)
		var e: float = 1.0 - pow(1.0 - k, 3.0)
		var xc: float = _x(p_cat)
		var trai: Rect2 = Rect2(GIAY.position, Vector2(xc - GIAY.position.x, GIAY.size.y))
		var phai: Rect2 = Rect2(Vector2(xc + 90.0 * e, GIAY.position.y + 14.0 * e), Vector2(GIAY.end.x - xc, GIAY.size.y))
		_xap_giay(phai, mau.darkened(0.12), 1.0 - e * 0.6)
		_xap_giay(trai, mau, 1.0)
		draw_rect(trai, Color(0.4, 1.0, 0.5, 0.12) if dat else Color(1.0, 0.3, 0.25, 0.15))
		var kq: String = ("ĐẠT  ·  %s" % _so(p_cat)) if dat else ("HỎNG  ·  lệch %.1f%%" % (absf(p_cat - muc_tieu) * 100.0))
		var cx_kq: float = clampf(trai.get_center().x, GIAY.position.x + 190.0, GIAY.end.x - 190.0)
		chu_giua(kq, cx_kq, trai.get_center().y + 14, 34, XANH if dat else DO, 800, 8)
		if not dat:
			chu_giua("−50.000đ tiền giấy", cx_kq, trai.get_center().y + 52, 20, DO, 700, 6)
	else:
		_xap_giay(GIAY, mau, 1.0)
		var ten: String = str(DON[i_don % DON.size()][0])
		chu_giua(ten, GIAY.get_center().x, GIAY.get_center().y + 8, 24, Color(0.2, 0.2, 0.22, 0.35), 700)


func _xap_giay(r: Rect2, mau: Color, a: float) -> void:
	bong(r, 6.0, 0.55 * a)
	# mép xấp giấy dày: nhiều tờ lệch nhau rất ít, có đường kẻ mép tờ
	for k in range(6, 0, -1):
		var c: Color = mau.darkened(0.05 * k)
		c.a = a
		draw_rect(Rect2(r.position + Vector2(k * 1.0, k * 1.5), r.size), c)
	for k in 6:
		draw_line(Vector2(r.position.x + k, r.end.y + k * 1.5), Vector2(r.end.x + k, r.end.y + k * 1.5), Color(0, 0, 0, 0.08 * a), 1.0)
	var c2: Color = mau
	c2.a = a
	lat(r, "giay", c2)
	den_chieu(r, 0.06 * a)


func _ve_laser() -> void:
	if pha == "het":
		return
	var x: float = _x(p if pha in ["cho", "chay"] else p_cat)
	if pha == "cho" or pha == "chay":
		for k2 in 3:
			var rr: float = 3.0 + k2 * 4.0
			draw_rect(Rect2(x - rr, GIAY.position.y - 4, rr * 2.0, GIAY.size.y + 8), Color(1.0, 0.15, 0.1, 0.07))
		draw_line(Vector2(x, THUOC.end.y), Vector2(x, GIAY.end.y + 8), Color(1.0, 0.3, 0.22, 0.95), 1.6)
		draw_circle(Vector2(x, THUOC.end.y + 2), 4.0, Color(1.0, 0.5, 0.4, 0.8))
	if pha == "cat":
		var k: float = clampf(pha_t / 0.22, 0.0, 1.0)
		var y1: float = lerpf(GIAY.position.y - 40.0, GIAY.end.y + 10.0, k)
		var dao: Rect2 = Rect2(x - 8, GIAY.position.y - 40, 16, y1 - GIAY.position.y + 40)
		bong(dao, 10.0, 0.5)
		lat(dao, "inox", Color(0.95, 0.96, 1.0))
		draw_line(Vector2(x + 8, dao.position.y), Vector2(x + 8, y1), Color(1, 1, 1, 0.95), 2.0)
		draw_line(Vector2(x - 8, dao.position.y), Vector2(x - 8, y1), Color(0, 0, 0, 0.4), 1.5)
	# tay kéo dao ở mép phải máy: cần thép, núm nhựa đỏ bóng
	var cao: float = 30.0 if pha == "cat" else 0.0
	var can: Rect2 = Rect2(MAY.end.x - 58, MAY.position.y + 44 + cao, 30, 150)
	bong(can, 14.0, 0.5)
	hop(can, Color(0.3, 0.31, 0.33), 8)
	lat(can.grow(-3), "inox", Color(0.75, 0.76, 0.8))
	var num: Vector2 = Vector2(MAY.end.x - 43, MAY.position.y + 44 + cao)
	draw_circle(num + Vector2(3, 6), 25.0, Color(0, 0, 0, 0.3))
	draw_circle(num, 24.0, Color(0.7, 0.1, 0.08))
	draw_circle(num - Vector2(2, 2), 19.0, Color(0.86, 0.16, 0.12))
	draw_circle(num - Vector2(8, 8), 6.0, Color(1, 1, 1, 0.45))


## Phiếu đơn hàng (giấy nhớ vàng) dán trên bàn bên trái máy: tên hàng, phần cần lấy, sai số.
func _ve_phieu() -> void:
	var idx: int = i_don % DON.size()
	if pha == "tach":
		idx = (i_don - 1) % DON.size()
	var tam: Vector2 = Vector2(118, 250)
	dat_xoay(tam, -0.05)
	var r: Rect2 = Rect2(-92, -120, 184, 236)
	bong(r, 8.0, 0.55)
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(1.0, 0.93, 0.5), Color(0.98, 0.9, 0.45), Color(0.93, 0.83, 0.38), Color(0.97, 0.88, 0.44)]))
	lat(r, "giay", Color(1, 0.95, 0.6, 0.35))
	draw_rect(Rect2(r.position.x + 52, r.position.y - 10, 80, 22), Color(0.92, 0.9, 0.85, 0.75))      # băng dính
	var muc: Color = Color(0.12, 0.14, 0.32)
	chu("PHIẾU ĐƠN  #%02d" % (da_lam + (0 if pha == "tach" and dat else 1)), r.position + Vector2(14, 34), 14, muc, 800)
	draw_line(r.position + Vector2(14, 44), Vector2(r.end.x - 14, r.position.y + 44), Color(muc, 0.5), 1.0)
	var ten: String = str(DON[idx][0])
	var cur: String = ""
	var y: float = r.position.y + 70.0
	for tu in ten.split(" "):
		var thu: String = (cur + " " + tu) if cur != "" else tu
		if rong_chu(thu, 16, 600) > r.size.x - 28.0:
			chu(cur, Vector2(r.position.x + 14, y), 16, muc, 600)
			y += 21.0
			cur = tu
		else:
			cur = thu
	chu(cur, Vector2(r.position.x + 14, y), 16, muc, 600)
	chu("Cắt lấy:", Vector2(r.position.x + 14, r.position.y + 136), 15, muc, 500)
	chu(_so(muc_tieu), Vector2(r.position.x + 12, r.position.y + 190), 50, Color(0.78, 0.1, 0.08), 800)
	chu("sai số ±%d%%" % int(round(sai_so * 100.0)), Vector2(r.position.x + 14, r.position.y + 218), 14, muc, 600)
	bo_xoay()
