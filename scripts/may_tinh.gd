extends CanvasLayer
## Màn hình máy tính ở nhà: hình nền, hai biểu tượng (Việc Quanh Đây: app tìm việc; Ops: phần mềm livestream),
## thanh tác vụ có đồng hồ. Mở app tìm việc ra cửa sổ tin tuyển dụng (GameState.viec_*).
## main.gd: mo() để bật; tín hiệu dong (tắt máy), mo_stream (bấm Ops), da_nhan_viec (vừa nhận việc).

signal dong
signal mo_stream
signal da_nhan_viec(info: Dictionary)

const UIStyle = preload("res://scripts/ui_style.gd")
const XANH_VIEC: Color = Color(0.13, 0.55, 0.36)
const DO_OPS: Color = Color(0.78, 0.18, 0.16)
const NEN_CUA_SO: Color = Color(0.97, 0.97, 0.95)
const CHU_TOI: Color = Color(0.13, 0.14, 0.16)
const CHU_MO: Color = Color(0.42, 0.44, 0.47)

var dang_mo: bool = false
var _goc: Control
var _cua_so: Control = null
var _dong_ho: Label
var _huy_hieu: Control


func _ready() -> void:
	layer = 30
	visible = false


func mo() -> void:
	if dang_mo:
		return
	dang_mo = true
	GameState.viec()          # tạo hàng đợi việc nếu chưa có
	for c in get_children():
		c.queue_free()
	_cua_so = null
	_dung_man_hinh()
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func tat() -> void:
	if not dang_mo:
		return
	dang_mo = false
	visible = false
	for c in get_children():
		c.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	dong.emit()


func _unhandled_input(e: InputEvent) -> void:
	if not dang_mo:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _cua_so != null:
			_dong_cua_so()
		else:
			tat()


func _process(_d: float) -> void:
	if dang_mo and _dong_ho != null:
		_dong_ho.text = "%s   ·   Ngày %d" % [GameState.clock_str(), GameState.day]


# ---------------------------------------------------------------- màn hình chính

func _dung_man_hinh() -> void:
	_goc = Control.new()
	_goc.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_goc)
	# hình nền: chuyển màu xanh đêm -> tím than, có vệt sáng chéo
	var nen: TextureRect = TextureRect.new()
	nen.set_anchors_preset(Control.PRESET_FULL_RECT)
	nen.stretch_mode = TextureRect.STRETCH_SCALE
	var gt: GradientTexture2D = GradientTexture2D.new()
	var gr: Gradient = Gradient.new()
	gr.set_color(0, Color(0.09, 0.2, 0.3))
	gr.set_color(1, Color(0.13, 0.09, 0.2))
	gr.add_point(0.55, Color(0.1, 0.24, 0.33))
	gt.gradient = gr
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 1)
	gt.width = 256
	gt.height = 256
	nen.texture = gt
	nen.mouse_filter = Control.MOUSE_FILTER_STOP
	_goc.add_child(nen)
	var vet: Label = UIStyle.label("60", 420, Color(1, 1, 1, 0.035))
	vet.add_theme_font_override("font", Settings.font(800))
	vet.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	vet.position = Vector2(-640, -300)
	vet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_goc.add_child(vet)
	# biểu tượng
	var cot: VBoxContainer = VBoxContainer.new()
	cot.position = Vector2(36, 34)
	cot.add_theme_constant_override("separation", 26)
	_goc.add_child(cot)
	var viec_icon: Control = _bieu_tuong("Việc Quanh Đây", "VIỆC", XANH_VIEC, _mo_viec)
	cot.add_child(viec_icon)
	_huy_hieu = _cham_than()
	_huy_hieu.position = Vector2(62, -8)
	_huy_hieu.visible = GameState.viec_co_tin_moi()
	viec_icon.get_child(0).add_child(_huy_hieu)
	cot.add_child(_bieu_tuong("Ops", "● Ops", DO_OPS, _bam_ops))
	# thanh tác vụ
	var tb: PanelContainer = PanelContainer.new()
	tb.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	tb.offset_top = -46
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.08, 0.92)
	sb.content_margin_left = 14
	sb.content_margin_right = 18
	tb.add_theme_stylebox_override("panel", sb)
	_goc.add_child(tb)
	var hang: HBoxContainer = HBoxContainer.new()
	hang.add_theme_constant_override("separation", 16)
	tb.add_child(hang)
	var tat_b: Button = _nut("⏻  Tắt máy", Color(0.85, 0.85, 0.85), Color(1, 1, 1, 0.06))
	tat_b.pressed.connect(tat)
	hang.add_child(tat_b)
	var gian: Control = Control.new()
	gian.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hang.add_child(gian)
	_dong_ho = UIStyle.label("", 18, Color(0.9, 0.9, 0.9))
	_dong_ho.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hang.add_child(_dong_ho)
	var goi_y: Label = UIStyle.label("Esc: tắt máy", 14, Color(0.7, 0.7, 0.7))
	goi_y.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hang.add_child(goi_y)


