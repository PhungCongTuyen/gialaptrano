extends PanelContainer
## Bảng TÙY CHỌN: hiển thị (chế độ, tỉ lệ, độ phân giải, VSync, FPS), ngôn ngữ, chuột, âm lượng.
## Dùng ở màn hình chính và menu tạm dừng. Thay đổi áp dụng ngay và được lưu khi đóng.

signal closed

const UI = preload("res://scripts/ui_style.gd")
const COT_RONG: float = 500.0

var _title: Label
var _rows: Dictionary = {}
var _heads: Dictionary = {}
var _lang: OptionButton
var _mode: OptionButton
var _aspect: OptionButton
var _res: OptionButton
var _fps: OptionButton
var _vsync: CheckButton
var _note: Label
var _res_note: Label
var _back: Button
var _ds_res: Array = []
var _ds_aspect: Array = []
var _dang_dung: bool = false     # chặn tín hiệu khi đang nạp lại danh sách


func _ready() -> void:
	add_theme_stylebox_override("panel", UI.panel_box())
	var vb: VBoxContainer = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 16)
	add_child(vb)
	_title = UI.label("", 34, UI.ACCENT)
	vb.add_child(_title)
	var cols: HBoxContainer = HBoxContainer.new()
	cols.add_theme_constant_override("separation", 40)
	vb.add_child(cols)

	# ---- cột trái: hiển thị
	var a: VBoxContainer = _cot(cols, "display")
	_mode = _dropdown(_row(a, "win_mode"))
	_mode.item_selected.connect(func(i: int):
		if _dang_dung: return
		Settings.che_do_man_hinh = i
		_doi_hien_thi())
	_aspect = _dropdown(_row(a, "aspect"))
	_aspect.item_selected.connect(func(i: int):
		if _dang_dung: return
		Settings.ty_le = _ds_aspect[i]
		_doi_hien_thi())
	_res = _dropdown(_row(a, "resolution"))
	_res.item_selected.connect(func(i: int):
		if _dang_dung: return
		Settings.do_phan_giai = _ds_res[i]
		_doi_hien_thi())
	_vsync = CheckButton.new()
	_vsync.button_pressed = Settings.vsync
	_vsync.toggled.connect(func(on: bool):
		Settings.vsync = on
		_doi_hien_thi())
	_row(a, "vsync").add_child(_vsync)
	_fps = _dropdown(_row(a, "fps_cap"))
	_fps.item_selected.connect(func(i: int):
		if _dang_dung: return
		Settings.gioi_han_fps = Settings.FPS_CHON[i]
		_doi_hien_thi())
	_res_note = UI.label("", 15, UI.DIM)
	_res_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_res_note.custom_minimum_size = Vector2(COT_RONG, 0)
	a.add_child(_res_note)

	# ---- cột phải: ngôn ngữ, chuột, âm thanh
	var b: VBoxContainer = _cot(cols, "audio")
	_lang = _dropdown(_row(b, "language"))
	_lang.add_item("Tiếng Việt")
	_lang.add_item("English")
	_lang.selected = Settings.LANGS.find(Settings.lang)
	_lang.item_selected.connect(func(i: int):
		Settings.lang = Settings.LANGS[i]
		Settings.apply())
	_note = UI.label("", 15, UI.DIM)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(COT_RONG, 0)
	b.add_child(_note)
	_slider(b, "sens", 0.2, 3.0, 0.05, Settings.mouse_sens, func(v: float): Settings.mouse_sens = v, "x%.2f")
	_slider(b, "vol_master", 0.0, 1.0, 0.01, Settings.vol_master, func(v: float): Settings.vol_master = v; Settings.apply(), "%d%%")
	_slider(b, "vol_voice", 0.0, 1.0, 0.01, Settings.vol_voice, func(v: float): Settings.vol_voice = v; Settings.apply(), "%d%%")
	_slider(b, "vol_sfx", 0.0, 1.0, 0.01, Settings.vol_sfx, func(v: float): Settings.vol_sfx = v; Settings.apply(), "%d%%")

	_back = UI.menu_button("", 26)
	_back.pressed.connect(close)
	vb.add_child(_back)
	Settings.changed.connect(_refresh)
	_refresh()
	_mode.grab_focus()
	get_viewport().size_changed.connect(_canh_giua)
	_canh_giua.call_deferred()


