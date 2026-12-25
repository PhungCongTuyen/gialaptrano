extends Control
## Hộp hỏi lại: tiêu đề, một câu giải thích, hai nút. dem > 0: đếm ngược rồi tự chọn "không".

const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
const Nut: GDScript = preload("res://scripts/giao_dien/nut.gd")
var _khong: Callable
var _dem: float = 0.0
var _l: Label
var _cau: String


static func hoi(cha: Control, td: String, cau: String, co: String, khong: String, khi_co: Callable, khi_khong: Callable = Callable(), nguy: bool = false, dem: float = 0.0) -> Control:
	var h: Control = (load("res://scripts/giao_dien/hop_thoai.gd") as GDScript).new()
	cha.add_child(h)
	h._dung(td, cau, co, khong, khi_co, khi_khong, nguy, dem)
	return h


func _dung(td: String, cau: String, co: String, khong: String, khi_co: Callable, khi_khong: Callable, nguy: bool, dem: float) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_khong = khi_khong
	_dem = dem
	_cau = cau
	var m: ColorRect = ColorRect.new()
	m.color = Color(K.NEN, 0.72)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(m)
	var g: CenterContainer = CenterContainer.new()
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(g)
	var p: PanelContainer = PanelContainer.new()
	var s: StyleBoxFlat = K.hop(Color(0.085, 0.09, 0.10, 0.98), 6, K.VACH)
	s.set_content_margin_all(30)
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size.x = 460
	g.add_child(p)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	v.add_child(K.nhan(td, 22, K.CHU, 700))
	_l = K.nhan(cau, 15, K.MO)
	_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_l)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var d: Control = Control.new()
	d.custom_minimum_size.y = 8
	v.add_child(d)
	v.add_child(h)
	var b1: Control = Nut.tao(khong, dong, 15)
	var b2: Control = Nut.tao(co, func() -> void:
		queue_free()
		khi_co.call(), 15)
	b2.nguy = nguy
	for b in [b1, b2]:
		b.giua = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 42
		h.add_child(b)
	b1.focus_neighbor_right = b1.get_path_to(b2)
	b2.focus_neighbor_left = b2.get_path_to(b1)
	for b in [b1, b2]:
		b.focus_neighbor_top = NodePath(".")
		b.focus_neighbor_bottom = NodePath(".")
	(b1 if dem <= 0.0 else b2).grab_focus()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.14)


func dong() -> void:
	queue_free()
	if _khong.is_valid():
		_khong.call()


func _process(dt: float) -> void:
	if _dem > 0.0:
		_dem -= dt
		_l.text = _cau + " Tự quay lại sau %d giây." % ceili(_dem)
		if _dem <= 0.0:
			dong()


func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		K.keu(self, "lui")
		dong()
