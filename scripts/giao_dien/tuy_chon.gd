extends Control
## Màn hình Tùy chọn: cột thẻ bên trái, danh sách ở giữa, phần giải thích bên phải. Dùng chung cho màn hình chính và lúc tạm dừng.

signal dong_lai
const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
const Hang: GDScript = preload("res://scripts/giao_dien/hang.gd")
const Nut: GDScript = preload("res://scripts/giao_dien/nut.gd")
const HoiLai: GDScript = preload("res://scripts/giao_dien/hop_thoai.gd")
const THE: Array = [["do_hoa", "Đồ họa"], ["am_thanh", "Âm thanh"], ["dieu_khien", "Điều khiển"], ["chuot", "Chuột"]]
var the: int = -1
var _nut: Array = []
var _cuon: ScrollContainer
var _ds: VBoxContainer
var _ten: Label
var _mt: Label
var _nang: Control
var _muc_nang: int = 0
var _fps: Label
var _md: Control
var _luu: Control
var _bao: Label
var _vua_luu: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var le: MarginContainer = MarginContainer.new()
	le.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for x in [["left", 72], ["right", 72], ["top", 52], ["bottom", 34]]:
		le.add_theme_constant_override("margin_" + x[0], x[1])
	add_child(le)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	le.add_child(v)
	v.add_child(K.nhan("Tùy chọn", 34, K.CHU, 700))
	v.add_child(_cach(22))
	var h: HBoxContainer = HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 34)
	v.add_child(h)
	# ---- cột thẻ
	var c: VBoxContainer = VBoxContainer.new()
	c.custom_minimum_size.x = 176
	c.add_theme_constant_override("separation", 2)
	h.add_child(c)
	for i in THE.size():
		var n: Control = _The.new(THE[i][1])
		n.bam.connect(mo.bind(i))
		c.add_child(n)
		_nut.append(n)
	# ---- danh sách
	_cuon = ScrollContainer.new()
	_cuon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cuon.size_flags_stretch_ratio = 2.5
	_cuon.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_cuon.follow_focus = true
	var tc: VScrollBar = _cuon.get_v_scroll_bar()
	for s in ["scroll", "scroll_focus"]:
		tc.add_theme_stylebox_override(s, K.hop(Color(K.CHU, 0.04), 2))
	for s in [["grabber", 0.22], ["grabber_highlight", 0.4], ["grabber_pressed", 0.55]]:
		var b: StyleBoxFlat = K.hop(Color(K.CHU, s[1]), 2)
		b.content_margin_left = 2
		b.content_margin_right = 2
		tc.add_theme_stylebox_override(s[0], b)
	h.add_child(_cuon)
	# ---- giải thích
	var p: VBoxContainer = VBoxContainer.new()
	p.custom_minimum_size.x = 250
	p.add_theme_constant_override("separation", 12)
	h.add_child(p)
	_ten = K.nhan("", 18, K.CHU, 700)
	_ten.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(_ten)
	_mt = K.nhan("", 14, K.MO)
	_mt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mt.add_theme_constant_override("line_spacing", 5)
	p.add_child(_mt)
	_nang = Control.new()
	_nang.custom_minimum_size.y = 44
	_nang.draw.connect(_ve_nang)
	p.add_child(_nang)
	var d: Control = Control.new()
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_child(d)
	_fps = K.nhan("", 13, K.NHAT, 600)
	p.add_child(_fps)
	# ---- chân trang
	v.add_child(_cach(16))
	var g: ColorRect = ColorRect.new()
	g.color = K.VACH
	g.custom_minimum_size.y = 1
	v.add_child(g)
	v.add_child(_cach(10))
	var f: HBoxContainer = HBoxContainer.new()
	f.add_theme_constant_override("separation", 26)
	v.add_child(f)
	f.add_child(_goi_y("Esc", "Quay lại", dong))
	_md = _goi_y("R", "Đặt lại thẻ này", _dat_lai)
	f.add_child(_md)
	var x: Control = Control.new()
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(x)
	_bao = K.nhan("", 13, K.MO)
	_bao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	f.add_child(_bao)
	_luu = _goi_y("F", "Lưu thay đổi", _bam_luu)
	_luu.chinh = true
	_luu.tat = true
	f.add_child(_luu)
	CaiDat.doi.connect(_khi_doi)
	mo(0)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.16)


func _cach(c: float) -> Control:
	var x: Control = Control.new()
	x.custom_minimum_size.y = c
	return x


