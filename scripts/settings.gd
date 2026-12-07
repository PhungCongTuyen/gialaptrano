extends Node
## Cài đặt người chơi (autoload "Settings"): ngôn ngữ, độ nhạy chuột, âm lượng.
## Lưu ở user://cai_dat.cfg, tách riêng khỏi bản lưu game.

signal changed

const PATH: String = "user://cai_dat.cfg"
const LANGS: Array = ["vi", "en"]

var lang: String = "vi"
var mouse_sens: float = 1.0      # hệ số nhân độ nhạy chuột (0.2 - 3.0)
var vol_master: float = 0.9      # 0..1
var vol_voice: float = 1.0
var vol_sfx: float = 0.9

# ---- hiển thị
## 0 = cửa sổ, 1 = toàn màn hình (không viền), 2 = toàn màn hình độc quyền
var che_do_man_hinh: int = 1
## "auto" = theo màn hình, hoặc một khóa trong TY_LE
var ty_le: String = "auto"
## (0,0) = độ phân giải gốc của màn hình
var do_phan_giai: Vector2i = Vector2i.ZERO
var vsync: bool = true
var gioi_han_fps: int = 0        # 0 = không giới hạn

## Kích thước thiết kế giao diện. Giao diện co giãn theo chiều nhỏ hơn, phần dư
## (màn rộng 21:9 / màn cao 4:3) được mở rộng thay vì kéo méo.
const KHUNG_GOC: Vector2i = Vector2i(1280, 720)
const TY_LE: Dictionary = {
	"16:9": 16.0 / 9.0,
	"16:10": 16.0 / 10.0,
	"21:9": 64.0 / 27.0,      # 2560x1080 / 3440x1440 thực tế ~2.37-2.39
	"32:9": 32.0 / 9.0,
	"3:2": 3.0 / 2.0,
	"4:3": 4.0 / 3.0,
	"5:4": 5.0 / 4.0,
}
const DS_PHAN_GIAI: Dictionary = {
	"16:9": [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3200, 1800), Vector2i(3840, 2160)],
	"16:10": [Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1680, 1050), Vector2i(1920, 1200), Vector2i(2560, 1600), Vector2i(2880, 1800), Vector2i(3840, 2400)],
	"21:9": [Vector2i(2560, 1080), Vector2i(3440, 1440), Vector2i(3840, 1600), Vector2i(5120, 2160)],
	"32:9": [Vector2i(3840, 1080), Vector2i(5120, 1440), Vector2i(7680, 2160)],
	"3:2": [Vector2i(1440, 960), Vector2i(2160, 1440), Vector2i(2256, 1504), Vector2i(2880, 1920)],
	"4:3": [Vector2i(1024, 768), Vector2i(1280, 960), Vector2i(1400, 1050), Vector2i(1600, 1200), Vector2i(2048, 1536)],
	"5:4": [Vector2i(1280, 1024), Vector2i(1800, 1440)],
}
const FPS_CHON: Array = [0, 30, 60, 75, 120, 144, 165, 240]


func _ready() -> void:
	_tao_font()
	_ensure_buses()
	load_settings()
	apply()
	# đợi cảnh đầu tiên nạp xong mới đổi cửa sổ (để nhận ra cảnh test)
	ap_dung_hien_thi.call_deferred()


# ---------------------------------------------------------------- phông chữ

## Phông chung cho toàn bộ giao diện: Montserrat (bản biến thiên độ đậm, đủ dấu tiếng Việt, giấy phép OFL).
const FONT_PATH: String = "res://fonts/Montserrat-VF.ttf"
var _fonts: Dictionary = {}
var _font_goc: FontFile = null


## Phông theo độ đậm (300 mảnh .. 700 đậm). spacing: giãn chữ (px), dùng cho tiêu đề in hoa.
func font(w: int = 500, spacing: int = 0) -> Font:
	var k: String = "%d_%d" % [w, spacing]
	if _fonts.has(k):
		return _fonts[k]
	if _font_goc == null:
		return ThemeDB.fallback_font
	var fv: FontVariation = FontVariation.new()
	fv.base_font = _font_goc
	fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	fv.spacing_glyph = spacing
	_fonts[k] = fv
	return fv


func _tao_font() -> void:
	if not ResourceLoader.exists(FONT_PATH):
		return
	_font_goc = load(FONT_PATH) as FontFile
	if _font_goc == null:
		return
	_font_goc.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	_font_goc.hinting = TextServer.HINTING_LIGHT
	_font_goc.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	_font_goc.generate_mipmaps = true    # chữ 3D (tên nhân vật) nhìn xa không răng cưa
	var thuong: Font = font(500)
	ThemeDB.fallback_font = thuong
	var th: Theme = Theme.new()
	th.default_font = thuong
	th.default_font_size = 18
	get_tree().root.theme = th


