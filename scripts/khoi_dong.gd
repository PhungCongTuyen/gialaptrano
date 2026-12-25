extends Node
## Cảnh chính: tải bản đồ -> màn hình chính (khu phố lúc chạng vạng làm nền) -> vào chơi -> tạm dừng.
## Bản đồ chỉ dựng một lần, nên bấm chơi là vào ngay.

const K: GDScript = preload("res://scripts/giao_dien/kieu.gd")
const Nut: GDScript = preload("res://scripts/giao_dien/nut.gd")
const TuyChon: GDScript = preload("res://scripts/giao_dien/tuy_chon.gd")
const HoiLai: GDScript = preload("res://scripts/giao_dien/hop_thoai.gd")
const LUU: String = "user://luu.json"
## các cảnh quay nền: [từ, tới, nhìn từ, nhìn tới] trong 16 giây
const CANH: Array = [
	[Vector3(-25.0, 1.75, -14.6), Vector3(-24.0, 1.75, -15.6), Vector3(-9.0, 4.3, -24.0), Vector3(-7.0, 4.6, -24.0)],
	[Vector3(21.6, 2.2, 17.4), Vector3(20.6, 2.0, 18.2), Vector3(8.0, 4.4, 26.0), Vector3(5.0, 4.2, 26.0)],
	[Vector3(-25.6, 2.0, 10.0), Vector3(-25.6, 1.9, 7.6), Vector3(-30.5, 4.2, -6.0), Vector3(-30.0, 3.8, -9.0)],
	[Vector3(-19.6, 1.35, -14.8), Vector3(-20.4, 1.35, -15.2), Vector3(-20.6, 1.5, -10.8), Vector3(-19.4, 1.7, -10.8)],
]
enum {TAI, CHINH, CHOI, DUNG}
var bd: Node3D
var trang: int = TAI
var _ui: CanvasLayer
var _man: Control               ## lớp đang hiện (màn hình chính / tạm dừng)
var _den: ColorRect             ## màn đen chuyển cảnh
var _cam: Camera3D
var _ic: int = 0
var _tc: float = 0.0
var _thanh: float = 0.0
var _tien: float = 0.0
var _tai: Control
var _cho: Array = []
var _giu: Array = []
var _fps: Label
var _nen: AudioStreamPlayer
var _den_nen: ColorRect         ## màn đen riêng của nền phố, nằm dưới menu nên chữ không bị che khi đổi góc máy
var _da_cat: bool = false       ## vừa đổi góc máy: nền đang sáng dần lên


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = true
	CaiDat.cho_doi_cua_so = true
	CaiDat.ap_tat_ca()
	RenderingServer.set_default_clear_color(K.NEN)
	var ln: CanvasLayer = CanvasLayer.new()
	ln.layer = 5
	add_child(ln)
	_den_nen = ColorRect.new()
	_den_nen.color = K.NEN
	_den_nen.modulate.a = 0.0
	_den_nen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_den_nen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ln.add_child(_den_nen)
	_ui = CanvasLayer.new()
	_ui.layer = 10
	add_child(_ui)
	_den = ColorRect.new()
	_den.color = K.NEN
	_den.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_den.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_den)
	_tai = Control.new()
	_tai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tai.mouse_filter = Control.MOUSE_FILTER_IGNORE        # không được chặn chuột của menu bên dưới
	_tai.draw.connect(_ve_tai)
	_ui.add_child(_tai)
	_fps = K.nhan("", 14, K.CHU, 700)
	_fps.anchor_left = 1.0
	_fps.anchor_right = 1.0
	_fps.offset_left = -20.0
	_fps.offset_right = -20.0
	_fps.offset_top = 14.0
	_fps.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_fps.add_theme_constant_override("outline_size", 5)
	_fps.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	var tr: CanvasLayer = CanvasLayer.new()
	tr.layer = 20
	add_child(tr)
	tr.add_child(_fps)
	_nen = AudioStreamPlayer.new()
	_nen.bus = "MoiTruong"
	var s: AudioStreamWAV = load("res://sfx/nen_pho_dem.wav")
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	_nen.stream = s
	_nen.volume_db = -60.0
	add_child(_nen)
	_bat_dau_tai()


