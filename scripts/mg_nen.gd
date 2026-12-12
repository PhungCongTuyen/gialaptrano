extends Control
## Nền chung cho minigame việc làm ở quán (2D, phủ kín màn hình). Vẽ trong khung thiết kế 1280x720, co giãn
## giữ tỉ lệ, căn giữa màn hình. Có thanh tiêu đề (tên việc, tiến độ, giờ), dòng gợi ý phía dưới, chữ nổi
## phản hồi ("Nét!", "Lệch!") và tiếng bíp tổng hợp sẵn (không cần file âm thanh).
## Lớp con ghi đè: _bat_dau(), _cap_nhat(d), _ve(), _chuot(p, e), _phim(k).
## viec_tram_photo.gd đặt tieu_de / da_lam / tong trước khi add_child, nghe xong_mot và xin_dong.

signal xong_mot(kq: Dictionary)
signal xin_dong

const W: float = 1280.0
const H: float = 720.0
const NEN: Color = Color(0.075, 0.072, 0.07)
const CHU: Color = Color(0.94, 0.92, 0.87)
const MO: Color = Color(0.6, 0.58, 0.54)
const VANG: Color = Color(0.98, 0.78, 0.28)
const XANH: Color = Color(0.36, 0.85, 0.45)
const DO: Color = Color(0.95, 0.32, 0.27)

var tieu_de: String = ""
var da_lam: int = 0
var tong: int = 1
var don_vi: String = ""          # "hồ sơ", "banner", "tập"
var goi_y: String = ""           # dòng hướng dẫn dưới cùng
var nhan_dem: String = ""        # chữ trước số đếm trên góc ("Tờ", "Banner", "Đơn")
var hien_hd: bool = false        # đang hiện bảng hướng dẫn trước khi bắt đầu (game dừng)
var hd_dong: Array = []          # các dòng hướng dẫn
var phu_goc: String = ""         # dòng phụ cạnh số đếm (vd: "Hỏng 1 · −50.000đ")
var dem_hien: int = -1           # >= 0: số đang hiện trên góc (lúc xem kết quả món vừa xong)
var _s: float = 1.0
var _o: Vector2 = Vector2.ZERO
var _t: float = 0.0
var _noi: Array = []             # chữ nổi: {text, pos, mau, t, co}
var _bip_cache: Dictionary = {}
var _hop_cache: Dictionary = {}
var _tex: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bat_dau()


func _process(d: float) -> void:
	_t += d
	_s = minf(size.x / W, size.y / H)
	_o = (size - Vector2(W, H) * _s) / 2.0
	for n in _noi:
		n["t"] = float(n["t"]) + d
	_noi = _noi.filter(func(n): return float(n["t"]) < 1.15)
	if not hien_hd:
		_cap_nhat(d)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NEN)
	draw_set_transform(_o, 0.0, Vector2(_s, _s))
	_ve()
	# viền tối quanh khung làm việc (như đèn rọi giữa bàn)
	draw_texture_rect(tex("vignette"), Rect2(0, 64, W, H - 104), false, Color(1, 1, 1, 0.5))
	_ve_khung()
	if hien_hd:
		_ve_huong_dan()
	for n in _noi:
		var k: float = float(n["t"]) / 1.15
		var c: Color = n["mau"]
		c.a = 1.0 - k * k
		var p: Vector2 = (n["pos"] as Vector2) + Vector2(0, -46.0 * k)
		chu_giua(str(n["text"]), p.x, p.y, int(n["co"]), c, 800, 6)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Toạ độ màn hình -> toạ độ thiết kế.
func diem(p: Vector2) -> Vector2:
	return (p - _o) / _s


func _gui_input(e: InputEvent) -> void:
	if hien_hd:
		if e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_bat_dau_choi()
		accept_event()
		return
	if e is InputEventMouse:
		_chuot(diem((e as InputEventMouse).position), e)
		accept_event()


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = (e as InputEventKey).physical_keycode
		get_viewport().set_input_as_handled()
		if k == KEY_ESCAPE:
			xin_dong.emit()
			return
		if hien_hd:
			if k == KEY_SPACE or k == KEY_ENTER or k == KEY_KP_ENTER:
				_bat_dau_choi()
			return
		_phim(k)