func _ensure_buses() -> void:
	for b in ["Voice", "SFX"]:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			var i: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")


func load_settings() -> void:
	var c: ConfigFile = ConfigFile.new()
	if c.load(PATH) != OK:
		return
	lang = str(c.get_value("chung", "ngon_ngu", lang))
	if not LANGS.has(lang):
		lang = "vi"
	mouse_sens = float(c.get_value("dieu_khien", "do_nhay_chuot", mouse_sens))
	vol_master = float(c.get_value("am_thanh", "tong", vol_master))
	vol_voice = float(c.get_value("am_thanh", "loi_thoai", vol_voice))
	vol_sfx = float(c.get_value("am_thanh", "hieu_ung", vol_sfx))
	che_do_man_hinh = clampi(int(c.get_value("hien_thi", "che_do", che_do_man_hinh)), 0, 2)
	ty_le = str(c.get_value("hien_thi", "ty_le", ty_le))
	if ty_le != "auto" and not TY_LE.has(ty_le):
		ty_le = "auto"
	var r: Variant = c.get_value("hien_thi", "phan_giai", do_phan_giai)
	do_phan_giai = r if r is Vector2i else Vector2i.ZERO
	vsync = bool(c.get_value("hien_thi", "vsync", vsync))
	gioi_han_fps = int(c.get_value("hien_thi", "gioi_han_fps", gioi_han_fps))


func save_settings() -> void:
	var c: ConfigFile = ConfigFile.new()
	c.set_value("chung", "ngon_ngu", lang)
	c.set_value("dieu_khien", "do_nhay_chuot", mouse_sens)
	c.set_value("am_thanh", "tong", vol_master)
	c.set_value("am_thanh", "loi_thoai", vol_voice)
	c.set_value("am_thanh", "hieu_ung", vol_sfx)
	c.set_value("hien_thi", "che_do", che_do_man_hinh)
	c.set_value("hien_thi", "ty_le", ty_le)
	c.set_value("hien_thi", "phan_giai", do_phan_giai)
	c.set_value("hien_thi", "vsync", vsync)
	c.set_value("hien_thi", "gioi_han_fps", gioi_han_fps)
	c.save(PATH)


func apply() -> void:
	_set_bus("Master", vol_master)
	_set_bus("Voice", vol_voice)
	_set_bus("SFX", vol_sfx)
	TranslationServer.set_locale(lang)
	changed.emit()


func _set_bus(name: String, v: float) -> void:
	var i: int = AudioServer.get_bus_index(name)
	if i == -1:
		return
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


# ---------------------------------------------------------------- hiển thị

## Khi chạy cảnh test hoặc có --resolution trên dòng lệnh thì không đụng vào cửa sổ.
func _bo_qua_hien_thi() -> bool:
	for a in OS.get_cmdline_args():
		if str(a).begins_with("--resolution") or str(a).begins_with("res://tests/"):
			return true
	var cs: Node = get_tree().current_scene if get_tree() != null else null
	return cs != null and cs.scene_file_path.begins_with("res://tests/")


func man_hinh_hien_tai() -> int:
	return get_window().current_screen


func kich_thuoc_man_hinh() -> Vector2i:
	return DisplayServer.screen_get_size(man_hinh_hien_tai())


## Khóa tỉ lệ gần nhất với kích thước cho trước.
func ty_le_gan_nhat(sz: Vector2i) -> String:
	var r: float = float(sz.x) / maxf(1.0, float(sz.y))
	var best: String = "16:9"
	var d: float = 99.0
	for k in TY_LE.keys():
		var dd: float = absf(TY_LE[k] - r)
		if dd < d:
			d = dd
			best = k
	return best


## Tỉ lệ đang dùng (giải "auto" theo màn hình).
func ty_le_hieu_luc() -> String:
	return ty_le_gan_nhat(kich_thuoc_man_hinh()) if ty_le == "auto" else ty_le


