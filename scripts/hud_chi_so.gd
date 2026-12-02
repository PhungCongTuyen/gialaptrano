extends Control
## Ba đồng hồ chỉ số ở góc dưới trái: nước (giọt nước), độ no (bát cơm), tình cảm (trái tim).
## Mỗi chỉ số là một vòng tròn: nền tối mờ, cung tiến độ có màu riêng, biểu tượng vẽ bằng đa giác ở giữa.
## Dưới 25%: cung chuyển đỏ và đập nhẹ để báo động. Giá trị trôi mượt khi thay đổi.

const R: float = 30.0          # bán kính vòng
const CACH: float = 80.0       # khoảng cách tâm hai vòng
const MAU: Array = [Color(0.36, 0.72, 1.0), Color(1.0, 0.72, 0.3), Color(1.0, 0.42, 0.55)]
const DO: Color = Color(1.0, 0.3, 0.26)

var gia_tri: Array = [100.0, 100.0, 60.0]   # nước, no, tình cảm (0..100)
var _hien: Array = [100.0, 100.0, 60.0]
var _t: float = 0.0
var _font: Font


func _ready() -> void:
	custom_minimum_size = Vector2(CACH * 3.0, R * 2.0 + 10.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = Settings.font(600)


func dat(nuoc: float, no: float, tinh_cam: float) -> void:
	gia_tri = [nuoc, no, tinh_cam]


func _process(delta: float) -> void:
	_t += delta
	var doi: bool = false
	for i in 3:
		var v: float = move_toward(_hien[i], gia_tri[i], delta * 60.0)
		if v != _hien[i]:
			_hien[i] = v
			doi = true
	if doi or _thap():
		queue_redraw()


func _thap() -> bool:
	for v in _hien:
		if v < 25.0:
			return true
	return false


func _draw() -> void:
	for i in 3:
		var c: Vector2 = Vector2(R + 4.0 + CACH * float(i), R + 4.0)
		var v: float = clampf(_hien[i] / 100.0, 0.0, 1.0)
		var thap: bool = _hien[i] < 25.0
		var nhip: float = 0.5 + 0.5 * sin(_t * 6.0) if thap else 0.0
		var mau: Color = DO.lerp(Color(1, 0.75, 0.7), nhip * 0.4) if thap else MAU[i]
		# nền + viền mờ
		draw_circle(c, R + 3.0, Color(0, 0, 0, 0.45))
		draw_arc(c, R, 0.0, TAU, 64, Color(1, 1, 1, 0.13), 4.0, true)
		# cung tiến độ: bắt đầu từ đỉnh, chạy theo chiều kim đồng hồ
		if v > 0.004:
			draw_arc(c, R, -PI / 2.0, -PI / 2.0 + TAU * v, maxi(8, int(64.0 * v)), mau, 4.0, true)
		if thap:
			draw_arc(c, R + 5.0 + nhip * 2.0, 0.0, TAU, 64, Color(DO, 0.25 * nhip), 2.0, true)
		var mi: Color = Color(1, 1, 1, 0.92) if not thap else mau
		# biểu tượng nhỏ lại, nhích lên; con số nằm trong vòng, ngay dưới biểu tượng
		var ci: Vector2 = c + Vector2(0, -6.0)
		draw_set_transform(ci, 0.0, Vector2(0.78, 0.78))
		match i:
			0:
				_giot(Vector2.ZERO, mi)
			1:
				_bat(Vector2.ZERO, mi)
			2:
				_tim(Vector2.ZERO, mi)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var s: String = str(int(round(_hien[i])))
		var w: float = _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(_font, Vector2(c.x - w / 2.0, c.y + 18.0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.85) if not thap else mau)


## Giọt nước: nửa tròn dưới + chóp nhọn trên, có ánh sáng nhỏ.
func _giot(c: Vector2, mau: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var r: float = 8.5
	var o: Vector2 = c + Vector2(0, 3.5)
	pts.append(o + Vector2(0, -r * 2.0))
	for k in range(0, 21):
		var a: float = -PI * 0.18 + (PI * 1.36) * float(k) / 20.0
		pts.append(o + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, mau)
	draw_arc(o + Vector2(-2.6, 0.5), 4.0, PI * 0.6, PI * 1.05, 8, Color(0, 0, 0, 0.35), 1.6, true)


## Bát cơm: lòng bát + chân bát, ngọn cơm, đôi đũa.
func _bat(c: Vector2, mau: Color) -> void:
	var o: Vector2 = c + Vector2(0, 2.0)
	var pts: PackedVector2Array = PackedVector2Array()
	for k in range(0, 17):
		var a: float = PI * float(k) / 16.0
		pts.append(o + Vector2(cos(a) * 12.0, sin(a) * 9.0))
	draw_colored_polygon(pts, mau)
	draw_rect(Rect2(o + Vector2(-4.0, 8.0), Vector2(8.0, 3.0)), mau)
	var com: PackedVector2Array = PackedVector2Array()
	for k in range(0, 17):
		var a: float = PI + PI * float(k) / 16.0
		com.append(o + Vector2(cos(a) * 10.0, sin(a) * 6.5 - 0.5))
	draw_colored_polygon(com, Color(mau, 0.55))
	draw_line(o + Vector2(2.0, -4.0), o + Vector2(13.0, -15.0), mau, 1.8, true)
	draw_line(o + Vector2(5.0, -3.0), o + Vector2(15.0, -12.5), mau, 1.8, true)


## Trái tim: hai thùy tròn + mũi nhọn dưới.
func _tim(c: Vector2, mau: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var s: float = 0.62
	for k in range(0, 40):
		var t: float = TAU * float(k) / 40.0
		var x: float = 16.0 * pow(sin(t), 3.0)
		var y: float = -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		pts.append(c + Vector2(x, y + 1.5) * s)
	draw_colored_polygon(pts, mau)
