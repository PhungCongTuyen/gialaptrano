extends Node3D
## Bản đồ khu phố: nạp khung dựng từ Blender (map/ban_do.glb) và danh sách khu vực (map/khu_vuc.json).
## T: sang giờ tiếp theo (0 h - 24 h), WASD đi, Shift chạy, M xem sơ đồ, [ và ] nhảy qua lại giữa các điểm để xem nhanh.

var khu: Array = []
var diem: Array = []
var nguoi: CharacterBody3D
var nang: DirectionalLight3D
var mt: WorldEnvironment
var nhan: Label
var so_do: TextureRect
var _i: int = 0
var gio: float = 10.0            ## giờ trong ngày, đổi bằng dat_gio()
var kho: RefCounted = preload("res://scripts/vat_lieu.gd").new()
var troi: ShaderMaterial
var ca: CameraAttributesPractical
var den_pho: Array = []
var den_nha: Array = []
var hat_sang: Array = []
var bong: Array = []
var cua: Node3D
var den_dan: Node3D
var chup_den: Array = []
var _gio_truoc: float = -9.0
const XOAY_TROI: float = -23.8


func _ready() -> void:
	khu = JSON.parse_string(FileAccess.get_file_as_string("res://map/khu_vuc.json"))["khu_vuc"]
	for k in khu:
		for d in k["diem"]:
			diem.append(d)
	var bd: Node3D = (load("res://map/ban_do.glb") as PackedScene).instantiate()
	add_child(bd)
	_vat_lieu(bd)
	_do_vat()
	cua = preload("res://scripts/cua_so.gd").new()
	add_child(cua)
	cua.dung(kho)
	den_dan = preload("res://scripts/den_nha.gd").new()
	add_child(den_dan)
	den_dan.dung(chup_den)
	_moi_truong()
	_den()
	nguoi = preload("res://scripts/nguoi_choi.gd").new()
	add_child(nguoi)
	_dan()
	_giao_dien()
	toi("Phòng trọ - giữa phòng")
	dat_gio(gio)


func _moi_truong() -> void:
	var e: Environment = Environment.new()
	troi = ShaderMaterial.new()
	troi.shader = preload("res://shaders/troi.gdshader")
	troi.set_shader_parameter("anh", load("res://textures/ph/troi_kep.hdr"))
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = troi
	e.sky.radiance_size = Sky.RADIANCE_SIZE_128
	e.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	e.sky_rotation = Vector3(0, deg_to_rad(XOAY_TROI), 0)
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_exposure = 1.15
	e.tonemap_white = 6.0
	e.sdfgi_enabled = true
	e.sdfgi_cascades = 5
	e.sdfgi_min_cell_size = 0.15
	e.sdfgi_use_occlusion = true
	e.sdfgi_bounce_feedback = 0.45
	e.sdfgi_energy = 2.0
	e.ssao_enabled = true
	e.ssao_radius = 0.8
	e.ssao_intensity = 2.2
	e.ssr_enabled = true
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.005
	e.volumetric_fog_length = 80.0
	e.volumetric_fog_ambient_inject = 0.15
	e.adjustment_enabled = true
	e.adjustment_saturation = 0.92
	e.adjustment_contrast = 1.04
	e.glow_enabled = true
	e.glow_intensity = 0.35
	mt = WorldEnvironment.new()
	mt.environment = e
	add_child(mt)
	nang = DirectionalLight3D.new()
	nang.rotation_degrees = Vector3(-48, -58, 0)
	nang.light_color = Color(1.0, 0.94, 0.84)
	nang.light_energy = 1.7
	nang.light_angular_distance = 0.6
	nang.light_volumetric_fog_energy = 0.55
	nang.shadow_enabled = true
	nang.directional_shadow_max_distance = 58.0
	nang.directional_shadow_blend_splits = true
	add_child(nang)
	# mắt tự điều tiết: ra nắng tối bớt, vào ngõ / trong nhà sáng dần lên
	ca = CameraAttributesPractical.new()
	ca.auto_exposure_enabled = true
	ca.auto_exposure_scale = 0.27
	ca.auto_exposure_speed = 1.6
	ca.auto_exposure_min_sensitivity = 60.0
	ca.auto_exposure_max_sensitivity = 900.0
	mt.camera_attributes = ca


