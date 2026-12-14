extends Control
## Chương trình trên tivi nhà bà Năm: vẽ vào một SubViewport 320x180 rồi dùng làm texture màn hình (main.gd).
## Luân phiên thời sự (người dẫn, tít đỏ, chữ chạy), dự báo thời tiết, phim truyền hình (phụ đề), quảng cáo;
## đổi chương trình có chớp đen ngắn. mau_chu_dao: màu chung của hình đang chiếu, để đèn hắt từ tivi đổi theo.

const W: float = 320.0
const H: float = 180.0
const DAI: float = 16.0           # mỗi chương trình (giây)
const TIN: Array = [
	"Hà Nội: giá rau xanh tăng mạnh sau đợt mưa kéo dài",
	"Phường tổ chức tiêm phòng miễn phí cho trẻ em vào chủ nhật",
	"Giá vàng trong nước hôm nay tiếp tục giảm nhẹ",
	"Cảnh báo lừa đảo qua tin nhắn mời vay tiền nhanh",
	"Nhiều tuyến phố ngập sâu sau trận mưa lớn chiều qua",
]
const THOAI: Array = [
	["Anh đi đâu mà giờ này mới về?", "nu"],
	["Em đừng hỏi nữa, anh mệt lắm rồi.", "nam"],
	["Con nó hỏi bố suốt cả tối đấy.", "nu"],
	["Mai anh sẽ sang nói chuyện với mẹ.", "nam"],
	["Anh lúc nào cũng nói mai...", "nu"],
]
const THANH_PHO: Array = [["Hà Nội", 24, "may"], ["Hải Phòng", 23, "mua"], ["Đà Nẵng", 27, "nang"], ["Huế", 26, "may"], ["TP.HCM", 31, "nang"], ["Cần Thơ", 30, "mua"]]

var t: float = 0.0
var mau_chu_dao: Color = Color(0.3, 0.4, 0.7)


func _ready() -> void:
	size = Vector2(W, H)
	t = randf() * 60.0


func _process(d: float) -> void:
	t += d
	queue_redraw()


func f(w: int = 700) -> Font:
	return Settings.font(w)


func chu(s: String, p: Vector2, co: int, mau: Color, w: int = 700) -> void:
	draw_string(f(w), p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


func chu_vien(s: String, x: float, y: float, co: int, mau: Color) -> void:
	var r: float = f(700).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	draw_string_outline(f(700), Vector2(x - r / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, 4, Color(0, 0, 0, 0.9))
	draw_string(f(700), Vector2(x - r / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


func doc(r: Rect2, tren: Color, duoi: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([tren, tren, duoi, duoi]))


func _draw() -> void:
	var ct: int = int(t / DAI) % 4
	var k: float = fmod(t, DAI)
	match ct:
		0:
			_thoi_su(k)
		1:
			_thoi_tiet(k)
		2:
			_phim(k)
		3:
			_quang_cao(k)
	# logo kênh góc trên trái (trừ lúc quảng cáo)
	if ct != 3:
		draw_rect(Rect2(8, 7, 34, 14), Color(1, 1, 1, 0.85))
		chu("TV60", Vector2(11, 18), 10, Color(0.75, 0.08, 0.06), 800)
	# chớp chuyển cảnh
	if k < 0.12:
		draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, 1.0 - k / 0.12))


## Người (nửa thân) ở toạ độ chân dưới (x, y): áo, cổ, đầu, tóc, miệng nhép khi nói.
func nguoi(x: float, y: float, ty: float, ao: Color, toc: Color, nu: bool, noi: bool) -> void:
	var da: Color = Color(0.86, 0.68, 0.56)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 34 * ty, y), Vector2(x - 28 * ty, y - 34 * ty), Vector2(x - 12 * ty, y - 44 * ty),
		Vector2(x + 12 * ty, y - 44 * ty), Vector2(x + 28 * ty, y - 34 * ty), Vector2(x + 34 * ty, y)]), ao)
	draw_rect(Rect2(x - 5 * ty, y - 52 * ty, 10 * ty, 10 * ty), da.darkened(0.08))
	var dau: Vector2 = Vector2(x + sin(t * 1.7) * 0.8 * ty, y - 64 * ty)
	if nu:
		draw_rect(Rect2(dau.x - 15 * ty, dau.y - 6 * ty, 30 * ty, 30 * ty), toc)
	draw_circle(dau, 14 * ty, da)
	draw_arc(dau + Vector2(0, -2 * ty), 14.5 * ty, PI * 1.05, PI * 1.95, 12, toc, 7 * ty)
	draw_circle(dau + Vector2(-5 * ty, -1 * ty), 1.4 * ty, Color(0.1, 0.08, 0.07))
	draw_circle(dau + Vector2(5 * ty, -1 * ty), 1.4 * ty, Color(0.1, 0.08, 0.07))
	var mo: float = (0.6 + 2.2 * absf(sin(t * 11.0)) * absf(sin(t * 3.3))) if noi else 0.6
	draw_rect(Rect2(dau.x - 3.5 * ty, dau.y + 6 * ty, 7 * ty, mo * ty), Color(0.45, 0.15, 0.12))