func _goi_y(phim: String, chu: String, khi: Callable) -> Control:
	var g: Control = _GoiY.new(phim, chu)
	g.bam.connect(khi)
	return g


func mo(i: int) -> void:
	i = posmod(i, THE.size())
	if i == the:
		return
	the = i
	for j in _nut.size():
		_nut[j].dang = j == i
		_nut[j].queue_redraw()
	if _ds != null:
		_ds.queue_free()
	_ds = VBoxContainer.new()
	_ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ds.add_theme_constant_override("separation", 1)
	_cuon.add_child(_ds)
	_cuon.scroll_vertical = 0
	var dau: Control
	for m in CaiDat.MUC[THE[i][0]]:
		if m.has("nhom"):
			if _ds.get_child_count() > 0:
				_ds.add_child(_cach(16))
			var l: Label = K.nhan(m["nhom"], 13, Color(K.DEN, 0.9), 700)
			l.custom_minimum_size.y = 28
			_ds.add_child(l)
		elif m.has("chu"):
			_ds.add_child(_cach(14))
			var t: Label = K.nhan(m["chu"], 14, K.NHAT)
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_ds.add_child(t)
		else:
			var h: Control = Hang.new(m)
			h.nhin.connect(_giai_thich)
			_ds.add_child(h)
			if dau == null:
				dau = h
	_md.visible = THE[i][0] != "dieu_khien"
	if dau != null:
		dau.grab_focus()
	_ds.modulate.a = 0.0
	create_tween().tween_property(_ds, "modulate:a", 1.0, 0.14)


func _giai_thich(m: Dictionary) -> void:
	_ten.text = m["ten"]
	_mt.text = m.get("mt", "")
	_muc_nang = m.get("nang", -1)
	_nang.queue_redraw()


func _ve_nang() -> void:
	if _muc_nang < 0:
		return
	var t: String = ["Không ảnh hưởng tốc độ", "Ảnh hưởng tốc độ: ít", "Ảnh hưởng tốc độ: vừa", "Ảnh hưởng tốc độ: nhiều"][_muc_nang]
	for i in 3:
		_nang.draw_rect(Rect2(i * 26, 8, 22, 3), Color([K.CHU, Color(0.55, 0.78, 0.50), K.DEN, K.DO][_muc_nang], 0.95) if i < _muc_nang else Color(K.CHU, 0.14))
	_nang.draw_string(K.chu(500), Vector2(0, 34), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, K.MO)


func _process(_d: float) -> void:
	_fps.text = "%d khung hình/giây" % int(Engine.get_frames_per_second()) if THE[the][0] == "do_hoa" else ""


func _khi_doi(_k: String) -> void:
	var c: bool = CaiDat.co_doi()
	_luu.tat = not c
	_luu.queue_redraw()
	_bao.text = "Có thay đổi chưa lưu" if c else ("Đã lưu" if _vua_luu else "")
	_bao.add_theme_color_override("font_color", K.DEN if c else K.MO)
	_vua_luu = false


func _tra_tieu_diem() -> Callable:
	var giu: Control = get_viewport().gui_get_focus_owner()
	return func() -> void:
		if is_instance_valid(giu): giu.grab_focus()


## Lưu rồi làm tiếp việc `sau`. Có đổi chế độ màn hình thì hỏi lại, phòng khi màn hình không hiện được.
func _bam_luu(sau: Callable = Callable()) -> void:
	if not CaiDat.co_doi():
		return
	var cu: int = CaiDat.da_luu["man_hinh"]
	var hoi: bool = CaiDat.khac("man_hinh") and not CaiDat._nhung()
	var ve: Callable = sau if sau.is_valid() else _tra_tieu_diem()
	K.keu(self, "chon")
	_vua_luu = true
	CaiDat.luu()
	if not hoi:
		if sau.is_valid():
			sau.call()
		return
	HoiLai.hoi(self, "Giữ chế độ màn hình này?", "Nếu hình hiện bình thường, hãy giữ lại.", "Giữ lại", "Quay về cũ", ve, func() -> void:
		CaiDat.gt["man_hinh"] = cu
		CaiDat.doi.emit("man_hinh")
		CaiDat.luu()
		ve.call(), false, 10.0)