func _vat_lieu(bd: Node3D) -> void:
	for n in bd.find_children("*__*", "MeshInstance3D", true, false):
		var p: PackedStringArray = str(n.name).split("__")
		var m: Material = kho.lay(p[0], p[1])
		if m == null:
			push_error("KHONG co vật liệu: " + p[1])
			continue
		(n as MeshInstance3D).material_override = m
		if p[1] == "kinh":
			(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if p[1] in ["duong", "via_he", "be_tong"] and p[0] == "pho":
			(n as MeshInstance3D).gi_mode = GeometryInstance3D.GI_MODE_STATIC


## Đồ vật thật (cây, chậu, cục nóng, thùng...) gộp theo loại bằng MultiMesh; tờ dán / chữ sơn / vết bẩn bằng Decal.
func _do_vat() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://map/do_vat.json"))
	var loai: Dictionary = {}
	for d in j["do_vat"]:
		if _cua_quan(d):
			continue
		var goc: String = VD.BIEN[d[0]][0] if VD.BIEN.has(d[0]) else d[0]
		if VD.CHI_TIET.has(goc) or d.size() > 6:
			_dat_rieng(d, goc)
			continue
		# chia ô 24 m để khuất thì không vẽ
		var k: String = "%s|%d|%d" % [d[0], floori(float(d[1]) / 24.0), floori(float(d[3]) / 24.0)]
		if not loai.has(k):
			loai[k] = []
		loai[k].append(d)
	var luoi: Dictionary = {}
	for k in loai:
		var ten: String = k.split("|")[0]
		if not luoi.has(ten):
			luoi[ten] = _lay_luoi(ten)
		var mm: MultiMesh = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = luoi[ten]
		mm.instance_count = loai[k].size()
		var tam: Vector3 = Vector3(loai[k][0][1], 0, loai[k][0][3])
		for i in loai[k].size():
			var d: Array = loai[k][i]
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, d[4]).scaled(Vector3.ONE * float(d[5])), Vector3(d[1], d[2], d[3]) - tam))
		var n: MultiMeshInstance3D = MultiMeshInstance3D.new()
		n.multimesh = mm
		n.position = tam
		if ten.begins_with("co_") or ten.begins_with("fern"):
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.visibility_range_end = 32.0
		if not ten.begins_with("cay_") and not ten.begins_with("cuc_") and not ten.begins_with("chau"):
			n.visibility_range_end = 60.0
		if ten.begins_with("chau") or ten.begins_with("cuc_"):
			n.visibility_range_end = 70.0
		if ten.begins_with("xe_"):
			n.visibility_range_end = 95.0
		if not ten.begins_with("cay_") and tam.y < 1.0:
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if not (ten.begins_with("co_") or ten.begins_with("fern") or ten.begins_with("chau") or ten.begins_with("cuc_")) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(n)
	for d in j["dan"]:
		var t: Texture2D = load("res://textures/rieng/%s.png" % d[0])
		var c: Decal = Decal.new()
		c.texture_albedo = t
		c.size = Vector3(d[5], 0.24, d[6])
		var y: Vector3 = Vector3(d[4][0], d[4][1], d[4][2]).normalized()
		var x: Vector3 = Vector3.RIGHT if y.y > 0.9 else Vector3.UP.cross(y)
		c.basis = Basis(x, y, x.cross(y)).orthonormalized() * Basis(Vector3.UP, d[7])
		c.position = Vector3(d[1], d[2], d[3])
		c.normal_fade = 0.4
		c.upper_fade = 0.02
		c.lower_fade = 0.02
		c.distance_fade_enabled = true
		c.distance_fade_begin = 45.0
		c.distance_fade_length = 8.0
		add_child(c)