# ---------------------------------------------------------------- tải
func _bat_dau_tai() -> void:
	var ds: Dictionary = {"res://map/ban_do.glb": 6.0}
	var VD: GDScript = load("res://scripts/vat_lieu_do.gd")
	for f in ["res://map/do_vat.json", "res://map/cua_so.json"]:
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
		if j is Dictionary:
			for d in j["do_vat"]:
				ds["res://models/do/%s.glb" % (VD.BIEN[d[0]][0] if VD.BIEN.has(d[0]) else d[0])] = 1.0
		else:
			for d in j:
				for c in d["canh"]:
					ds["res://models/do/%s.glb" % c["m"]] = 0.3
	var VL: GDScript = load("res://scripts/vat_lieu.gd")
	for k in VL.CT:
		for a in [VL.CT[k][0], VL.CT[k][2]]:
			if a != "":
				for d in ["mau", "nor", "arm"]:
					ds["res://textures/ph/%s_%s.jpg" % [a, d]] = 0.5
	for k in ds:
		if ResourceLoader.exists(k) and ResourceLoader.load_threaded_request(k, "", true) == OK:
			_cho.append([k, ds[k], false])


func _theo_tai() -> void:
	var tong: float = 0.0
	var xong: float = 0.0
	var con: int = 0
	for c in _cho:
		tong += c[1]
		if c[2]:
			xong += c[1]
			continue
		var p: Array = []
		var t: int = ResourceLoader.load_threaded_get_status(c[0], p)
		if t == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			con += 1
			xong += c[1] * float(p[0])
		else:
			c[2] = true
			xong += c[1]
			if t == ResourceLoader.THREAD_LOAD_LOADED:
				_giu.append(ResourceLoader.load_threaded_get(c[0]))
	_tien = 0.92 * xong / maxf(tong, 0.01)
	if con == 0:
		_cho.clear()
		_dung_pho()


func _dung_pho() -> void:
	_tien = 0.95
	for i in 12:
		await get_tree().process_frame
	bd = (load("res://scenes/ban_do.tscn") as PackedScene).instantiate()
	bd.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(bd)
	move_child(bd, 0)
	CaiDat.gan(bd)
	_cam = Camera3D.new()
	_cam.fov = 50.0
	_cam.near = 0.05
	_cam.far = 400.0
	_cam.attributes = bd.nguoi.cam.attributes
	add_child(_cam)
	_vao_che_do_nen()
	_tien = 1.0
	# để máy dựng xong shader và ánh sáng phía sau màn đen
	for i in 45:
		await get_tree().process_frame
	_giu.clear()
	create_tween().tween_property(_tai, "modulate:a", 0.0, 0.5)
	_nen.play()
	_hien_chinh()
	_mo_den(1.4)


func _ve_tai() -> void:
	var s: Vector2 = _tai.size
	var f: Font = K.chu(800)
	_tai.draw_string(f, Vector2(72, s.y - 118), "60 NGÀY", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, K.CHU)
	_tai.draw_string(K.chu(500), Vector2(72, s.y - 86), "Đang dựng khu phố", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, K.MO)
	_tai.draw_rect(Rect2(72, s.y - 62, s.x - 144, 2), K.VACH)
	_tai.draw_rect(Rect2(72, s.y - 62, (s.x - 144) * _thanh, 2), K.DEN)


func _process(dt: float) -> void:
	_fps.text = "%d" % int(Engine.get_frames_per_second()) if CaiDat.gt["hien_fps"] else ""
	if _tai.modulate.a > 0.0:
		_thanh = lerpf(_thanh, _tien, 1.0 - exp(-7.0 * dt))
		_tai.queue_redraw()
	if trang == TAI:
		if not _cho.is_empty():
			_theo_tai()
		return
	_nen.volume_db = lerpf(_nen.volume_db, -7.0 if trang == CHINH else (-14.0 if trang == CHOI else -22.0), 1.0 - exp(-1.6 * dt))
	if trang == CHINH:
		_tc += dt
		if _tc >= 16.8:
			_ic = (_ic + 1) % CANH.size()
			_tc = 0.0
			_da_cat = true
		var toi: float = maxf(smoothstep(16.0, 16.7, _tc), 1.0 - smoothstep(0.1, 1.1, _tc) if _da_cat else 0.0)
		_den_nen.modulate.a = toi
		var c: Array = CANH[_ic]
		var u: float = clampf(_tc / 16.8, 0.0, 1.0)
		_cam.global_position = c[0].lerp(c[1], u)
		_cam.look_at(c[2].lerp(c[3], u))
		bd.nguoi.global_position = Vector3(_cam.global_position.x, 0.1, _cam.global_position.z)


# ---------------------------------------------------------------- chuyển cảnh
func _mo_den(t: float) -> void:
	var w: Tween = create_tween()
	w.tween_property(_den, "modulate:a", 0.0, t).set_trans(Tween.TRANS_SINE)


