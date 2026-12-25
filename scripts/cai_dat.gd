extends Node
## Cài đặt của người chơi (autoload "CaiDat"): định nghĩa từng mục, áp dụng vào máy và vào bản đồ.
## dat() chỉ cho xem trước; luu() mới ghi vào user://cai_dat.cfg, bo() trả về lần lưu gần nhất.
## Thêm mục mới: thêm một dòng trong MUC rồi xử lý ở _ap().

signal doi(khoa: String)

const TEP: String = "user://cai_dat.cfg"
## kiểu: chon (gt = danh sách), truot (min, max, buoc, dv), bat; nang = ảnh hưởng tốc độ 0..3
var MUC: Dictionary = {
	"do_hoa": [
		{"nhom": "Hiển thị"},
		{"k": "man_hinh", "ten": "Chế độ màn hình", "kieu": "chon", "gt": ["Cửa sổ", "Không viền", "Toàn màn hình"], "md": 1, "nang": 0, "mt": "Không viền chuyển qua lại giữa các ứng dụng nhanh nhất. Toàn màn hình chiếm riêng màn hình, độ trễ thấp hơn một chút."},
		{"k": "phan_giai", "ten": "Độ phân giải", "kieu": "chon", "gt": ["Tự động", "1280 × 720", "1366 × 768", "1600 × 900", "1920 × 1080", "2560 × 1440", "3840 × 2160"], "md": 0, "nang": 2, "mt": "Tự động là theo đúng màn hình của bạn. Chọn thấp hơn thì game nhẹ hơn, hình vẫn phủ kín màn hình, chữ và menu vẫn nét. Ở chế độ cửa sổ, đây là kích thước cửa sổ."},
		{"k": "vsync", "ten": "Đồng bộ dọc", "kieu": "chon", "gt": ["Tắt", "Bật", "Thích ứng"], "md": 1, "nang": 0, "mt": "Chống xé hình khi xoay nhanh. Tắt đi thì chuột phản hồi nhanh hơn nhưng có thể thấy vệt cắt ngang."},
		{"k": "fps", "ten": "Giới hạn khung hình", "kieu": "chon", "gt": ["30", "60", "90", "120", "144", "Không giới hạn"], "md": 5, "nang": 0, "mt": "Đặt mức thấp hơn để máy mát và đỡ ồn."},
		{"k": "sang", "ten": "Độ sáng", "kieu": "truot", "min": 60, "max": 140, "buoc": 2, "dv": "%", "md": 100, "nang": 0, "mt": "Chỉnh sao cho góc tối trong nhà vẫn vừa đủ nhìn thấy."},
		{"k": "tam_mat", "ten": "Góc nhìn", "kieu": "truot", "min": 55, "max": 100, "buoc": 1, "dv": "°", "md": 70, "nang": 1, "mt": "Góc rộng thấy được nhiều hơn hai bên. Nếu hay chóng mặt, thử tăng lên 80 đến 90."},
		{"nhom": "Chất lượng hình"},
		{"k": "muc", "ten": "Mức tổng thể", "kieu": "chon", "gt": ["Thấp", "Vừa", "Cao", "Rất cao", "Tùy chỉnh"], "md": 2, "nang": 3, "mt": "Đặt nhanh toàn bộ các mục bên dưới. Đổi riêng một mục thì mức này thành Tùy chỉnh."},
		{"k": "ti_le", "ten": "Độ nét dựng hình", "kieu": "truot", "min": 50, "max": 100, "buoc": 5, "dv": "%", "md": 100, "nang": 3, "mt": "Dựng hình ở độ phân giải thấp hơn rồi phóng lên. Đây là cách tăng tốc hiệu quả nhất khi máy yếu."},
		{"k": "phong", "ten": "Cách phóng hình", "kieu": "chon", "gt": ["Thường", "FSR 1", "FSR 2"], "md": 0, "nang": 1, "mt": "Dùng cùng độ nét dưới 100%. FSR 2 nét nhất và tự khử răng cưa, FSR 1 nhẹ hơn."},
		{"k": "khu_rang", "ten": "Khử răng cưa", "kieu": "chon", "gt": ["Tắt", "FXAA", "TAA", "MSAA 2×", "MSAA 4×"], "md": 2, "nang": 2, "mt": "Làm mượt mép dây điện, lan can, lá cây. TAA mượt nhất khi đứng yên, MSAA rõ nét hơn khi di chuyển."},
		{"k": "bong", "ten": "Bóng đổ", "kieu": "chon", "gt": ["Thấp", "Vừa", "Cao", "Rất cao"], "md": 2, "nang": 2, "mt": "Độ nét và tầm xa của bóng nắng, bóng đèn."},
		{"k": "gi", "ten": "Ánh sáng phản xạ", "kieu": "chon", "gt": ["Tắt", "Vừa", "Cao"], "md": 2, "nang": 3, "mt": "Ánh sáng nảy từ mặt đường, tường nhà vào các góc khuất. Rất nặng, nhưng là thứ làm khu phố trông thật nhất."},
		{"k": "tam_xa", "ten": "Chi tiết ở xa", "kieu": "chon", "gt": ["Thấp", "Vừa", "Cao", "Rất cao"], "md": 2, "nang": 1, "mt": "Xe máy, chậu cây, quần áo phơi… còn hiện ở khoảng cách bao xa."},
		{"k": "loc", "ten": "Lọc bề mặt", "kieu": "chon", "gt": ["2×", "4×", "8×", "16×"], "md": 3, "nang": 0, "mt": "Giữ mặt đường và vỉa hè nét khi nhìn nghiêng. Gần như không tốn máy."},
		{"nhom": "Hiệu ứng"},
		{"k": "ssao", "ten": "Bóng tiếp xúc", "kieu": "chon", "gt": ["Tắt", "Vừa", "Cao"], "md": 2, "nang": 1, "mt": "Vùng tối nhẹ ở khe, chân tường, gầm bàn, giúp đồ vật bám xuống nền."},
		{"k": "ssr", "ten": "Phản chiếu màn hình", "kieu": "bat", "md": true, "nang": 1, "mt": "Phản chiếu trên mặt kính, gạch men, mặt đường."},
		{"k": "suong", "ten": "Sương và quầng sáng", "kieu": "chon", "gt": ["Tắt", "Vừa", "Cao"], "md": 2, "nang": 2, "mt": "Không khí bụi mờ của phố, quầng sáng quanh đèn đường ban đêm."},
		{"k": "loa", "ten": "Chói sáng", "kieu": "bat", "md": true, "nang": 0, "mt": "Ánh sáng tỏa nhẹ quanh biển hiệu và bóng đèn."},
		{"nhom": "Khác"},
		{"k": "hien_fps", "ten": "Hiện số khung hình", "kieu": "bat", "md": false, "nang": 0, "mt": "Hiện số khung hình mỗi giây ở góc trên bên phải."},
	],
	"am_thanh": [
		{"nhom": "Âm lượng"},
		{"k": "am_tong", "ten": "Tổng", "kieu": "truot", "min": 0, "max": 100, "buoc": 5, "dv": "%", "md": 80, "mt": "Âm lượng chung của cả game."},
		{"k": "am_nhac", "ten": "Nhạc nền", "kieu": "truot", "min": 0, "max": 100, "buoc": 5, "dv": "%", "md": 60, "mt": "Nhạc ở màn hình chính và trong các đoạn cắt cảnh."},
		{"k": "am_hieu_ung", "ten": "Hiệu ứng", "kieu": "truot", "min": 0, "max": 100, "buoc": 5, "dv": "%", "md": 80, "mt": "Tiếng bước chân, cửa, đồ vật, nút bấm."},
		{"k": "am_moi_truong", "ten": "Môi trường", "kieu": "truot", "min": 0, "max": 100, "buoc": 5, "dv": "%", "md": 70, "mt": "Tiếng nền của khu phố: xe xa, gió, côn trùng ban đêm."},
		{"k": "am_giong", "ten": "Giọng nói", "kieu": "truot", "min": 0, "max": 100, "buoc": 5, "dv": "%", "md": 100, "mt": "Lời thoại của các nhân vật."},
		{"nhom": "Khác"},
		{"k": "am_nen", "ten": "Tắt tiếng khi rời cửa sổ", "kieu": "bat", "md": true, "mt": "Tự tắt tiếng khi bạn chuyển sang ứng dụng khác."},
	],
	"dieu_khien": [
		{"nhom": "Di chuyển"},
		{"ten": "Đi", "kieu": "phim", "gt": ["W", "A", "S", "D"], "mt": "Đi tới, sang trái, lùi, sang phải."},
		{"ten": "Chạy", "kieu": "phim", "gt": ["Shift"], "mt": "Giữ phím trong lúc đi."},
		{"ten": "Nhìn quanh", "kieu": "phim", "gt": ["Chuột"], "mt": "Độ nhạy chỉnh ở thẻ Chuột."},
		{"nhom": "Khác"},
		{"ten": "Sơ đồ khu phố", "kieu": "phim", "gt": ["M"], "mt": "Bật hoặc tắt sơ đồ."},
		{"ten": "Tạm dừng", "kieu": "phim", "gt": ["Esc"], "mt": "Mở bảng tạm dừng, hoặc quay lại màn trước."},
		{"chu": "Đổi phím sẽ có ở bản sau, khi các hành động trong game đã chốt."},
	],
	"chuot": [
		{"nhom": "Nhìn"},
		{"k": "nhay", "ten": "Độ nhạy", "kieu": "truot", "min": 1, "max": 100, "buoc": 1, "dv": "", "md": 35, "mt": "Chuột di bao nhiêu thì đầu quay bấy nhiêu."},
		{"k": "nhay_doc", "ten": "Tỉ lệ nhìn lên xuống", "kieu": "truot", "min": 50, "max": 150, "buoc": 5, "dv": "%", "md": 100, "mt": "Dưới 100% thì nhìn lên xuống chậm hơn nhìn ngang."},
		{"k": "dao_y", "ten": "Đảo chiều lên xuống", "kieu": "bat", "md": false, "mt": "Đẩy chuột lên thì nhìn xuống."},
		{"k": "muot", "ten": "Làm mượt chuột", "kieu": "bat", "md": false, "mt": "San đều chuyển động khi khung hình không ổn định, đổi lại có một chút trễ."},
	],
}
const BUS: Dictionary = {"am_tong": "Master", "am_nhac": "Nhac", "am_hieu_ung": "HieuUng", "am_moi_truong": "MoiTruong", "am_giong": "GiongNoi"}
## mức tổng thể -> các mục con
const GOI: Array = [
	{"ti_le": 75, "phong": 1, "khu_rang": 1, "bong": 0, "gi": 0, "tam_xa": 0, "loc": 1, "ssao": 0, "ssr": false, "suong": 0, "loa": true},
	{"ti_le": 85, "phong": 1, "khu_rang": 2, "bong": 1, "gi": 1, "tam_xa": 1, "loc": 2, "ssao": 1, "ssr": false, "suong": 1, "loa": true},
	{"ti_le": 100, "phong": 0, "khu_rang": 2, "bong": 2, "gi": 2, "tam_xa": 2, "loc": 3, "ssao": 2, "ssr": true, "suong": 2, "loa": true},
	{"ti_le": 100, "phong": 2, "khu_rang": 2, "bong": 3, "gi": 2, "tam_xa": 3, "loc": 3, "ssao": 2, "ssr": true, "suong": 2, "loa": true},
]
var gt: Dictionary = {}                ## giá trị đang xem trước
var da_luu: Dictionary = {}            ## giá trị đã lưu
const CHO_LUU: Array = ["man_hinh", "phan_giai"]      ## chỉ áp dụng khi bấm lưu, tránh nháy cửa sổ lúc đang chọn
var the_gioi: Node3D
var cho_doi_cua_so: bool = false       ## chỉ màn hình khởi động mới được đổi cửa sổ (các bài kiểm tự động thì không)
var _goc_nhin: Dictionary = {}