## Danh sách độ phân giải hợp lệ cho tỉ lệ + chế độ hiện tại, nhỏ đến lớn.
## Cửa sổ: phải vừa vùng làm việc (trừ thanh tiêu đề). Toàn màn hình: không vượt màn hình
## (độ phân giải lúc này là độ phân giải dựng hình 3D, được nâng lên bằng FSR).
func ds_phan_giai() -> Array:
	var scr: Vector2i = kich_thuoc_man_hinh()
	var tran: Vector2i = scr
	if che_do_man_hinh == 0:
		var u: Rect2i = DisplayServer.screen_get_usable_rect(man_hinh_hien_tai())
		tran = Vector2i(u.size.x, u.size.y - 32)
	var k: String = ty_le_hieu_luc()
	var out: Array = []
	for v in DS_PHAN_GIAI.get(k, []):
		if v.x <= tran.x and v.y <= tran.y:
			out.append(v)
	# độ phân giải gốc của màn hình luôn có mặt nếu đúng tỉ lệ
	if che_do_man_hinh != 0 and ty_le_gan_nhat(scr) == k and not out.has(scr):
		out.append(scr)
	if out.is_empty():
		# màn hình nhỏ hơn mọi mức chuẩn: lấy kích thước lớn nhất vừa khung theo tỉ lệ
		var r: float = TY_LE.get(k, 16.0 / 9.0)
		var h: int = mini(tran.y, int(tran.x / r))
		out.append(Vector2i(int(h * r), h))
	out.sort_custom(func(a: Vector2i, b: Vector2i): return a.x * a.y < b.x * b.y)
	return out


## Độ phân giải đang dùng: giá trị đã chọn nếu còn hợp lệ, không thì mức lớn nhất.
func phan_giai_hieu_luc() -> Vector2i:
	var ds: Array = ds_phan_giai()
	if ds.has(do_phan_giai):
		return do_phan_giai
	return ds[ds.size() - 1]


func ap_dung_hien_thi() -> void:
	if _bo_qua_hien_thi():
		return
	var w: Window = get_window()
	var scr: Vector2i = kich_thuoc_man_hinh()
	var k: String = ty_le_hieu_luc()
	var r: float = TY_LE.get(k, 16.0 / 9.0)
	var res: Vector2i = phan_giai_hieu_luc()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = gioi_han_fps
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var cao: float = float(scr.y)            # chiều cao vùng hiển thị thực (để tính tỉ lệ dựng 3D)
	if che_do_man_hinh == 0:
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		w.content_scale_size = KHUNG_GOC
		if w.mode != Window.MODE_WINDOWED:
			w.mode = Window.MODE_WINDOWED
		w.borderless = false
		w.size = res
		var u: Rect2i = DisplayServer.screen_get_usable_rect(man_hinh_hien_tai())
		w.position = u.position + (u.size - res) / 2
		cao = float(res.y)
	else:
		w.mode = Window.MODE_FULLSCREEN if che_do_man_hinh == 1 else Window.MODE_EXCLUSIVE_FULLSCREEN
		var r_mh: float = float(scr.x) / float(scr.y)
		if absf(r - r_mh) > 0.02:
			# tỉ lệ khác màn hình: viền đen hai bên / trên dưới, hình không bị kéo méo
			w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			w.content_scale_size = Vector2i(roundi(KHUNG_GOC.y * r), KHUNG_GOC.y) if r >= 16.0 / 9.0 \
					else Vector2i(KHUNG_GOC.x, roundi(KHUNG_GOC.x / r))
			cao = minf(float(scr.y), float(scr.x) / r)
		else:
			w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
			w.content_scale_size = KHUNG_GOC
	# Toàn màn hình: độ phân giải chọn thấp hơn màn hình -> dựng 3D thấp hơn rồi nâng bằng FSR,
	# chữ/giao diện vẫn nét theo màn hình thật.
	var vp: Viewport = w
	var sc: float = clampf(float(res.y) / maxf(1.0, cao), 0.5, 1.0)
	if sc > 0.995:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = 1.0
	else:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		vp.scaling_3d_scale = sc


## Âm lượng cho giọng đọc máy (TTS không đi qua bus âm thanh): 0..100
func tts_volume() -> int:
	return int(clampf(vol_master * vol_voice, 0.0, 1.0) * 100.0)


# ---------------------------------------------------------------- chữ giao diện hai ngôn ngữ

