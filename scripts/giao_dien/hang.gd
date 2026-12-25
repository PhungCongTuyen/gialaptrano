extends Control
## Một hàng cài đặt: tên bên trái, ô chỉnh bên phải (chọn ‹ › / thanh trượt / công tắc / phím). Dùng được bằng chuột lẫn bàn phím.

signal nhin(m: Dictionary)
const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
const RONG: float = 270.0
const LE: float = 16.0
var m: Dictionary
var _t: float = 0.0
var _keo: bool = false
var _bat: float = 0.0
var _tro: int = 0            ## -1 / 1: chuột đang ở mũi tên trái / phải


func _init(muc: Dictionary = {}) -> void:
	m = muc


func _ready() -> void:
	custom_minimum_size.y = 44.0
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(grab_focus)
	focus_entered.connect(func() -> void:
		K.keu(self, "di")
		nhin.emit(m))
	if m.has("k"):
		CaiDat.doi.connect(func(k: String) -> void:
			if k == "" or k == m["k"] or (m.has("can") and k == m["can"][0]): queue_redraw())
		_bat = 1.0 if m["kieu"] == "bat" and CaiDat.gt[m["k"]] else 0.0


func khoa() -> bool:
	return m.has("can") and CaiDat.gt[m["can"][0]] != m["can"][1]


func _process(dt: float) -> void:
	var c: float = _t + _bat
	_t = lerpf(_t, 1.0 if has_focus() else 0.0, 1.0 - exp(-18.0 * dt))
	if m.get("kieu", "") == "bat":
		_bat = lerpf(_bat, 1.0 if CaiDat.gt[m["k"]] else 0.0, 1.0 - exp(-20.0 * dt))
	if absf(c - _t - _bat) > 0.0004:
		queue_redraw()


func _o() -> Rect2:
	return Rect2(size.x - RONG - LE, 0, RONG, size.y)


