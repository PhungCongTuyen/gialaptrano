extends Control
## Tờ lịch bloc treo tường nhà bà Năm (vẽ vào SubViewport 256 x 384): bìa hoa sen phía trên lấy từ
## textures/nha_chu_tro/lich_bloc.png, tờ giấy xé theo ngày trong game: tháng, số ngày to (chủ nhật màu đỏ,
## ngày thường xanh đậm), thứ, ngày âm lịch. main.gd gọi dat_ngay(ngay) mỗi khi sang ngày mới.

const THU: Array = ["CHỦ NHẬT", "THỨ HAI", "THỨ BA", "THỨ TƯ", "THỨ NĂM", "THỨ SÁU", "THỨ BẢY"]
const THANG: Array = ["", "THÁNG MỘT", "THÁNG HAI", "THÁNG BA", "THÁNG TƯ", "THÁNG NĂM", "THÁNG SÁU", "THÁNG BẢY",
	"THÁNG TÁM", "THÁNG CHÍN", "THÁNG MƯỜI", "THÁNG MƯỜI MỘT", "THÁNG CHẠP"]

var bia: Texture2D = preload("res://textures/nha_chu_tro/lich_bloc.png")
var ngay: int = 1


func _ready() -> void:
	size = Vector2(256, 384)


func dat_ngay(n: int) -> void:
	ngay = n
	queue_redraw()


func _draw() -> void:
	var g = GameState
	var jd: float = g.jd_luc(ngay, 12 * 60)
	var d: Dictionary = Time.get_date_dict_from_unix_time(int((jd - 2440587.5) * 86400.0))
	# nền đỏ + bìa hoa sen (nửa trên ảnh gốc)
	draw_rect(Rect2(0, 0, 256, 384), Color(0.75, 0.12, 0.12))
	draw_texture_rect_region(bia, Rect2(0, 0, 256, 150), Rect2(0, 0, 256, 150))
	# giấy trắng, mép các tờ đã xé lộ ở đáy
	draw_rect(Rect2(22, 150, 212, 226), Color(0.96, 0.95, 0.91))
	for k in 5:
		draw_line(Vector2(22, 376 - k * 2), Vector2(234, 376 - k * 2), Color(0.84, 0.82, 0.78))
	var f: Font = Settings.font(700)
	var f2: Font = Settings.font(500)
	var cn: bool = int(d["weekday"]) == 0
	var mau: Color = Color(0.82, 0.1, 0.1) if cn else Color(0.1, 0.16, 0.4)
	_giua(f, THANG[int(d["month"])] + " %d" % int(d["year"]), 177, 17, Color(0.12, 0.12, 0.12))
	_giua(f, str(int(d["day"])), 290, 118, mau)
	_giua(f, THU[int(d["weekday"])], 334, 22, mau)
	var am: int = g.ngay_am(ngay)
	# tháng âm: ngày 1 trong game là mùng 1 tháng 8 âm lịch, mỗi lần qua mùng 1 thì sang tháng mới
	var thang_am: int = 8 + int(floor((g.jd_luc(ngay, 1439) - g.SOC_GOC_JD) / g.THANG_SOC)) - int(floor((g.jd_luc(1, 1439) - g.SOC_GOC_JD) / g.THANG_SOC))
	thang_am = (thang_am - 1) % 12 + 1
	_giua(f2, "Ngày %d tháng %d Âm lịch" % [am, thang_am], 362, 13, Color(0.3, 0.3, 0.3))
	# kẹp sắt
	draw_rect(Rect2(108, 140, 40, 18), Color(0.66, 0.66, 0.68))


func _giua(f: Font, s: String, y: float, sz: int, c: Color) -> void:
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	draw_string(f, Vector2(128 - w / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, c)