const TEXT: Dictionary = {
	"subtitle": ["Sau 60 ngày, cuộc sống sẽ ra sao là do bạn.", "After 60 days, what your life becomes is up to you."],
	"start": ["Bắt đầu", "New game"],
	"continue": ["Tiếp tục", "Continue"],
	"options": ["Tùy chọn", "Options"],
	"quit": ["Thoát", "Quit"],
	"back": ["Quay lại", "Back"],
	"saves": ["CHỌN BẢN LƯU", "SELECT A SAVE"],
	"slot": ["Ô %d", "Slot %d"],
	"empty": ["Trống", "Empty"],
	"day": ["Ngày %d", "Day %d"],
	"money": ["Tiền", "Cash"],
	"debt": ["Nợ còn", "Debt left"],
	"saved_at": ["Lưu lúc", "Saved"],
	"no_saves": ["Chưa có bản lưu nào.", "No saved games yet."],
	"opt_title": ["TÙY CHỌN", "OPTIONS"],
	"language": ["Ngôn ngữ", "Language"],
	"lang_vi": ["Tiếng Việt", "Tiếng Việt"],
	"lang_en": ["English", "English"],
	"sens": ["Độ nhạy chuột", "Mouse sensitivity"],
	"vol_master": ["Âm lượng tổng", "Master volume"],
	"vol_voice": ["Lời thoại", "Voice"],
	"vol_sfx": ["Hiệu ứng", "Effects"],
	"display": ["HIỂN THỊ", "DISPLAY"],
	"win_mode": ["Chế độ", "Window mode"],
	"mode_0": ["Cửa sổ", "Windowed"],
	"mode_1": ["Toàn màn hình", "Fullscreen (borderless)"],
	"mode_2": ["Toàn màn hình độc quyền", "Exclusive fullscreen"],
	"aspect": ["Tỉ lệ khung hình", "Aspect ratio"],
	"aspect_auto": ["Tự động (%s)", "Auto (%s)"],
	"resolution": ["Độ phân giải", "Resolution"],
	"native": ["gốc", "native"],
	"vsync": ["Đồng bộ dọc (VSync)", "V-Sync"],
	"fps_cap": ["Giới hạn FPS", "Frame rate cap"],
	"fps_none": ["Không giới hạn", "Unlimited"],
	"res_note_full": ["Toàn màn hình: độ phân giải thấp hơn màn hình sẽ dựng 3D thấp hơn rồi nâng nét bằng FSR, chữ vẫn sắc nét.", "Fullscreen: a lower resolution renders 3D lower and upscales with FSR; UI stays sharp."],
	"res_note_bars": ["Tỉ lệ khác màn hình: giữ đúng hình, thêm viền đen.", "Ratio differs from your screen: image kept undistorted with black bars."],
	"audio": ["ÂM THANH & ĐIỀU KHIỂN", "AUDIO & CONTROLS"],
	"lang_note": ["Lời thoại và cốt truyện hiện mới có tiếng Việt.", "Story and dialogue are currently Vietnamese only."],
	"confirm_new": ["Bắt đầu lại từ đầu? Các bản lưu vẫn được giữ.", "Start a new game? Your saves are kept."],
	"yes": ["Đồng ý", "Yes"],
	"no": ["Không", "No"],
	"paused": ["TẠM DỪNG", "PAUSED"],
	"paused_body": ["Ngày %d · %s. Chỉ lưu được khi đang chơi tự do (không trong đoạn cắt cảnh).", "Day %d · %s. You can only save during free play (not in cutscenes)."],
	"resume": ["Tiếp tục chơi", "Resume"],
	"save": ["Lưu game", "Save game"],
	"load": ["Tải game", "Load game"],
	"to_title": ["Về màn hình chính", "Main menu"],
	"loading": ["Đang tải...", "Loading..."],
	"quit_game": ["Thoát game", "Quit game"],
	"save_title": ["LƯU GAME", "SAVE GAME"],
	"save_body": ["Chọn ô để lưu (ô đã có sẽ bị ghi đè):", "Pick a slot (existing saves are overwritten):"],
	"load_title": ["TẢI GAME", "LOAD GAME"],
	"load_body": ["Chọn bản lưu:", "Choose a save:"],
	"saved_ok": ["Đã lưu vào ô %d", "Saved to slot %d"],
	"saved_fail": ["Không lưu được!", "Could not save!"],
	"skip_hint": ["[Chuột trái]  Hiện hết câu", "[Left click]  Show all"],
	"next_hint": ["[Chuột trái]  Tiếp", "[Left click]  Next"],
	"days_left": ["Còn %d ngày", "%d days left"],
	"debt_short": ["Nợ", "Debt"],
	"milestone": ["Mốc ngày %d: đã trả %s", "Day %d target: %s paid"],
	"no_save_cutscene": ["Đang trong đoạn cắt cảnh: chưa lưu được.", "In a cutscene: saving is unavailable."],
	"confirm_leave": ["Tiến trình chưa lưu sẽ mất. Bạn chắc chứ?", "Unsaved progress will be lost. Are you sure?"],
	"hint_menu": ["Chuột hoặc phím ↑ ↓ · Enter để chọn · Esc để quay lại", "Mouse or ↑ ↓ · Enter to select · Esc to go back"],
}


## Chữ giao diện theo ngôn ngữ đang chọn.
func t(key: String) -> String:
	var e: Array = TEXT.get(key, [key, key])
	return str(e[1] if lang == "en" else e[0])