func _tat_den(t: float) -> void:
	var w: Tween = create_tween()
	w.tween_property(_den, "modulate:a", 1.0, t).set_trans(Tween.TRANS_SINE)
	await w.finished


func _dieu_khien(b: bool) -> void:
	bd.nguoi.set_physics_process(b)
	bd.nguoi.set_process_unhandled_input(b)
	bd.set_process_unhandled_input(b)
	bd.nhan.visible = b
	bd.so_do.visible = false


func _vao_che_do_nen() -> void:
	trang = CHINH
	_dieu_khien(false)
	bd.dat_gio(18.05)
	_ic = 0
	_tc = 0.0
	_da_cat = false
	_den_nen.modulate.a = 0.0
	_cam.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _bo_man() -> void:
	if _man != null:
		_man.queue_free()
		_man = null


# ---------------------------------------------------------------- màn hình chính
func _hien_chinh() -> void:
	_bo_man()
	_man = Control.new()
	_man.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(_man)
	_ui.move_child(_man, 0)
	_man.add_child(_toi_trai(0.94))
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Cot"
	v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 72
	v.offset_right = 560
	v.offset_top = 96
	v.offset_bottom = -44
	v.add_theme_constant_override("separation", 0)
	_man.add_child(v)
	var t: Label = K.nhan("60 NGÀY", 84, K.CHU, 800)
	t.add_theme_constant_override("line_spacing", 0)
	v.add_child(t)
	v.add_child(K.nhan("Sau 60 ngày, cuộc sống sẽ ra sao là do bạn.", 17, K.MO))
	var d: Control = Control.new()
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(d)
	var co: bool = FileAccess.file_exists(LUU)
	var ds: Array = []
	if co:
		ds.append(Nut.tao("Tiếp tục", _tiep))
	ds.append(Nut.tao("Chơi mới", _choi_moi if not co else func() -> void:
		_hoi("Chơi mới từ đầu?", "Bản lưu hiện tại sẽ bị thay khi bạn lưu lần sau.", "Chơi mới", "Không", _choi_moi)))
	ds.append(Nut.tao("Tùy chọn", _mo_tuy_chon))
	ds.append(Nut.tao("Thoát game", func() -> void: _hoi("Thoát game?", "Hẹn gặp lại ở khu phố.", "Thoát", "Ở lại", func() -> void: get_tree().quit())))
	for n in ds:
		v.add_child(n)
	var g: Control = Control.new()
	g.custom_minimum_size.y = 26
	v.add_child(g)
	v.add_child(K.nhan("Bản dựng thử nghiệm", 12, K.NHAT))
	ds[0].grab_focus()


## Vệt tối từ mép trái để chữ luôn đọc được trên nền phố.
func _toi_trai(a: float) -> TextureRect:
	var g: Gradient = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.32, 0.74])
	g.colors = PackedColorArray([Color(K.NEN, a), Color(K.NEN, a * 0.80), Color(K.NEN, 0.0)])
	var t: GradientTexture2D = GradientTexture2D.new()
	t.gradient = g
	t.width = 512
	t.height = 4
	var r: TextureRect = TextureRect.new()
	r.texture = t
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _hoi(td: String, cau: String, co: String, khong: String, khi: Callable, nguy: bool = false) -> void:
	var giu: Control = get_viewport().gui_get_focus_owner()
	HoiLai.hoi(_man, td, cau, co, khong, khi, func() -> void:
		if is_instance_valid(giu): giu.grab_focus(), nguy)


func _mo_tuy_chon() -> void:
	var giu: Control = get_viewport().gui_get_focus_owner()
	var cot: Control = _man.get_node("Cot")
	cot.visible = false
	var n: Control = _mo_nen(0.86)
	_man.add_child(n)
	var o: Control = TuyChon.new()
	_man.add_child(o)
	o.dong_lai.connect(func() -> void:
		n.queue_free()
		cot.visible = true
		if is_instance_valid(giu): giu.grab_focus())


## Nền mờ: làm nhòe khung cảnh phía sau.
func _mo_nen(toi: float) -> ColorRect:
	var r: ColorRect = ColorRect.new()
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/nen_mo.gdshader")
	m.set_shader_parameter("mau", K.NEN)
	m.set_shader_parameter("toi", toi)
	r.material = m
	r.modulate.a = 1.0
	return r


# ---------------------------------------------------------------- vào chơi
func _choi_moi() -> void:
	await _vao(func() -> void:
		bd.dat_gio(7.0)
		bd.toi("Phòng trọ - giữa phòng"))