func _dat_lai() -> void:
	var ve: Callable = _tra_tieu_diem()
	HoiLai.hoi(self, "Đặt lại thẻ %s?" % THE[the][1], "Mọi mục trong thẻ này trở về giá trị ban đầu. Bấm Lưu thay đổi để giữ.", "Đặt lại", "Không", func() -> void:
		CaiDat.mac_dinh(THE[the][0])
		ve.call(), ve)


func dong() -> void:
	if CaiDat.co_doi():
		HoiLai.hoi(self, "Lưu thay đổi?", "Bạn đã chỉnh một số mục nhưng chưa lưu.", "Lưu", "Ở lại", _bam_luu.bind(_thoat), _tra_tieu_diem(), false, 0.0, ["Không lưu", func() -> void:
			CaiDat.bo()
			_thoat()])
	else:
		_thoat()


func _thoat() -> void:
	K.keu(self, "lui")
	dong_lai.emit()
	queue_free()


func _unhandled_input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		dong()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_R and _md.visible:
			_dat_lai()
		elif ev.physical_keycode == KEY_F:
			_bam_luu()
		elif ev.physical_keycode == KEY_Q or ev.physical_keycode == KEY_PAGEUP:
			mo(the - 1)
		elif ev.physical_keycode == KEY_E or ev.physical_keycode == KEY_PAGEDOWN:
			mo(the + 1)
		else:
			return
		get_viewport().set_input_as_handled()


class _The extends Control:
	signal bam
	const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
	var chu: String
	var dang: bool = false
	var _t: float = 0.0
	var _tro: bool = false
	func _init(t: String = "") -> void:
		chu = t
		custom_minimum_size.y = 42
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void: _tro = true)
		mouse_exited.connect(func() -> void: _tro = false)
	func _process(dt: float) -> void:
		var c: float = _t
		_t = lerpf(_t, 1.0 if dang else (0.45 if _tro else 0.0), 1.0 - exp(-16.0 * dt))
		if absf(c - _t) > 0.0005: queue_redraw()
	func _draw() -> void:
		var f: Font = K.chu(600)
		if dang: draw_rect(Rect2(Vector2.ZERO, size), Color(K.CHU, 0.07 * _t))
		draw_rect(Rect2(0, 0, 3, size.y), Color(K.DEN, _t if dang else 0.0))
		draw_string(f, Vector2(16, size.y * 0.5 + (f.get_ascent(17) - f.get_descent(17)) * 0.5), chu, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, K.MO.lerp(K.CHU, _t))
	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			accept_event()
			K.keu(self, "chon")
			bam.emit()


class _GoiY extends Control:
	signal bam
	const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
	var phim: String
	var chu: String
	var chinh: bool = false          ## nút chính: có khung, sáng lên khi bấm được
	var tat: bool = false
	var _tro: bool = false
	func _init(p: String = "", t: String = "") -> void:
		phim = p
		chu = t
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void:
			_tro = true
			queue_redraw())
		mouse_exited.connect(func() -> void:
			_tro = false
			queue_redraw())
	func _ready() -> void:
		custom_minimum_size = Vector2((28.0 if chinh else 0.0) + _w() + 10.0 + K.chu(500).get_string_size(chu, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, 36 if chinh else 30)
	func _w() -> float:
		return maxf(26.0, K.chu(600).get_string_size(phim, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0)
	func _draw() -> void:
		if chinh:
			var c: Color = Color(K.CHU, 0.34) if tat else K.NEN
			draw_style_box(K.hop(Color(K.CHU, 0.05) if tat else (K.DEN.lightened(0.18) if _tro else K.DEN), 4), Rect2(Vector2.ZERO, size))
			draw_style_box(K.hop(Color(c, 0.0), 4, Color(c, c.a * 0.55)), Rect2(14, 7, _w(), 22))
			draw_string(K.chu(700), Vector2(14, 22.5), phim, HORIZONTAL_ALIGNMENT_CENTER, _w(), 12, c)
			draw_string(K.chu(700), Vector2(_w() + 24.0, 23), chu, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, c)
			return
		draw_style_box(K.hop(Color(K.CHU, 0.16 if _tro else 0.07), 4, Color(K.CHU, 0.30)), Rect2(0, 3, _w(), 24))
		draw_string(K.chu(600), Vector2(0, 19.5), phim, HORIZONTAL_ALIGNMENT_CENTER, _w(), 12, K.CHU)
		draw_string(K.chu(500), Vector2(_w() + 10.0, 20), chu, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, K.CHU if _tro else K.MO)
	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed and not tat:
			accept_event()
			bam.emit()