# ---------------------------------------------------------------- ghi đè

func _bat_dau() -> void:
	pass


func _cap_nhat(_d: float) -> void:
	pass


func _ve() -> void:
	pass


func _chuot(_p: Vector2, _e: InputEvent) -> void:
	pass


func _phim(_k: int) -> void:
	pass


# ---------------------------------------------------------------- tiện ích vẽ

## Texture trong textures/minigame/ (tools/tao_texture_minigame.py).
func tex(ten: String) -> Texture2D:
	if not _tex.has(ten):
		_tex[ten] = load("res://textures/minigame/%s.png" % ten)
	return _tex[ten]


## Lát texture lặp kín một hình chữ nhật; ty_le < 1 thì vân nhỏ lại.
func lat(r: Rect2, ten: String, mau: Color = Color.WHITE, ty_le: float = 1.0) -> void:
	var t: Texture2D = tex(ten)
	var uv: Rect2 = Rect2(r.position / (t.get_size() * ty_le), r.size / (t.get_size() * ty_le))
	draw_texture_rect_region(t, r, Rect2(uv.position * t.get_size(), uv.size * t.get_size()), mau)


## Đa giác phủ texture lặp (toạ độ texture theo toạ độ thiết kế).
func da_giac_tex(pts: PackedVector2Array, ten: String, mau: Color = Color.WHITE, ty_le: float = 1.0, goc_uv: Vector2 = Vector2.ZERO) -> void:
	var t: Texture2D = tex(ten)
	var uvs: PackedVector2Array = PackedVector2Array()
	for q in pts:
		uvs.append((q - goc_uv) / (t.get_size() * ty_le))
	draw_colored_polygon(pts, mau, uvs, t)


## Bóng đổ mềm dưới một vật (hình chữ nhật r, nâng cao bao nhiêu thì bóng lệch / loang bấy nhiêu).
func bong(r: Rect2, cao: float = 8.0, dam: float = 0.55) -> void:
	var lo: float = 10.0 + cao * 1.6
	draw_texture_rect(tex("bong"), Rect2(r.position + Vector2(cao * 0.5 - lo, cao - lo * 0.6), r.size + Vector2(lo * 2.0, lo * 1.6)), false, Color(1, 1, 1, dam))


## Ánh sáng chiếu chéo từ trên xuống phủ một vùng (sáng ở trên, tối dần xuống dưới).
func den_chieu(r: Rect2, manh: float = 0.12) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(1, 1, 1, manh), Color(1, 1, 1, manh * 0.6), Color(0, 0, 0, manh * 1.2), Color(0, 0, 0, manh * 0.9)]))

func font(w: int = 500) -> Font:
	return Settings.font(w)