func _bieu_tuong(ten: String, chu: String, mau: Color, cb: Callable) -> Control:
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var o: Button = Button.new()
	o.custom_minimum_size = Vector2(76, 76)
	o.text = chu
	o.add_theme_font_size_override("font_size", 17 if chu.length() > 4 else 20)
	o.add_theme_font_override("font", Settings.font(800))
	o.add_theme_color_override("font_color", Color.WHITE)
	o.add_theme_color_override("font_hover_color", Color.WHITE)
	o.add_theme_color_override("font_pressed_color", Color.WHITE)
	o.add_theme_color_override("font_focus_color", Color.WHITE)
	for st in ["normal", "hover", "pressed", "focus"]:
		var s: StyleBoxFlat = StyleBoxFlat.new()
		s.bg_color = mau.lightened(0.12) if st == "hover" else (mau.darkened(0.15) if st == "pressed" else mau)
		s.set_corner_radius_all(16)
		if st == "hover" or st == "focus":
			s.border_color = Color(1, 1, 1, 0.75)
			s.set_border_width_all(2)
		s.shadow_color = Color(0, 0, 0, 0.35)
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
		o.add_theme_stylebox_override(st, s)
	o.pressed.connect(cb)
	v.add_child(o)
	var l: Label = UIStyle.label(ten, 15, Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(76, 0)
	UIStyle.bong_mem(l, 0.9)
	v.add_child(l)
	return v


func _cham_than() -> Control:
	var p: Panel = Panel.new()
	p.custom_minimum_size = Vector2(26, 26)
	p.size = Vector2(26, 26)
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color(1.0, 0.78, 0.12)
	s.set_corner_radius_all(13)
	s.border_color = Color(0.25, 0.15, 0.0)
	s.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", s)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l: Label = UIStyle.label("!", 18, Color(0.2, 0.1, 0.0))
	l.add_theme_font_override("font", Settings.font(800))
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	var tw: Tween = p.create_tween().set_loops()
	tw.tween_property(p, "scale", Vector2(1.15, 1.15), 0.45)
	tw.tween_property(p, "scale", Vector2(1.0, 1.0), 0.45)
	p.pivot_offset = Vector2(13, 13)
	return p


func _nut(text: String, chu: Color, nen: Color, co: int = 16) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", co)
	b.add_theme_font_override("font", Settings.font(600))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, chu)
	b.add_theme_color_override("font_disabled_color", Color(chu, 0.45))
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s: StyleBoxFlat = StyleBoxFlat.new()
		s.bg_color = nen.lightened(0.1) if st == "hover" else (Color(nen, nen.a * 0.5) if st == "disabled" else nen)
		s.set_corner_radius_all(6)
		s.content_margin_left = 14
		s.content_margin_right = 14
		s.content_margin_top = 6
		s.content_margin_bottom = 6
		b.add_theme_stylebox_override(st, s)
	return b


func _bam_ops() -> void:
	tat()
	mo_stream.emit()


# ---------------------------------------------------------------- app Việc Quanh Đây