func _init() -> void:
	# bỏ các độ phân giải lớn hơn màn hình
	var mh: Vector2i = _man_hinh()
	var ds: Array = muc("phan_giai")["gt"]
	if mh.x > 0:
		for i in range(ds.size() - 1, 1, -1):
			if _so(ds[i]).x > mh.x or _so(ds[i]).y > mh.y:
				ds.remove_at(i)
	for t in MUC:
		for m in MUC[t]:
			if m.has("k"):
				gt[m["k"]] = m["md"]
	var c: ConfigFile = ConfigFile.new()
	if c.load(TEP) == OK:
		for t in MUC:
			for m in MUC[t]:
				if m.has("k") and c.has_section_key(t, m["k"]):
					var v: Variant = c.get_value(t, m["k"])
					if typeof(v) == typeof(m["md"]):
						gt[m["k"]] = clampi(v, m.get("min", 0), m.get("max", m.get("gt", [0]).size() - 1)) if v is int else v
	da_luu = gt.duplicate()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b in ["Nhac", "HieuUng", "MoiTruong", "GiongNoi"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	for k in BUS:
		_ap(k)


func muc(k: String) -> Dictionary:
	for t in MUC:
		for m in MUC[t]:
			if m.get("k", "") == k:
				return m
	return {}


func dat(k: String, v: Variant) -> void:
	if gt[k] == v:
		return
	gt[k] = v
	if k == "muc" and v < GOI.size():
		for x in GOI[v]:
			gt[x] = GOI[v][x]
			_ap(x)
			doi.emit(x)
	elif GOI[0].has(k):
		gt["muc"] = _tim_goi()
		doi.emit("muc")
	if not CHO_LUU.has(k):
		_ap(k)
	doi.emit(k)


func _tim_goi() -> int:
	for i in GOI.size():
		var ok: bool = true
		for x in GOI[i]:
			ok = ok and gt[x] == GOI[i][x]
		if ok:
			return i
	return GOI.size()


func mac_dinh(the: String) -> void:
	for m in MUC[the]:
		if m.has("k"):
			gt[m["k"]] = m["md"]
	for m in MUC[the]:
		if m.has("k"):
			if not CHO_LUU.has(m["k"]):
				_ap(m["k"])
			doi.emit(m["k"])


func khac(k: String) -> bool:
	return gt[k] != da_luu[k]


func co_doi() -> bool:
	for k in gt:
		if khac(k):
			return true
	return false


## Bỏ mọi thay đổi chưa lưu.
func bo() -> void:
	for k in gt:
		if khac(k):
			gt[k] = da_luu[k]
			if not CHO_LUU.has(k):
				_ap(k)
			doi.emit(k)


func luu() -> void:
	var cs: bool = khac("man_hinh") or khac("phan_giai")
	da_luu = gt.duplicate()
	if cs:
		_ap("man_hinh")
		_ap("ti_le")
	doi.emit("")
	var c: ConfigFile = ConfigFile.new()
	for t in MUC:
		for m in MUC[t]:
			if m.has("k"):
				c.set_value(t, m["k"], gt[m["k"]])
	c.save(TEP)


## Gọi khi bản đồ đã dựng xong: nhận lấy môi trường, nắng, người chơi để áp dụng.
func gan(bd: Node3D) -> void:
	the_gioi = bd
	_goc_nhin.clear()
	for n in bd.find_children("*", "GeometryInstance3D", true, false):
		var g: GeometryInstance3D = n
		if g.visibility_range_end > 27.5:        # 27 m là nội thất nhà dân: gắn với phòng giả, không đổi
			_goc_nhin[g] = g.visibility_range_end
	ap_tat_ca()


func ap_tat_ca() -> void:
	for k in gt:
		_ap(k)


func _man_hinh() -> Vector2i:
	return DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())