## Quán trà đá có bà bán nước: đồ đạc rời, do scripts/quan_tra.gd giữ
var quan_tra: QuanTra
var khach_choi: CanvasLayer
var dan: Dictionary = {}
const DO_QUAN: PackedStringArray = ["ban_tra_da", "ban_nhua_1", "ban_nhua_2", "ghe_thap_do", "ghe_thap_xanh", "o_che"]


func _dan() -> void:
	quan_tra = QuanTra.new()
	quan_tra.name = "QuanTra"
	add_child(quan_tra)
	quan_tra.dung(self)
	dan["ba_tra"] = quan_tra.ba
	khach_choi = preload("res://scripts/ngoi_quan.gd").new()
	add_child(khach_choi)
	khach_choi.dung(self)


func _cua_quan(d: Array) -> bool:          ## món thuộc quán trà đá (đã làm rời)
	return d[0] in DO_QUAN and d[1] > -21.6 and d[1] < -16.4 and d[3] > -14.3 and d[3] < -11.6


const VD: GDScript = preload("res://scripts/vat_lieu_do.gd")
const TAM_NHIN: Dictionary = {"tu_ao": 27.0, "ke_tv": 27.0, "tu_bep": 27.0, "ban_an": 27.0, "ban_tho": 27.0, "ban_hoc": 27.0, "giuong_doi": 27.0, "may_giat": 27.0, "ke_giay": 27.0, "sofa_ni": 27.0, "ban_nuoc": 27.0, "giay_khen": 27.0, "den_tran": 27.0, "den_tuyp": 27.0, "cc_pano": 100.0, "cc_kinh": 100.0, "cc_phang": 100.0, "cc_nhom": 100.0, "cc_cnc": 100.0, "cc_sat": 100.0, "ao_thun": 75.0, "ao_thun_in": 75.0, "ao_ba_lo": 75.0, "ao_so_mi": 75.0, "quan_dai": 75.0, "quan_dui": 75.0, "khan_tam": 75.0, "moc_tat": 45.0, "moc_treo": 25.0, "xe_so": 110.0, "xe_ga": 110.0, "ban_tra_da": 90.0, "o_che": 140.0, "thung_rac": 100.0, "thung_day": 100.0, "ghe_thap": 60.0, "ban_nhua_1": 60.0, "ban_nhua_2": 60.0}
var _luoi_rieng: Dictionary = {}


## Đồ chi tiết cao: mỗi cái một MeshInstance3D, engine tự gộp lệnh vẽ và tự chọn mức lưới theo khoảng cách.
func _dat_rieng(d: Array, goc: String) -> void:
	if not _luoi_rieng.has(goc):
		_luoi_rieng[goc] = _lay_luoi(goc)
	var m: Mesh = _luoi_rieng[goc]
	var n: MeshInstance3D = MeshInstance3D.new()
	n.mesh = m
	n.transform = Transform3D(Basis(Vector3.UP, d[4]).scaled(Vector3.ONE * float(d[5])), Vector3(d[1], d[2], d[3]))
	if VD.BIEN.has(d[0]):
		var doi: Dictionary = VD.BIEN[d[0]][1]
		for i in m.get_surface_count():
			var t: String = str((m.surface_get_material(i) as Material).get_meta("ten", ""))
			if doi.has(t):
				n.set_surface_override_material(i, kho.lay("", doi[t]))
	n.visibility_range_end = TAM_NHIN.get(goc, 45.0)
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	n.name = "%s_%d" % [d[0], get_child_count()]
	if d.size() > 6:
		n.set_instance_shader_parameter("trong_nha", 1.0)
		n.visibility_range_end = minf(n.visibility_range_end, 27.0)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if goc.begins_with("den_t"):
			chup_den.append(n)
	add_child(n)