func _mo_viec() -> void:
	if _cua_so != null:
		_dong_cua_so()
	var g = GameState
	var w: PanelContainer = PanelContainer.new()
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = NEN_CUA_SO
	s.set_corner_radius_all(8)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 18
	w.add_theme_stylebox_override("panel", s)
	w.set_anchors_preset(Control.PRESET_CENTER)
	w.custom_minimum_size = Vector2(780, 540)
	w.position = Vector2(-390, -290)
	_goc.add_child(w)
	_cua_so = w
	var cot: VBoxContainer = VBoxContainer.new()
	cot.add_theme_constant_override("separation", 0)
	w.add_child(cot)
	# thanh tiêu đề
	var tieu_de: PanelContainer = PanelContainer.new()
	var ts: StyleBoxFlat = StyleBoxFlat.new()
	ts.bg_color = XANH_VIEC
	ts.corner_radius_top_left = 8
	ts.corner_radius_top_right = 8
	ts.content_margin_left = 18
	ts.content_margin_right = 8
	ts.content_margin_top = 8
	ts.content_margin_bottom = 8
	tieu_de.add_theme_stylebox_override("panel", ts)
	cot.add_child(tieu_de)
	var th: HBoxContainer = HBoxContainer.new()
	tieu_de.add_child(th)
	var tl: Label = UIStyle.label("Việc Quanh Đây", 20, Color.WHITE)
	tl.add_theme_font_override("font", Settings.font(800))
	th.add_child(tl)
	var tl2: Label = UIStyle.label("   tin tuyển dụng trong khu phố", 15, Color(1, 1, 1, 0.8))
	tl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	th.add_child(tl2)
	var x: Button = _nut("✕", Color.WHITE, Color(1, 1, 1, 0.0), 18)
	x.pressed.connect(_dong_cua_so)
	th.add_child(x)
	# nội dung
	var lo: MarginContainer = MarginContainer.new()
	for k in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		lo.add_theme_constant_override(k, 24)
	lo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cot.add_child(lo)
	var cuon: ScrollContainer = ScrollContainer.new()
	cuon.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lo.add_child(cuon)
	var ds: VBoxContainer = VBoxContainer.new()
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ds.add_theme_constant_override("separation", 14)
	cuon.add_child(ds)
	var tt: String = g.viec_trang_thai()
	match tt:
		"moi":
			ds.add_child(_the_viec(g.viec_moi(), true))
			g.viec_danh_dau_da_xem()
			if _huy_hieu != null:
				_huy_hieu.visible = false
		"cho", "hom_nay":
			ds.add_child(_the_viec(g.viec_dang(), false))
		"dang_lam":
			ds.add_child(_dong(UIStyle.label("Bạn đang làm việc ở %s." % str(g.viec_dang().get("ten_quan", "")), 19, CHU_TOI)))
		"xong":
			var hn: Dictionary = (g.viec()["xong"] as Dictionary)
			var tien: int = 0
			for k in hn:
				if int(hn[k]["ngay"]) == g.day:
					tien = int(hn[k]["tien"])
			ds.add_child(_trong("Hôm nay bạn đã làm xong một việc (nhận %s)." % g.fmt_money(tien),
				"Mỗi ngày chỉ nhận một việc. Mai quay lại xem có tin mới không nhé."))
		_:
			ds.add_child(_trong("Chưa có tin tuyển dụng phù hợp quanh bạn.",
				"Hệ thống sẽ báo bằng dấu (!) khi có việc mới. Hãy quay lại kiểm tra mỗi ngày."))
	# việc đã làm
	var xong: Dictionary = g.viec()["xong"]
	if xong.size() > 0:
		ds.add_child(_dong(UIStyle.label("Việc đã làm", 15, CHU_MO)))
		for id in xong:
			var info: Dictionary = g.viec_info(str(id))
			ds.add_child(_dong(UIStyle.label("Ngày %d  ·  %s  ·  %s  ·  %s" % [int(xong[id]["ngay"]), str(info.get("ten_quan", "")),
				str(info.get("ten", id)), g.fmt_money(int(xong[id]["tien"]))], 15, CHU_TOI)))


func _dong(c: Label) -> Label:
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return c


