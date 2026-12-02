extends CanvasLayer
## Menu tạm dừng (ESC): phủ kín màn hình (cảnh phía sau làm mờ + tối), các mục xếp dọc ở giữa.
## Dừng cả cây cảnh (get_tree().paused) nên thời gian trong game đứng yên. Không đọc giọng máy, mở tức thì.
## Trang: chính / lưu / tải / xác nhận. Tùy chọn do main mở (bảng tùy chọn chung).

signal tiep_tuc
signal luu(slot: int)
signal tai(slot: int)
signal tuy_chon
signal ve_menu
signal thoat

const UI = preload("res://scripts/ui_style.gd")

var nen: ColorRect
var khung: VBoxContainer
var tieu_de: Label
var dong_phu: Label
var ds: VBoxContainer
var goi_y: Label
var trang: String = ""
var co_the_luu: bool = true
var dang_mo: bool = false


func _ready() -> void:
	layer = 28
	process_mode = Node.PROCESS_MODE_ALWAYS
	nen = UI.backdrop(0.6)
	add_child(nen)
	var giua: CenterContainer = CenterContainer.new()
	giua.set_anchors_preset(Control.PRESET_FULL_RECT)
	giua.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nen.add_child(giua)
	khung = VBoxContainer.new()
	khung.alignment = BoxContainer.ALIGNMENT_CENTER
	khung.add_theme_constant_override("separation", 6)
	giua.add_child(khung)
	tieu_de = UI.label("", 52, Color(1, 0.96, 0.88))
	tieu_de.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tieu_de.add_theme_constant_override("outline_size", 0)
	khung.add_child(tieu_de)
	var gach: ColorRect = ColorRect.new()
	gach.color = Color(UI.ACCENT, 0.8)
	gach.custom_minimum_size = Vector2(64, 2)
	gach.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	khung.add_child(gach)
	dong_phu = UI.label("", 18, UI.DIM)
	dong_phu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	khung.add_child(dong_phu)
	var cach: Control = Control.new()
	cach.custom_minimum_size = Vector2(0, 26)
	khung.add_child(cach)
	ds = VBoxContainer.new()
	ds.alignment = BoxContainer.ALIGNMENT_CENTER
	ds.add_theme_constant_override("separation", 2)
	khung.add_child(ds)
	goi_y = UI.label("", 15, Color(UI.DIM, 0.75))
	goi_y.anchor_left = 0.5
	goi_y.anchor_right = 0.5
	goi_y.anchor_top = 1.0
	goi_y.anchor_bottom = 1.0
	goi_y.offset_top = -48
	goi_y.grow_horizontal = Control.GROW_DIRECTION_BOTH
	goi_y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nen.add_child(goi_y)
	_lam_nong()


## Vẽ thử một khung hình gần như trong suốt để biên dịch sẵn shader làm mờ (lần bấm ESC đầu không bị khựng).
func _lam_nong() -> void:
	visible = true
	nen.modulate.a = 0.004
	_trang_chinh()
	await get_tree().process_frame
	await get_tree().process_frame
	if not dang_mo:
		visible = false


## Mở menu (cho_luu = false khi đang ở đoạn cắt cảnh: không lưu được).
func mo(cho_luu: bool) -> void:
	co_the_luu = cho_luu
	dang_mo = true
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	nen.modulate.a = 0.0
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(nen, "modulate:a", 1.0, 0.16)
	_trang_chinh()


func dong() -> void:
	dang_mo = false
	visible = false
	get_tree().paused = false


## Ẩn tạm (khi mở bảng tùy chọn) mà vẫn giữ trạng thái dừng.
func an_tam() -> void:
	visible = false


func hien_lai() -> void:
	visible = true
	_trang_chinh()


func _xoa() -> void:
	for c in ds.get_children():
		ds.remove_child(c)
		c.queue_free()


func _nut(text: String, cb: Callable, tat: bool = false, co: int = 30) -> Button:
	var b: Button = UI.center_button(text, co)
	b.disabled = tat
	b.pressed.connect(cb)
	ds.add_child(b)
	return b


func _focus_dau() -> void:
	for c in ds.get_children():
		var ctl: Control = c as Control
		if ctl != null and ctl.focus_mode != Control.FOCUS_NONE and not (ctl is BaseButton and (ctl as BaseButton).disabled):
			ctl.grab_focus()
			return


func _trang_chinh() -> void:
	trang = "chinh"
	_xoa()
	var g = GameState
	tieu_de.text = Settings.t("paused")
	dong_phu.text = "%s  ·  %s  ·  %s" % [Settings.t("day") % g.day, g.clock_str(), g.ngay_duong()]
	_nut(Settings.t("resume"), _tiep)
	_nut(Settings.t("save"), _trang_luu, not co_the_luu)
	_nut(Settings.t("load"), _trang_tai)
	_nut(Settings.t("options"), func(): tuy_chon.emit())
	_nut(Settings.t("to_title"), _xac_nhan.bind("to_title", _ve_menu))
	_nut(Settings.t("quit_game"), _xac_nhan.bind("quit_game", _thoat))
	goi_y.text = Settings.t("hint_menu")
	if not co_the_luu:
		goi_y.text = Settings.t("no_save_cutscene") + "     " + Settings.t("hint_menu")
	_focus_dau()


func _trang_slot(luu_game: bool) -> void:
	trang = "luu" if luu_game else "tai"
	_xoa()
	tieu_de.text = Settings.t("save_title" if luu_game else "load_title")
	dong_phu.text = Settings.t("save_body" if luu_game else "load_body")
	for i in range(1, GameState.SAVE_SLOTS + 1):
		var m: Dictionary = GameState.slot_info(i)
		var c: Button = UI.slot_card(i, m, Settings.t("empty"))
		c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if luu_game:
			c.pressed.connect(func():
				luu.emit(i)
				_trang_slot(true))
		elif m.is_empty():
			c.disabled = true
		else:
			c.pressed.connect(_tai.bind(i))
		ds.add_child(c)
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	ds.add_child(gap)
	_nut("← " + Settings.t("back"), _trang_chinh, false, 24)
	goi_y.text = Settings.t("hint_menu")
	_focus_dau()


func _tiep() -> void:
	dong()
	tiep_tuc.emit()


func _ve_menu() -> void:
	dong()
	ve_menu.emit()


func _thoat() -> void:
	thoat.emit()


func _tai(i: int) -> void:
	dong()
	tai.emit(i)


func _trang_luu() -> void:
	_trang_slot(true)


func _trang_tai() -> void:
	_trang_slot(false)


func _xac_nhan(khoa: String, cb: Callable) -> void:
	trang = "xac_nhan"
	_xoa()
	tieu_de.text = Settings.t(khoa)
	dong_phu.text = Settings.t("confirm_leave")
	_nut(Settings.t("no"), _trang_chinh)
	_nut(Settings.t("yes"), cb)
	_focus_dau()


func _unhandled_input(event: InputEvent) -> void:
	if not dang_mo or not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if trang == "chinh":
			_tiep()
		else:
			_trang_chinh()