func _lay_luoi(ten: String) -> Mesh:
	var g: Node = (load("res://models/do/%s.glb" % ten) as PackedScene).instantiate()
	var m: Mesh = (g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
	g.free()
	for i in m.get_surface_count():
		var v: Material = m.surface_get_material(i)
		var tv: String = v.resource_name.get_slice(".", 0) if v != null else ""
		var vk: Material = kho.lay("", tv) if tv != "" else null
		if vk != null:
			vk.set_meta("ten", tv)
			m.surface_set_material(i, vk)
		elif v != null and v.resource_name.get_slice(".", 0) == "LaCay":
			var s: ShaderMaterial = ShaderMaterial.new()
			s.shader = preload("res://shaders/la_cay.gdshader")
			var o: Array = []
			for d in JSON.parse_string(FileAccess.get_file_as_string("res://map/day_nha.json")):
				o.append(Vector4(d[0], d[1], d[2], d[3]))
			while o.size() < 16:
				o.append(Vector4.ZERO)
			s.set_shader_parameter("o_nha", o)
			s.set_shader_parameter("mau", load("res://textures/rieng/la.png"))
			s.set_shader_parameter("nhuom", Vector3(0.36, 0.50, 0.32) if ten == "cay_1" else Vector3(0.46, 0.56, 0.31))
			m.surface_set_material(i, s)
		elif v is BaseMaterial3D and (v as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
			(v as BaseMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	return m


## Mỗi phòng: đèn tuýp thật theo vị trí trong sơ đồ + một ReflectionProbe vừa khít phòng.
func _den() -> void:
	# bóng đèn dây tóc: ngõ, quán trà đá, bãi ve chai (toạ độ, độ sáng, tầm)
	var vm: StandardMaterial3D = StandardMaterial3D.new()
	vm.emission_enabled = true
	vm.emission = Color(1.0, 0.72, 0.38)
	vm.emission_energy_multiplier = 12.0
	var q: SphereMesh = SphereMesh.new()
	q.radius = 0.035
	q.height = 0.08
	q.material = vm
	for d in [[Vector3(-1.15, 3.1, -30.5), 1.5, 8.0], [Vector3(-1.1, 3.1, -5.0), 1.1, 7.0], [Vector3(-1.1, 3.1, 7.5), 1.1, 7.0], [Vector3(-20.05, 1.92, -12.25), 1.3, 5.5], [Vector3(-19.9, 2.35, -33.0), 1.2, 6.0]]:
		var o2: OmniLight3D = OmniLight3D.new()
		o2.position = d[0]
		o2.light_energy = d[1]
		o2.omni_range = d[2]
		o2.light_color = Color(1.0, 0.74, 0.43)
		o2.light_size = 0.04
		o2.shadow_enabled = true
		o2.distance_fade_enabled = true
		o2.distance_fade_begin = 32.0
		o2.distance_fade_shadow = 16.0
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = q
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o2.add_child(mi)
		add_child(o2)
		bong.append(o2)
	# đèn đường: chao đèn trên cột, chỉ sáng khi trời tối
	for p in khu[0]["den"]:
		var s: SpotLight3D = SpotLight3D.new()
		s.position = Vector3(p[0], float(p[1]) + 0.05, p[2])
		s.rotation_degrees.x = -90.0
		s.spot_range = 13.0
		s.spot_angle = 68.0
		s.spot_angle_attenuation = 0.7
		s.spot_attenuation = 0.9
		s.light_color = Color(1.0, 0.76, 0.46)
		s.light_size = 0.1
		s.light_volumetric_fog_energy = 1.6
		s.shadow_enabled = true
		s.distance_fade_enabled = true
		s.distance_fade_begin = 55.0
		s.distance_fade_length = 15.0
		s.distance_fade_shadow = 28.0
		add_child(s)
		den_pho.append(s)
	# ánh sáng trời hắt vào chỗ che kín (tầng trệt công trường)
	for p in [Vector3(4.5, 2.0, -3.5), Vector3(4.5, 2.0, 3.5), Vector3(10.5, 2.0, -3.5), Vector3(10.5, 2.0, 3.0)]:
		var h: OmniLight3D = OmniLight3D.new()
		h.position = p
		h.omni_range = 9.0
		h.omni_attenuation = 0.6
		h.light_energy = 0.22
		h.light_specular = 0.0
		h.light_color = Color(0.86, 0.92, 1.0)
		h.light_volumetric_fog_energy = 0.0
		h.set_meta("troi", true)
		add_child(h)
		hat_sang.append(h)
	for k in khu:
		if k["tran"] == null:
			continue
		for p in k["den"]:
			var l: OmniLight3D = OmniLight3D.new()
			l.position = Vector3(p[0], float(p[1]) - 0.1, p[2])
			l.omni_range = 5.5
			l.light_energy = 0.9
			l.light_color = Color(1.0, 0.96, 0.88)
			l.light_size = 0.12
			l.distance_fade_enabled = true
			l.distance_fade_begin = 17.0
			l.distance_fade_length = 5.0
			l.shadow_enabled = true
			l.distance_fade_shadow = 9.0
			den_nha.append(l)
			add_child(l)
		var o: Array = k["o"][0]
		var a: Vector3 = Vector3(o[0], 0.0, o[2])
		var b: Vector3 = Vector3(o[3], o[4], o[5])
		var r: ReflectionProbe = ReflectionProbe.new()
		r.position = (a + b) * 0.5
		r.size = (b - a)
		r.box_projection = true
		r.interior = true
		r.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		r.max_distance = 20.0
		add_child(r)


## Đặt giờ trong ngày (0..24): mặt trời, trời, đèn đường, cửa sổ sáng đèn, biển hiệu, độ nhạy mắt.
func dat_gio(h: float) -> void:
	gio = fposmod(h, 24.0)
	var goc: float = (gio - 6.0) / 12.0 * PI                 # 0 lúc 6 h, PI lúc 18 h
	var cao: float = sin(goc)                                # >0 ban ngày
	var ngay: float = smoothstep(-0.10, 0.22, cao)
	var hoang: float = clampf(1.0 - absf(cao - 0.03) / 0.30, 0.0, 1.0)
	hoang = hoang * hoang * (3.0 - 2.0 * hoang)
	var toi: float = 1.0 - smoothstep(-0.02, 0.16, cao)      # 1 khi cần bật đèn
	var ban_ngay: bool = cao > -0.04
	# nắng: sáng từ đông nam, chiều từ tây nam; đêm đổi thành trăng xanh yếu
	var do_cao: float = clampf(asin(clampf(cao, 0.0, 1.0)) * 0.62, 0.07, 1.2) if ban_ngay else 0.9
	var phuong: float = lerpf(-1.9, 1.9, clampf((gio - 6.0) / 12.0, 0.0, 1.0)) if ban_ngay else 0.6
	# phuong 0 = từ nam, âm = từ đông, dương = từ tây
	var tu: Vector3 = Vector3(-sin(phuong) * cos(do_cao), sin(do_cao), cos(phuong) * cos(do_cao))
	nang.look_at_from_position(Vector3.ZERO, -tu, Vector3.UP)
	if ban_ngay:
		nang.light_color = Color(1.0, 0.95, 0.86).lerp(Color(1.0, 0.56, 0.28), hoang)
		nang.light_energy = 1.75 * smoothstep(-0.04, 0.25, cao)
	else:
		nang.light_color = Color(0.55, 0.66, 1.0)
		nang.light_energy = 0.07 * smoothstep(0.04, 0.2, -cao)
	troi.set_shader_parameter("ngay", ngay)
	troi.set_shader_parameter("hoang", hoang * 0.92)
	troi.set_shader_parameter("huong_nang", tu)
	# xoay ảnh trời cho mặt trời trong ảnh trùng phương với nắng thật
	var az: float = atan2(tu.x, -tu.z)
	mt.environment.sky_rotation = Vector3(0, deg_to_rad(214.2) - az, 0) if ban_ngay else mt.environment.sky_rotation
	mt.environment.sdfgi_energy = lerpf(1.1, 2.0, ngay)
	RenderingServer.global_shader_parameter_set("sang_san", Color(0.30, 0.285, 0.265) * lerpf(0.05, 1.0, ngay))
	mt.environment.volumetric_fog_density = lerpf(0.009, 0.005, ngay)
	mt.environment.glow_intensity = lerpf(0.75, 0.35, ngay)
	ca.auto_exposure_scale = lerpf(0.15, 0.27, ngay)
	ca.auto_exposure_max_sensitivity = lerpf(620.0, 900.0, ngay)
	for b in bong:
		(b as Node3D).visible = toi > 0.02
	for s in den_pho:
		(s as SpotLight3D).visible = toi > 0.02
		(s as SpotLight3D).light_energy = 7.0 * toi
	for l in den_nha:
		(l as OmniLight3D).light_energy = lerpf(0.9, 0.75, toi)
	for h2 in hat_sang:
		(h2 as OmniLight3D).light_energy = 0.22 * ngay
	kho.dat_toi(toi, gio)
	cua.dat_gio(gio, toi, absf(gio - _gio_truoc) > 1.6)
	if quan_tra != null:
		quan_tra.dat_gio(gio, absf(gio - _gio_truoc) > 1.6)
	_gio_truoc = gio
	den_dan.dat(toi, gio)


func _giao_dien() -> void:
	var c: CanvasLayer = CanvasLayer.new()
	add_child(c)
	nhan = Label.new()
	nhan.position = Vector2(20, 14)
	nhan.add_theme_font_override("font", preload("res://scripts/giao_dien/kieu.gd").chu(600))
	nhan.add_theme_font_size_override("font_size", 15)
	nhan.add_theme_constant_override("outline_size", 5)
	nhan.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	c.add_child(nhan)
	so_do = TextureRect.new()
	so_do.set_anchors_preset(Control.PRESET_FULL_RECT)
	so_do.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	so_do.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	so_do.visible = false
	if ResourceLoader.exists("res://map/so_do.png"):
		so_do.texture = load("res://map/so_do.png")
	c.add_child(so_do)


func toi(ten: String) -> void:
	for i in diem.size():
		if diem[i]["ten"] == ten:
			_i = i
			_dat()


func _dat() -> void:
	var d: Dictionary = diem[_i]
	var p: Vector3 = Vector3(d["p"][0], d["p"][1], d["p"][2])
	var n: Vector3 = Vector3(d["nhin"][0], d["nhin"][1], d["nhin"][2])
	nguoi.dat(p, n)


## Khu vực chứa điểm p (dùng cho logic tình huống sau này).
func khu_tai(p: Vector3) -> Dictionary:
	for k in khu:
		if k["ma"] == "pho":
			continue
		for o in k["o"]:
			if p.x >= o[0] and p.x <= o[3] and p.z >= o[2] and p.z <= o[5] and p.y <= o[4] + 0.1:
				return k
	return khu[0]


func _process(_dt: float) -> void:
	nhan.text = "%s   %02d:%02d" % [khu_tai(nguoi.global_position)["ten"], int(gio), int(fmod(gio, 1.0) * 60.0)]


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_T:
				dat_gio(floorf(gio) + 1.0)
			KEY_M:
				so_do.visible = not so_do.visible
			KEY_BRACKETRIGHT:
				_i = (_i + 1) % diem.size()
				_dat()
			KEY_BRACKETLEFT:
				_i = (_i - 1 + diem.size()) % diem.size()
				_dat()