func _trong(chinh: String, phu: String) -> Control:
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var gian: Control = Control.new()
	gian.custom_minimum_size = Vector2(0, 90)
	v.add_child(gian)
	var a: Label = _dong(UIStyle.label(chinh, 22, CHU_TOI))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	a.add_theme_font_override("font", Settings.font(700))
	v.add_child(a)
	var b: Label = _dong(UIStyle.label(phu, 16, CHU_MO))
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	return v


## Thẻ tin tuyển dụng. moi = chưa nhận (có nút Nhận việc); ngược lại hiện tình trạng việc đã nhận.
func _the_viec(m: Dictionary, moi: bool) -> Control:
	var g = GameState
	var p: PanelContainer = PanelContainer.new()
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.bg_color = Color.WHITE
	s.border_color = Color(XANH_VIEC, 0.55)
	s.set_border_width_all(1)
	s.border_width_left = 5
	s.set_corner_radius_all(6)
	s.set_content_margin_all(18)
	p.add_theme_stylebox_override("panel", s)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var ten: Label = _dong(UIStyle.label(str(m["ten"]), 24, CHU_TOI))
	ten.add_theme_font_override("font", Settings.font(800))
	v.add_child(ten)
	v.add_child(_dong(UIStyle.label("%s  ·  %s" % [str(m["ten_quan"]), str(m.get("vi_tri", ""))], 16, XANH_VIEC.darkened(0.15))))
	v.add_child(_dong(UIStyle.label(str(m["mo_ta"]), 16, CHU_TOI)))
	var cm: Array = m["co_mat"]
	var gio: String = "Có mặt: %s – %s" % [g.clock_of(int(cm[0])), g.clock_of(int(cm[1]))]
	gio += ("   ·   Làm đến %s" % g.clock_of(int(m["ket_thuc"]))) if m.has("ket_thuc") else ("   ·   Khoảng %d tiếng" % int(round(float(m.get("gio_lam", 60)) / 60.0)))
	v.add_child(_dong(UIStyle.label(gio, 16, CHU_TOI)))
	var th: Array = m["thuong"]
	v.add_child(_dong(UIStyle.label("Thù lao: %s – %s (theo chất lượng công việc)" % [g.fmt_money(int(th[0])), g.fmt_money(int(th[1]))], 16, CHU_TOI)))
	var gian: Control = Control.new()
	gian.custom_minimum_size = Vector2(0, 6)
	v.add_child(gian)
	if moi:
		var kip: bool = g.minutes <= float(cm[1]) - 10.0
		if not kip:
			v.add_child(_dong(UIStyle.label("Đã quá giờ có mặt hôm nay: nhận bây giờ thì bắt đầu từ %s sáng mai." % g.clock_of(int(cm[0])), 15, Color(0.7, 0.35, 0.05))))
		var b: Button = _nut("Nhận việc" if kip else "Nhận việc (làm sáng mai)", Color.WHITE, XANH_VIEC, 18)
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		b.pressed.connect(func():
			var info: Dictionary = g.viec_nhan()
			if not info.is_empty():
				_dong_cua_so()
				_mo_viec()
				da_nhan_viec.emit(info))
		v.add_child(b)
	else:
		var vv: Dictionary = g.viec()
		var hom_nay: bool = int(vv["bat_dau_ngay"]) == g.day
		var trang: String = ("ĐÃ NHẬN  ·  Hôm nay: có mặt ở quán trước %s, gặp %s để bắt đầu." % [g.clock_of(int(cm[1])), str(m.get("chu", "chủ quán"))]) if hom_nay \
			else ("ĐÃ NHẬN  ·  Ngày mai (ngày %d): có mặt %s – %s." % [int(vv["bat_dau_ngay"]), g.clock_of(int(cm[0])), g.clock_of(int(cm[1]))])
		var lt: Label = _dong(UIStyle.label(trang, 16, XANH_VIEC.darkened(0.2)))
		lt.add_theme_font_override("font", Settings.font(700))
		v.add_child(lt)
		if bool(vv["doi_lich"]):
			v.add_child(_dong(UIStyle.label("Hôm trước bạn đến muộn nên việc đã dời lịch.", 14, Color(0.7, 0.35, 0.05))))
	return p


func _dong_cua_so() -> void:
	if _cua_so != null:
		_cua_so.queue_free()
		_cua_so = null