## Luôn nằm giữa khung nhìn, ở mọi tỉ lệ màn hình.
func _canh_giua() -> void:
	if not is_inside_tree():
		return
	reset_size()
	var vr: Vector2 = get_viewport().get_visible_rect().size
	var p: Node = get_parent()
	if p is Control:
		vr = (p as Control).size
	position = ((vr - size) * 0.5).round()


func _cot(parent: Control, head: String) -> VBoxContainer:
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(COT_RONG, 0)
	var h: Label = UI.label("", 18, UI.ACCENT)
	v.add_child(h)
	_heads[head] = h
	parent.add_child(v)
	return v


func _row(parent: Control, key: String) -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var l: Label = UI.label("", 20)
	l.custom_minimum_size = Vector2(200, 0)
	h.add_child(l)
	parent.add_child(h)
	_rows[key] = l
	return h


func _dropdown(row: HBoxContainer) -> OptionButton:
	var o: OptionButton = OptionButton.new()
	o.add_theme_font_size_override("font_size", 19)
	o.custom_minimum_size = Vector2(280, 38)
	o.fit_to_longest_item = false
	o.get_popup().add_theme_font_size_override("font_size", 19)
	row.add_child(o)
	return o


func _slider(parent: Control, key: String, lo: float, hi: float, step: float, val: float, cb: Callable, fmt: String) -> void:
	var h: HBoxContainer = _row(parent, key)
	var s: HSlider = HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = val
	s.custom_minimum_size = Vector2(200, 28)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(s)
	var v: Label = UI.label("", 19, UI.ACCENT)
	v.custom_minimum_size = Vector2(66, 0)
	h.add_child(v)
	var show: Callable = func(x: float) -> void:
		v.text = (fmt % (x * 100.0)) if fmt == "%d%%" else (fmt % x)
	show.call(val)
	s.value_changed.connect(func(x: float):
		cb.call(x)
		show.call(x))


func _doi_hien_thi() -> void:
	Settings.ap_dung_hien_thi()
	_nap_hien_thi()
	_canh_giua.call_deferred()


## Nạp lại các danh sách hiển thị theo chế độ / tỉ lệ / ngôn ngữ hiện tại.
func _nap_hien_thi() -> void:
	_dang_dung = true
	_mode.clear()
	for i in 3:
		_mode.add_item(Settings.t("mode_%d" % i))
	_mode.selected = Settings.che_do_man_hinh

	var scr: Vector2i = Settings.kich_thuoc_man_hinh()
	var tl_mh: String = Settings.ty_le_gan_nhat(scr)
	_aspect.clear()
	_ds_aspect = ["auto"] + Settings.TY_LE.keys()
	for k in _ds_aspect:
		if k == "auto":
			_aspect.add_item(Settings.t("aspect_auto") % tl_mh)
		else:
			_aspect.add_item(k + ("  •" if k == tl_mh else ""))
	_aspect.selected = maxi(0, _ds_aspect.find(Settings.ty_le))

	_res.clear()
	_ds_res = Settings.ds_phan_giai()
	var cur: Vector2i = Settings.phan_giai_hieu_luc()
	for v in _ds_res:
		var txt: String = "%d × %d" % [v.x, v.y]
		if v == scr:
			txt += "  (" + Settings.t("native") + ")"
		_res.add_item(txt)
	_res.selected = maxi(0, _ds_res.find(cur))

	_fps.clear()
	for f in Settings.FPS_CHON:
		_fps.add_item(Settings.t("fps_none") if f == 0 else "%d FPS" % f)
	_fps.selected = maxi(0, Settings.FPS_CHON.find(Settings.gioi_han_fps))
	_vsync.set_pressed_no_signal(Settings.vsync)

	var ghi: Array = []
	if Settings.che_do_man_hinh != 0:
		ghi.append(Settings.t("res_note_full"))
		if Settings.ty_le_hieu_luc() != tl_mh:
			ghi.append(Settings.t("res_note_bars"))
	_res_note.text = "\n".join(ghi)
	_dang_dung = false


func _refresh() -> void:
	if not is_instance_valid(_title):
		return
	_lang.selected = Settings.LANGS.find(Settings.lang)
	_title.text = Settings.t("opt_title")
	for k in _rows.keys():
		(_rows[k] as Label).text = Settings.t(k)
	for k in _heads.keys():
		(_heads[k] as Label).text = Settings.t(k)
	_note.text = Settings.t("lang_note")
	_back.text = "← " + Settings.t("back")
	_nap_hien_thi()


func close() -> void:
	Settings.save_settings()
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