func _so(t: String) -> Vector2i:
	var a: PackedStringArray = t.split(" × ")
	return Vector2i(int(a[0]), int(a[1])) if a.size() == 2 else Vector2i.ZERO


## Không viền / toàn màn hình: cửa sổ luôn bằng màn hình, nên độ phân giải đã lưu được đổi thành tỉ lệ dựng hình 3D.
func _ti_phan_giai() -> float:
	var c: Vector2i = _so(muc("phan_giai")["gt"][da_luu["phan_giai"]])
	var mh: Vector2i = _man_hinh()
	if da_luu["man_hinh"] == 0 or c == Vector2i.ZERO or mh.x <= 0 or _nhung():
		return 1.0
	return clampf(minf(float(c.x) / mh.x, float(c.y) / mh.y), 0.25, 1.0)


func do_nhay() -> float:
	return 0.0022 * pow(float(gt["nhay"]) / 35.0, 1.25)


func _nhung() -> bool:
	return not cho_doi_cua_so or Engine.is_embedded_in_editor() or DisplayServer.get_name() == "headless"


func _ap(k: String) -> void:
	var v: Variant = gt[k]
	if BUS.has(k):
		var b: int = AudioServer.get_bus_index(BUS[k])
		if b >= 0:
			AudioServer.set_bus_volume_db(b, linear_to_db(pow(float(v) / 100.0, 1.6)))
			AudioServer.set_bus_mute(b, int(v) == 0)
		return
	var w: Window = get_tree().root if is_inside_tree() else null
	if w == null:
		return
	var e: Environment = the_gioi.mt.environment if the_gioi != null else null
	match k:
		"man_hinh", "phan_giai":
			if _nhung():
				return
			var c: int = gt["man_hinh"]
			var muon: int = [Window.MODE_WINDOWED, Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN][c]
			if w.mode != muon:
				w.mode = muon as Window.Mode
			if c == 0:
				var o: Rect2i = DisplayServer.screen_get_usable_rect(w.current_screen)
				var s: Vector2i = _so(muc("phan_giai")["gt"][gt["phan_giai"]])
				w.size = (o.size * 3 / 4) if s == Vector2i.ZERO else s.min(o.size)
				w.position = o.position + (o.size - w.size) / 2
		"vsync":
			if not _nhung():
				DisplayServer.window_set_vsync_mode([DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE][v])
		"fps":
			if cho_doi_cua_so:
				Engine.max_fps = [30, 60, 90, 120, 144, 0][v]
		"ti_le", "phong", "khu_rang":
			var fsr2: bool = gt["phong"] == 2
			w.scaling_3d_mode = [Viewport.SCALING_3D_MODE_BILINEAR, Viewport.SCALING_3D_MODE_FSR, Viewport.SCALING_3D_MODE_FSR2][gt["phong"]]
			w.scaling_3d_scale = clampf(float(gt["ti_le"]) / 100.0 * _ti_phan_giai(), 0.25, 1.0)
			w.use_taa = gt["khu_rang"] == 2 and not fsr2
			w.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if gt["khu_rang"] == 1 else Viewport.SCREEN_SPACE_AA_DISABLED
			w.msaa_3d = Viewport.MSAA_DISABLED if fsr2 else ([0, 0, 0, Viewport.MSAA_2X, Viewport.MSAA_4X][gt["khu_rang"]] as Viewport.MSAA)
		"bong":
			RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096, 8192][v], v < 2)
			var q: int = [RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][v]
			RenderingServer.directional_soft_shadow_filter_set_quality(q as RenderingServer.ShadowQuality)
			RenderingServer.positional_soft_shadow_filter_set_quality(q as RenderingServer.ShadowQuality)
			w.positional_shadow_atlas_size = [1024, 2048, 4096, 4096][v]
			if the_gioi != null:
				the_gioi.nang.directional_shadow_max_distance = [32.0, 45.0, 58.0, 80.0][v]
		"gi":
			if e != null:
				e.sdfgi_enabled = v > 0
				RenderingServer.gi_set_use_half_resolution(v == 1)
				RenderingServer.environment_set_sdfgi_ray_count(RenderingServer.ENV_SDFGI_RAY_COUNT_16 if v == 1 else RenderingServer.ENV_SDFGI_RAY_COUNT_32)
		"tam_xa":
			w.mesh_lod_threshold = [4.0, 2.0, 1.0, 0.5][v]
			for g in _goc_nhin:
				if is_instance_valid(g):
					(g as GeometryInstance3D).visibility_range_end = maxf(28.0, float(_goc_nhin[g]) * [0.5, 0.75, 1.0, 1.4][v])
		"loc":
			w.anisotropic_filtering_level = [Viewport.ANISOTROPY_2X, Viewport.ANISOTROPY_4X, Viewport.ANISOTROPY_8X, Viewport.ANISOTROPY_16X][v]
		"ssao":
			if e != null:
				e.ssao_enabled = v > 0
				RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_LOW if v == 1 else RenderingServer.ENV_SSAO_QUALITY_HIGH, v == 1, 0.5, 2, 50.0, 300.0)
		"ssr":
			if e != null:
				e.ssr_enabled = v
		"suong":
			if e != null:
				e.volumetric_fog_enabled = v > 0
				RenderingServer.environment_set_volumetric_fog_volume_size(48 if v == 1 else 64, 48 if v == 1 else 64)
		"loa":
			if e != null:
				e.glow_enabled = v
		"sang":
			if e != null:
				e.adjustment_enabled = true
				e.adjustment_brightness = float(v) / 100.0
		"tam_mat":
			if the_gioi != null:
				the_gioi.nguoi.cam.fov = float(v)
		"nhay", "nhay_doc", "dao_y", "muot":
			if the_gioi != null:
				var n: Node = the_gioi.nguoi
				n.nhay_chuot = do_nhay()
				n.nhay_doc = float(gt["nhay_doc"]) / 100.0 * (-1.0 if gt["dao_y"] else 1.0)
				n.muot = gt["muot"]


func _notification(n: int) -> void:
	if not is_inside_tree() or not gt["am_nen"]:
		return
	if n == NOTIFICATION_APPLICATION_FOCUS_OUT:
		AudioServer.set_bus_mute(0, true)
	elif n == NOTIFICATION_APPLICATION_FOCUS_IN:
		_ap("am_tong")