func chu(t: String, p: Vector2, co: int, mau: Color, w: int = 500) -> void:
	draw_string(font(w), p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


func chu_phai(t: String, x_phai: float, y: float, co: int, mau: Color, w: int = 500) -> void:
	var f: Font = font(w)
	var r: float = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	draw_string(f, Vector2(x_phai - r, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


## Chữ căn giữa tại x; vien > 0: viền tối quanh chữ cho dễ đọc trên nền sáng.
func chu_giua(t: String, x: float, y: float, co: int, mau: Color, w: int = 500, vien: int = 0) -> void:
	var f: Font = font(w)
	var r: float = f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x
	if vien > 0:
		draw_string_outline(f, Vector2(x - r / 2.0, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, co, vien, Color(0, 0, 0, mau.a * 0.85))
	draw_string(f, Vector2(x - r / 2.0, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, co, mau)


func rong_chu(t: String, co: int, w: int = 500) -> float:
	return font(w).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x


## Hộp bo góc (StyleBoxFlat dùng lại theo màu / bán kính / viền).
func hop(r: Rect2, mau: Color, bo: int = 10, vien_mau: Color = Color(0, 0, 0, 0), vien: int = 0, bong: int = 0) -> void:
	var k: String = "%s|%d|%s|%d|%d" % [mau.to_html(), bo, vien_mau.to_html(), vien, bong]
	var sb: StyleBoxFlat = _hop_cache.get(k, null)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = mau
		sb.set_corner_radius_all(bo)
		sb.border_color = vien_mau
		sb.set_border_width_all(vien)
		sb.shadow_size = bong
		sb.shadow_color = Color(0, 0, 0, 0.45)
		sb.shadow_offset = Vector2(0, bong * 0.4)
		sb.anti_aliasing = true
		_hop_cache[k] = sb
	draw_style_box(sb, r)


## Thanh tiến độ bo tròn.
func thanh(r: Rect2, ti_le: float, mau: Color, nen: Color = Color(1, 1, 1, 0.1)) -> void:
	hop(r, nen, int(r.size.y / 2.0))
	var w: float = r.size.x * clampf(ti_le, 0.0, 1.0)
	if w >= r.size.y:
		hop(Rect2(r.position, Vector2(w, r.size.y)), mau, int(r.size.y / 2.0))
	elif w > 0.5:
		draw_circle(r.position + Vector2(r.size.y / 2.0, r.size.y / 2.0), r.size.y / 2.0 * w / r.size.y, mau)


## Vẽ trong hệ toạ độ cục bộ (xoay quanh tâm p, toạ độ thiết kế); nhớ gọi bo_xoay() sau.
func dat_xoay(p: Vector2, goc: float) -> void:
	draw_set_transform(_o + p * _s, goc, Vector2(_s, _s))


func bo_xoay() -> void:
	draw_set_transform(_o, 0.0, Vector2(_s, _s))


func noi(t: String, p: Vector2, mau: Color, co: int = 30) -> void:
	_noi.append({"text": t, "pos": p, "mau": mau, "t": 0.0, "co": co})


func _ve_khung() -> void:
	# thanh tiêu đề gọn: tên việc bên trái, số đếm + giờ bên phải
	hop(Rect2(0, 0, W, 56), Color(0.05, 0.048, 0.045, 0.94), 0)
	draw_line(Vector2(0, 56), Vector2(W, 56), Color(1, 1, 1, 0.06), 1.0)
	chu(tieu_de.to_upper(), Vector2(28, 36), 20, VANG, 800)
	var x: float = W - 28.0
	var gio: String = "%s  ·  Ngày %d" % [GameState.clock_str(), GameState.day]
	chu_phai(gio, x, 36, 17, MO, 600)
	x -= rong_chu(gio, 17, 600) + 28.0
	var so: int = dem_hien if dem_hien >= 0 else da_lam + 1
	var dem: String = "%s %d/%d" % [nhan_dem, mini(so, tong), tong]
	chu_phai(dem, x, 37, 22, CHU, 800)
	x -= rong_chu(dem, 22, 800) + 24.0
	if phu_goc != "":
		chu_phai(phu_goc, x, 36, 16, DO, 700)
	# dòng gợi ý dưới cùng
	hop(Rect2(0, H - 36, W, 36), Color(0.05, 0.048, 0.045, 0.85), 0)
	chu(goi_y, Vector2(28, H - 12), 16, MO, 500)
	chu_phai("Esc  nghỉ tay", W - 28, H - 12, 16, MO, 600)


## Bảng hướng dẫn trước khi bắt đầu: nền tối mờ phủ cảnh, thẻ giữa màn hình, các bước đánh số, nút Bắt đầu.
func _ve_huong_dan() -> void:
	draw_rect(Rect2(0, 56, W, H - 92), Color(0, 0, 0, 0.6))
	var rong_the: float = 660.0
	var f: Font = font(500)
	# xuống dòng theo bề rộng thẻ trước, để tính chiều cao thẻ cho vừa
	var cac: Array = []
	var cao_ds: float = 0.0
	for dong in hd_dong:
		var ds: PackedStringArray = PackedStringArray()
		var cur: String = ""
		for tu in str(dong).split(" "):
			var thu: String = (cur + " " + tu) if cur != "" else tu
			if f.get_string_size(thu, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > rong_the - 120.0:
				ds.append(cur)
				cur = tu
			else:
				cur = thu
		ds.append(cur)
		cac.append(ds)
		cao_ds += 24.0 * ds.size() + 18.0
	var cao: float = 120.0 + cao_ds + 100.0
	var r: Rect2 = Rect2(W / 2.0 - rong_the / 2.0, (H - cao) / 2.0 + 10.0, rong_the, cao)
	hop(r, Color(0.09, 0.085, 0.08, 0.97), 18, Color(1, 1, 1, 0.08), 1, 24)
	chu("CÁCH LÀM", r.position + Vector2(36, 50), 15, MO, 700)
	chu(tieu_de, r.position + Vector2(36, 86), 28, VANG, 800)
	var y: float = r.position.y + 124.0
	for i in cac.size():
		var ds2: PackedStringArray = cac[i]
		draw_circle(Vector2(r.position.x + 50, y + 3), 14.0, Color(1, 1, 1, 0.08))
		chu_giua(str(i + 1), r.position.x + 50, y + 9, 16, VANG, 800)
		for k in ds2.size():
			chu(ds2[k], Vector2(r.position.x + 80, y + 9 + k * 24), 17, CHU, 500)
		y += 24.0 * ds2.size() + 18.0
	var nut: Rect2 = Rect2(r.get_center().x - 120, r.end.y - 76, 240, 46)
	var nhap: float = 0.5 + 0.5 * sin(_t * 3.0)
	hop(nut, VANG.lerp(Color(1, 0.86, 0.45), nhap * 0.4), 23)
	chu_giua("BẮT ĐẦU", nut.get_center().x, nut.get_center().y + 7, 19, Color(0.12, 0.09, 0.03), 800)
	chu_giua("bấm chuột hoặc Space", nut.get_center().x, nut.end.y + 18, 13, MO, 500)


func _bat_dau_choi() -> void:
	hien_hd = false
	bip(880.0, 0.08, 0.2)


# ---------------------------------------------------------------- tiếng

## Tiếng bíp ngắn tổng hợp (sin tắt dần). kieu "vuong": sóng vuông nghe như máy; "on": tiếng ồn (dao, ghim).
func bip(tan_so: float, dai: float = 0.08, am: float = 0.3, kieu: String = "sin") -> void:
	var k: String = "%d_%d_%s" % [int(tan_so), int(dai * 1000.0), kieu]
	if not _bip_cache.has(k):
		var hz: int = 22050
		var n: int = int(float(hz) * dai)
		var data: PackedByteArray = PackedByteArray()
		data.resize(n * 2)
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 7
		for i in n:
			var tt: float = float(i) / float(hz)
			var v: float
			match kieu:
				"vuong":
					v = 1.0 if sin(TAU * tan_so * tt) > 0.0 else -1.0
					v *= 0.5
				"on":
					v = rng.randf_range(-1.0, 1.0) * 0.8 + sin(TAU * tan_so * tt) * 0.3
				_:
					v = sin(TAU * tan_so * tt)
			v *= exp(-tt * 5.0 / dai) * minf(1.0, tt * 400.0)
			data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
		var wav: AudioStreamWAV = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = hz
		wav.stereo = false
		wav.data = data
		_bip_cache[k] = wav
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.stream = _bip_cache[k]
	p.volume_db = linear_to_db(am)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


## Kết quả ngẫu nhiên ổn định theo số hạt giống (giấy tờ, banner... mỗi cái một vẻ nhưng không nhảy mỗi khung hình).
func rng_tu(hat: int) -> RandomNumberGenerator:
	var r: RandomNumberGenerator = RandomNumberGenerator.new()
	r.seed = hat
	return r