func _tiep() -> void:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(LUU))
	if not j is Dictionary or not j.has("p"):
		_choi_moi()
		return
	await _vao(func() -> void:
		bd.dat_gio(float(j["gio"]))
		bd.nguoi.global_position = Vector3(j["p"][0], j["p"][1], j["p"][2])
		bd.nguoi.velocity = Vector3.ZERO
		bd.nguoi.rotation.y = float(j["y"])
		bd.nguoi.cam.rotation.x = float(j["x"]))


func _vao(chuan_bi: Callable) -> void:
	trang = CHOI
	if _man != null:
		_man.process_mode = Node.PROCESS_MODE_DISABLED
	await _tat_den(0.5)
	_bo_man()
	_den_nen.modulate.a = 0.0
	chuan_bi.call()
	bd.nguoi.cam.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for i in 14:
		await get_tree().process_frame
	_dieu_khien(true)
	_mo_den(0.9)


func luu() -> void:
	var n: CharacterBody3D = bd.nguoi
	var p: Vector3 = n.global_position
	var f: FileAccess = FileAccess.open(LUU, FileAccess.WRITE)
	f.store_string(JSON.stringify({"p": [p.x, p.y, p.z], "y": n.rotation.y, "x": n.cam.rotation.x, "gio": bd.gio}))


# ---------------------------------------------------------------- tạm dừng
func _tam_dung() -> void:
	trang = DUNG
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	K.keu(self, "chon")
	_bo_man()
	_man = Control.new()
	_man.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.add_child(_man)
	_ui.move_child(_man, 0)
	_man.add_child(_mo_nen(0.62))
	_man.add_child(_toi_trai(0.55))
	var v: VBoxContainer = VBoxContainer.new()
	v.name = "Cot"
	v.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	v.offset_left = 72
	v.offset_right = 560
	v.offset_top = 96
	v.offset_bottom = -44
	v.add_theme_constant_override("separation", 0)
	_man.add_child(v)
	v.add_child(K.nhan("Tạm dừng", 44, K.CHU, 700))
	v.add_child(K.nhan("%s, %02d:%02d" % [bd.khu_tai(bd.nguoi.global_position)["ten"], int(bd.gio), int(fmod(bd.gio, 1.0) * 60.0)], 16, K.MO))
	var d: Control = Control.new()
	d.custom_minimum_size.y = 44
	v.add_child(d)
	var tb: Label = K.nhan("", 14, K.DEN, 600)
	var ds: Array = [
		Nut.tao("Tiếp tục", _choi_tiep),
		Nut.tao("Lưu game", func() -> void:
			luu()
			tb.text = "Đã lưu"
			tb.modulate.a = 1.0
			var w: Tween = tb.create_tween()
			w.tween_interval(1.4)
			w.tween_property(tb, "modulate:a", 0.0, 0.5)),
		Nut.tao("Tùy chọn", _mo_tuy_chon),
		Nut.tao("Về màn hình chính", func() -> void: _hoi("Về màn hình chính?", "Game sẽ tự lưu chỗ bạn đang đứng.", "Lưu và về", "Ở lại", _ve_chinh)),
		Nut.tao("Thoát game", func() -> void: _hoi("Thoát game?", "Game sẽ tự lưu chỗ bạn đang đứng.", "Lưu và thoát", "Ở lại", func() -> void:
			luu()
			get_tree().quit())),
	]
	for n in ds:
		v.add_child(n)
	v.add_child(tb)
	ds[0].grab_focus()
	_man.modulate.a = 0.0
	_man.create_tween().tween_property(_man, "modulate:a", 1.0, 0.15)


func _choi_tiep() -> void:
	_bo_man()
	get_tree().paused = false
	trang = CHOI
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _ve_chinh() -> void:
	luu()
	_man.process_mode = Node.PROCESS_MODE_DISABLED
	await _tat_den(0.5)
	get_tree().paused = false
	_vao_che_do_nen()
	for i in 14:
		await get_tree().process_frame
	_hien_chinh()
	_mo_den(1.0)


func _unhandled_input(ev: InputEvent) -> void:
	if not ev.is_action_pressed("ui_cancel"):
		return
	if trang == CHOI and _den.modulate.a < 0.5:
		get_viewport().set_input_as_handled()
		_tam_dung()
	elif trang == DUNG:
		get_viewport().set_input_as_handled()
		K.keu(self, "lui")
		_choi_tiep()


func _notification(n: int) -> void:
	# chuyển sang ứng dụng khác thì tự tạm dừng
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT and trang == CHOI and is_inside_tree() and not Engine.is_embedded_in_editor() and _den.modulate.a < 0.05:
		_tam_dung()