func _draw() -> void:
	var f: Font = K.chu(500)
	var fd: Font = K.chu(600)
	var g: float = size.y * 0.5
	var nen: float = g + (f.get_ascent(16) - f.get_descent(16)) * 0.5
	var kh: float = 0.38 if khoa() else 1.0
	draw_rect(Rect2(Vector2.ZERO, size), Color(K.CHU, 0.055 * _t))
	draw_rect(Rect2(0, 0, 2, size.y), Color(K.DEN, _t))
	draw_string(f, Vector2(LE, nen), m["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(K.MO.lerp(K.CHU, _t), K.MO.lerp(K.CHU, _t).a * kh))
	if m.has("k") and CaiDat.khac(m["k"]):          # chấm báo mục này chưa lưu
		draw_circle(Vector2(LE + f.get_string_size(m["ten"], HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 12.0, g), 3.0, K.DEN, true, -1.0, true)
	var o: Rect2 = _o()
	match m["kieu"]:
		"chon":
			var n: int = m["gt"].size()
			var v: int = CaiDat.gt[m["k"]]
			var toi_da: int = n - 2 if m["k"] == "muc" else n - 1
			for s in [-1, 1]:
				var con: bool = (v > 0 if s < 0 else v < toi_da) and not khoa()
				var x: float = o.position.x + 12.0 if s < 0 else o.end.x - 12.0
				var mau: Color = Color(K.DEN if _tro == s else K.CHU, (0.45 + 0.5 * _t) if con else 0.12)
				draw_polyline(PackedVector2Array([Vector2(x - 3.5 * s, g - 6), Vector2(x + 3.0 * s, g), Vector2(x - 3.5 * s, g + 6)]), mau, 1.8, true)
			draw_string(fd, Vector2(o.position.x, nen - 3.0), m["gt"][v], HORIZONTAL_ALIGNMENT_CENTER, o.size.x, 15, Color(K.CHU, (0.80 + 0.2 * _t) * kh))
			var r: float = minf(20.0, 130.0 / n)
			for i in n:
				draw_rect(Rect2(o.get_center().x + (i - n * 0.5) * r + 2.0, size.y - 11.0, r - 4.0, 2), Color(K.DEN, 0.95 * kh) if i == v else Color(K.CHU, 0.16 * kh))
		"truot":
			var v2: float = CaiDat.gt[m["k"]]
			var p: float = (v2 - m["min"]) / (m["max"] - m["min"])
			var a: float = o.position.x + 4.0
			var b: float = o.end.x - 66.0
			draw_rect(Rect2(a, g - 1.5, b - a, 3), Color(K.CHU, 0.16))
			draw_rect(Rect2(a, g - 1.5, (b - a) * p, 3), Color(K.DEN, 0.70 + 0.30 * _t))
			var x2: float = a + (b - a) * p
			draw_circle(Vector2(x2, g), 6.5 + 1.5 * _t, K.CHU, true, -1.0, true)
			draw_string(fd, Vector2(o.end.x - 58.0, nen), "%d%s" % [int(v2), m["dv"]], HORIZONTAL_ALIGNMENT_RIGHT, 58.0, 15, Color(K.CHU, 0.80 + 0.2 * _t))
		"bat":
			var x3: float = o.end.x - 46.0
			draw_style_box(K.hop(Color(K.CHU, 0.14).lerp(K.DEN, _bat), 11), Rect2(x3, g - 11, 46, 22))
			draw_circle(Vector2(lerpf(x3 + 11, x3 + 35, _bat), g), 8.0, K.CHU.lerp(K.NEN, _bat), true, -1.0, true)
			draw_string(fd, Vector2(o.position.x, nen), "Bật" if CaiDat.gt[m["k"]] else "Tắt", HORIZONTAL_ALIGNMENT_RIGHT, o.size.x - 58.0, 15, Color(K.CHU, 0.62 + 0.3 * _t))
		"phim":
			var x4: float = o.end.x
			for i in range(m["gt"].size() - 1, -1, -1):
				var t: String = m["gt"][i]
				var w: float = maxf(28.0, fd.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 18.0)
				x4 -= w
				draw_style_box(K.hop(Color(K.CHU, 0.07 + 0.05 * _t), 4, Color(K.CHU, 0.30)), Rect2(x4, g - 14, w, 28))
				draw_string(fd, Vector2(x4, g + 5.0), t, HORIZONTAL_ALIGNMENT_CENTER, w, 13, Color(K.CHU, 0.9))
				x4 -= 6.0


func _nac(s: int) -> void:
	if not m.has("k") or khoa():
		return
	var k: String = m["k"]
	var v: Variant = CaiDat.gt[k]
	match m["kieu"]:
		"chon": v = clampi(v + s, 0, m["gt"].size() - (2 if k == "muc" else 1))
		"truot": v = clampi(v + s * m["buoc"], m["min"], m["max"])
		"bat": v = not v
	if v != CaiDat.gt[k]:
		K.keu(self, "nac")
		CaiDat.dat(k, v)


func _gui_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_left", true) or ev.is_action_pressed("ui_right", true):
		accept_event()
		_nac(-1 if ev.is_action_pressed("ui_left", true) else 1)
	elif ev.is_action_pressed("ui_accept") and m["kieu"] == "bat":
		accept_event()
		_nac(1)
	elif ev is InputEventMouseMotion:
		var o: Rect2 = _o()
		var t: int = 0
		if m["kieu"] == "chon" and o.has_point(ev.position):
			t = -1 if ev.position.x < o.get_center().x else 1
		if t != _tro:
			_tro = t
			queue_redraw()
		if _keo:
			_theo(ev.position.x)
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		var o2: Rect2 = _o()
		if not ev.pressed:
			_keo = false
		elif m["kieu"] == "bat":
			_nac(1)
		elif o2.has_point(ev.position):
			if m["kieu"] == "chon":
				_nac(-1 if ev.position.x < o2.get_center().x else 1)
			elif m["kieu"] == "truot":
				_keo = true
				_theo(ev.position.x)


func _theo(x: float) -> void:
	var o: Rect2 = _o()
	var a: float = o.position.x + 4.0
	var b: float = o.end.x - 66.0
	var v: int = int(snappedf(lerpf(m["min"], m["max"], clampf((x - a) / (b - a), 0.0, 1.0)), m["buoc"]))
	if v != CaiDat.gt[m["k"]]:
		CaiDat.dat(m["k"], v)