func _thoi_su(k: float) -> void:
	mau_chu_dao = Color(0.25, 0.35, 0.65)
	doc(Rect2(0, 0, W, H), Color(0.12, 0.2, 0.45), Color(0.05, 0.08, 0.2))
	for i in 6:
		var x: float = 20.0 + i * 55.0
		draw_rect(Rect2(x, 0, 6, 120), Color(0.4, 0.6, 1.0, 0.12))
	draw_circle(Vector2(250, 40), 60, Color(0.3, 0.5, 0.95, 0.12))
	# bảng hình bên phải
	draw_rect(Rect2(178, 30, 120, 72), Color(0.9, 0.92, 0.95))
	doc(Rect2(180, 32, 116, 68), Color(0.55, 0.65, 0.5), Color(0.35, 0.4, 0.3))
	draw_rect(Rect2(180, 76, 116, 24), Color(0.25, 0.3, 0.25))
	for i in 5:
		draw_rect(Rect2(186 + i * 22, 58 - (i % 3) * 8, 16, 30 + (i % 3) * 8), Color(0.75, 0.72, 0.65))
	chu("TIN TRONG NƯỚC", Vector2(184, 44), 8, Color.WHITE, 800)
	# người dẫn + bàn
	nguoi(100, 122, 1.15, Color(0.12, 0.14, 0.22), Color(0.08, 0.06, 0.05), true, true)
	draw_colored_polygon(PackedVector2Array([Vector2(20, 112), Vector2(185, 112), Vector2(200, 132), Vector2(5, 132)]), Color(0.75, 0.78, 0.85))
	# tít đỏ + chữ chạy
	var i_tin: int = int(t / 5.0) % TIN.size()
	draw_rect(Rect2(0, 132, W, 20), Color(0.75, 0.06, 0.05))
	draw_rect(Rect2(0, 132, 46, 20), Color(0.95, 0.75, 0.1))
	chu("TIN MỚI", Vector2(4, 146), 9, Color(0.4, 0.05, 0.02), 800)
	chu(str(TIN[i_tin]), Vector2(52, 146), 10, Color.WHITE, 700)
	draw_rect(Rect2(0, 152, W, 16), Color(0.95, 0.95, 0.97))
	var chay: String = "   •   ".join(PackedStringArray(TIN))
	var rong: float = f(600).get_string_size(chay, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 40.0
	var x0: float = W - fmod(t * 38.0, rong + W)
	chu(chay, Vector2(x0, 164), 9, Color(0.1, 0.12, 0.2), 600)
	draw_rect(Rect2(270, 152, 50, 16), Color(0.1, 0.2, 0.5))
	chu(GameState.clock_str(), Vector2(276, 164), 9, Color.WHITE, 800)


func _thoi_tiet(k: float) -> void:
	mau_chu_dao = Color(0.25, 0.5, 0.75)
	doc(Rect2(0, 0, W, H), Color(0.2, 0.45, 0.75), Color(0.1, 0.3, 0.6))
	# dải đất hình chữ S đơn giản
	var dat: PackedVector2Array = PackedVector2Array([Vector2(70, 20), Vector2(120, 14), Vector2(132, 34), Vector2(110, 52), Vector2(128, 80),
		Vector2(150, 104), Vector2(160, 130), Vector2(148, 160), Vector2(112, 166), Vector2(122, 146), Vector2(132, 126), Vector2(112, 100),
		Vector2(92, 76), Vector2(86, 50), Vector2(64, 36)])
	draw_colored_polygon(dat, Color(0.35, 0.62, 0.3))
	draw_polyline(dat + PackedVector2Array([dat[0]]), Color(0.9, 0.95, 0.8, 0.7), 1.0)
	var vi_tri: Array = [Vector2(96, 30), Vector2(116, 34), Vector2(126, 86), Vector2(116, 76), Vector2(140, 150), Vector2(122, 160)]
	for i in THANH_PHO.size():
		var p: Vector2 = vi_tri[i]
		var kieu: String = str(THANH_PHO[i][2])
		_icon(p + Vector2(-16 if i % 2 == 0 else 16, 0), kieu)
	# bảng nhiệt độ bên phải
	draw_rect(Rect2(186, 26, 124, 116), Color(0.05, 0.1, 0.25, 0.75))
	chu("DỰ BÁO THỜI TIẾT", Vector2(192, 40), 10, Color(1, 0.85, 0.3), 800)
	var b: int = int(k / 5.0) % 2
	for i in 3:
		var tp: Array = THANH_PHO[b * 3 + i]
		chu(str(tp[0]), Vector2(194, 64 + i * 26), 10, Color.WHITE, 700)
		chu("%d°C" % int(tp[1]), Vector2(270, 64 + i * 26), 11, Color(1, 0.9, 0.5), 800)
		_icon(Vector2(256, 60 + i * 26), str(tp[2]), 0.55)
	draw_rect(Rect2(0, 152, W, 16), Color(0.95, 0.95, 0.97))
	chu("Đêm nay vùng núi phía Bắc trời rét, có nơi dưới 10 độ", Vector2(8, 164), 9, Color(0.1, 0.12, 0.2), 600)


func _icon(p: Vector2, kieu: String, ty: float = 1.0) -> void:
	match kieu:
		"nang":
			draw_circle(p, 7 * ty, Color(1, 0.8, 0.15))
			for i in 8:
				var a: float = TAU * i / 8.0 + t * 0.6
				draw_line(p + Vector2.from_angle(a) * 9 * ty, p + Vector2.from_angle(a) * 12 * ty, Color(1, 0.8, 0.15), 1.5)
		"may":
			draw_circle(p + Vector2(-4, 1) * ty, 5 * ty, Color(0.95, 0.95, 0.97))
			draw_circle(p + Vector2(3, -1) * ty, 7 * ty, Color(0.95, 0.95, 0.97))
			draw_circle(p + Vector2(8, 2) * ty, 4 * ty, Color(0.95, 0.95, 0.97))
		"mua":
			draw_circle(p + Vector2(-3, -2) * ty, 6 * ty, Color(0.7, 0.72, 0.78))
			draw_circle(p + Vector2(4, -3) * ty, 7 * ty, Color(0.7, 0.72, 0.78))
			for i in 3:
				var yy: float = fmod(t * 20.0 + i * 5.0, 10.0)
				draw_line(p + Vector2(-5 + i * 5, 4 + yy) * ty, p + Vector2(-7 + i * 5, 8 + yy) * ty, Color(0.6, 0.8, 1.0), 1.2)


func _phim(k: float) -> void:
	mau_chu_dao = Color(0.6, 0.45, 0.3)
	doc(Rect2(0, 0, W, H), Color(0.55, 0.42, 0.3), Color(0.3, 0.22, 0.15))
	# cửa sổ có rèm, đèn bàn
	draw_rect(Rect2(200, 20, 80, 70), Color(0.15, 0.2, 0.35))
	draw_rect(Rect2(196, 16, 18, 80), Color(0.7, 0.3, 0.25))
	draw_rect(Rect2(266, 16, 18, 80), Color(0.7, 0.3, 0.25))
	draw_circle(Vector2(60, 70), 18, Color(1, 0.85, 0.55, 0.35))
	draw_rect(Rect2(0, 120, W, 60), Color(0.25, 0.17, 0.12))
	var i_cau: int = int(k / 3.2) % THOAI.size()
	var nu_noi: bool = str(THOAI[i_cau][1]) == "nu"
	# hai người nói chuyện, máy quay hơi đẩy vào người đang nói
	var zoom: float = 1.15 + 0.05 * sin(t * 0.4)
	nguoi(110, 168, zoom, Color(0.75, 0.25, 0.35), Color(0.1, 0.07, 0.05), true, nu_noi)
	nguoi(220, 168, zoom * 1.05, Color(0.3, 0.35, 0.45), Color(0.08, 0.07, 0.06), false, not nu_noi)
	chu_vien(str(THOAI[i_cau][0]), W / 2.0, 160, 11, Color(1, 1, 0.85))
	chu("VỀ NHÀ - Tập 27", Vector2(232, 18), 8, Color(1, 1, 1, 0.8), 700)


func _quang_cao(k: float) -> void:
	var hue: float = fmod(t * 0.05, 1.0)
	var nen: Color = Color.from_hsv(hue, 0.6, 0.95)
	mau_chu_dao = nen
	doc(Rect2(0, 0, W, H), nen, nen.darkened(0.4))
	var c: Vector2 = Vector2(110, 95)
	for i in 12:
		var a: float = TAU * i / 12.0 + t * 0.3
		draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a) * 260, c + Vector2.from_angle(a + 0.22) * 260]), Color(1, 1, 1, 0.12))
	# hộp sữa
	var nay: float = absf(sin(t * 3.0)) * 4.0
	var hop: Rect2 = Rect2(c.x - 26, c.y - 50 - nay, 52, 90)
	draw_rect(hop, Color(0.97, 0.97, 0.98))
	draw_colored_polygon(PackedVector2Array([hop.position, hop.position + Vector2(26, -14), Vector2(hop.end.x, hop.position.y)]), Color(0.9, 0.9, 0.92))
	draw_rect(Rect2(hop.position.x, hop.position.y + 40, 52, 30), Color(0.2, 0.45, 0.9))
	chu("SỮA", Vector2(hop.position.x + 10, hop.position.y + 60), 12, Color.WHITE, 800)
	var s: float = 1.0 + 0.08 * sin(t * 4.0)
	chu("SỮA TƯƠI", Vector2(178, 70), int(18 * s), Color.WHITE, 800)
	chu("NGON MỖI NGÀY", Vector2(178, 92), 12, Color(1, 0.95, 0.6), 800)
	if k > 6.0:
		draw_rect(Rect2(178, 104, 96, 22), Color(0.85, 0.1, 0.08))
		chu("CHỈ 8.000đ", Vector2(186, 120), 12, Color.WHITE, 800)
