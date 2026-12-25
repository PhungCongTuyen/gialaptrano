extends RefCounted
## Kho vật liệu: tên vật liệu trong map -> công thức PBR 2 lớp (Poly Haven, CC0).
## [lớp A, màu đích hoặc null, lớp B, độ phủ B, {tham số thêm}]

const P: String = "res://textures/ph/"
const CT: Dictionary = {
	"duong": ["asphalt_02", Color(0.33, 0.33, 0.34), "asphalt_04", 0.27, {"b_dich": Color(0.365, 0.36, 0.355), "ban": 0.75, "nham": 1.05}],
	"via_he": ["concrete_pavers", Color(0.50, 0.44, 0.40), "concrete_floor_02", 0.2, {"b_dich": Color(0.40, 0.38, 0.32), "ban": 0.85}],
	"bo_via": ["concrete_wall_006", Color(0.56, 0.55, 0.52), "", 0.0, {"ban": 0.8}],
	"be_tong": ["concrete_wall_006", Color(0.50, 0.49, 0.46), "worn_mossy_plasterwall", 0.09, {"ban": 0.6, "vet": 0.4, "chan": 0.5}],
	"dat": ["concrete_floor_02", Color(0.42, 0.34, 0.25), "", 0.0, {"ban": 0.9, "nham": 1.6}],
	"gang": ["rusty_metal_02", Color(0.23, 0.21, 0.2), "", 0.0, {"nham": 1.4, "kim": 0.4}],
	"tuong_vang": ["painted_plaster_wall", Color(0.86, 0.72, 0.42), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_kem": ["painted_plaster_wall", Color(0.86, 0.80, 0.66), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_trang": ["painted_plaster_wall", Color(0.88, 0.87, 0.83), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_xanh": ["painted_plaster_wall", Color(0.62, 0.76, 0.72), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_hong": ["painted_plaster_wall", Color(0.84, 0.66, 0.60), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_xam": ["painted_plaster_wall", Color(0.68, 0.68, 0.66), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_vang_cu": ["painted_plaster_wall", Color(0.76, 0.65, 0.42), "worn_mossy_plasterwall", 0.24, {"ban": 0.6, "vet": 0.9, "chan": 1.0}],
	"tuong_kem_cu": ["plastered_wall_03", Color(0.76, 0.71, 0.60), "grey_plaster_02", 0.2, {"ban": 0.5, "vet": 0.8, "chan": 1.0}],
	"tuong_xanh_cu": ["blue_plaster_weathered", Color(0.56, 0.66, 0.63), "damaged_plaster", 0.14, {"ban": 0.5, "vet": 0.8, "chan": 1.0}],
	"tuong_xam_cu": ["grey_plaster_02", Color(0.60, 0.59, 0.56), "worn_mossy_plasterwall", 0.2, {"ban": 0.5, "vet": 0.9, "chan": 1.0}],
	"tuong_la": ["painted_plaster_wall", Color(0.74, 0.80, 0.66), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_dao": ["painted_plaster_wall", Color(0.88, 0.73, 0.59), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_lam": ["painted_plaster_wall", Color(0.68, 0.77, 0.85), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"tuong_be": ["painted_plaster_wall", Color(0.80, 0.73, 0.62), "", 0.0, {"mono": 1.0, "ban": 0.20, "vet": 0.14, "chan": 0.35, "nor_manh": 0.5}],
	"cuon_xanh": ["painted_metal_shutter", Color(0.33, 0.50, 0.62), "", 0.0, {"mono": 1.0, "ban": 0.35, "chan": 0.4}],
	"cuon_kem": ["painted_metal_shutter", Color(0.78, 0.73, 0.61), "", 0.0, {"mono": 1.0, "ban": 0.35, "chan": 0.4}],
	"cuon_nau": ["painted_metal_shutter", Color(0.40, 0.29, 0.22), "", 0.0, {"mono": 1.0, "ban": 0.35, "chan": 0.4}],
	"cuon_ghi": ["painted_metal_shutter", Color(0.40, 0.42, 0.44), "", 0.0, {"mono": 1.0, "ban": 0.35, "chan": 0.4}],
	"tt_kem": ["painted_plaster_wall", Color(0.86, 0.82, 0.71), "", 0.0, {"trong": 1.0, "mono": 1.0, "ban": 0.12, "nor_manh": 0.4}],
	"tt_xanh": ["painted_plaster_wall", Color(0.72, 0.82, 0.78), "", 0.0, {"trong": 1.0, "mono": 1.0, "ban": 0.12, "nor_manh": 0.4}],
	"tt_trang": ["painted_plaster_wall", Color(0.88, 0.88, 0.85), "", 0.0, {"trong": 1.0, "mono": 1.0, "ban": 0.12, "nor_manh": 0.4}],
	"tt_hong": ["painted_plaster_wall", Color(0.86, 0.76, 0.69), "", 0.0, {"trong": 1.0, "mono": 1.0, "ban": 0.12, "nor_manh": 0.4}],
	"san_1": ["marble_01", Color(0.76, 0.69, 0.58), "", 0.0, {"trong": 1.0, "ban": 0.2, "nham": 0.5}],
	"san_2": ["floor_tiles_08", Color(0.52, 0.40, 0.33), "", 0.0, {"trong": 1.0, "ban": 0.2, "nham": 0.6}],
	"san_3": ["interior_tiles", Color(0.70, 0.64, 0.54), "", 0.0, {"trong": 1.0, "ban": 0.2, "nham": 0.6}],
	"san_4": ["floor_tiles_06", Color(0.60, 0.55, 0.50), "", 0.0, {"trong": 1.0, "ban": 0.2, "nham": 0.6}],
	"san_go": ["laminate_floor_02", Color(0.56, 0.41, 0.26), "", 0.0, {"trong": 1.0, "ban": 0.15}],
	"tuong_trong": ["painted_plaster_wall", Color(0.82, 0.79, 0.71), "plastered_wall_03", 0.1, {"b_dich": Color(0.70, 0.65, 0.55), "ban": 0.35, "chan": 0.45, "nen": 0.3}],
	"tran": ["painted_plaster_wall", Color(0.82, 0.81, 0.77), "", 0.0, {"ban": 0.4}],
	"phao": ["painted_plaster_wall", Color(0.80, 0.77, 0.70), "worn_mossy_plasterwall", 0.03, {"mono": 1.0, "ban": 0.35, "vet": 0.30, "nor_manh": 0.7}],
	"da": ["granite_tile", Color(0.38, 0.37, 0.36), "", 0.0, {"ban": 0.4, "nham": 0.7}],
	"gach_nen": ["marble_01", Color(0.74, 0.67, 0.56), "", 0.0, {"ban": 0.45, "nham": 0.55}],
	"gach_men": ["long_white_tiles", Color(0.86, 0.87, 0.85), "", 0.0, {"ban": 0.3, "chan": 0.3, "nen": 0.3}],
	"gach_do": ["large_red_bricks", null, "worn_mossy_plasterwall", 0.16, {"ban": 0.6, "chan": 0.8}],
	"go": ["laminate_floor_02", Color(0.55, 0.40, 0.25), "", 0.0, {"ban": 0.4}],
	"go_do": ["dark_wood", Color(0.33, 0.16, 0.09), "", 0.0, {"ban": 0.4, "nham": 0.6}],
	"cua_go": ["wood_cabinet_worn_long", Color(0.43, 0.27, 0.16), "", 0.0, {"ban": 0.5, "nham": 0.85}],
	"khung_cua": ["wood_cabinet_worn_long", Color(0.36, 0.23, 0.14), "", 0.0, {"ban": 0.4, "nham": 0.8}],
	"cua_sat": ["green_metal_rust", Color(0.27, 0.38, 0.35), "rusty_metal_02", 0.1, {"ban": 0.5, "chan": 0.6}],
	"cua_nhom": ["blue_metal_plate", Color(0.66, 0.68, 0.69), "", 0.0, {"mono": 1.0, "ban": 0.3, "nham": 1.4, "kim": 0.5}],
	"cua_cuon": ["painted_metal_shutter", Color(0.55, 0.57, 0.58), "rusty_metal_shutter", 0.05, {"ban": 0.4, "chan": 0.5}],
	"kim_loai": ["blue_metal_plate", Color(0.55, 0.56, 0.57), "", 0.0, {"mono": 1.0, "ban": 0.4, "nham": 1.5, "kim": 0.7}],
	"inox": ["blue_metal_plate", Color(0.72, 0.73, 0.74), "", 0.0, {"mono": 1.0, "ban": 0.4, "nham": 1.1, "kim": 1.0, "nor_manh": 0.3}],
	"sat": ["blue_metal_plate", Color(0.19, 0.25, 0.23), "rusty_metal_02", 0.06, {"mono": 1.0, "ban": 0.5, "nham": 1.7}],
	"son_sat_den": ["blue_metal_plate", Color(0.13, 0.14, 0.14), "rusty_metal_02", 0.05, {"mono": 1.0, "ban": 0.5, "nham": 1.5}],
	"son_sat_xanh": ["blue_metal_plate", Color(0.20, 0.42, 0.38), "rusty_metal_02", 0.05, {"mono": 1.0, "ban": 0.5, "nham": 1.5}],
	"son_sat_trang": ["blue_metal_plate", Color(0.72, 0.71, 0.66), "rusty_metal_02", 0.05, {"mono": 1.0, "ban": 0.5, "nham": 1.5}],
	"son_sat_nau": ["blue_metal_plate", Color(0.30, 0.18, 0.12), "rusty_metal_02", 0.05, {"mono": 1.0, "ban": 0.5, "nham": 1.5}],
	"chop_xanh": ["wood_cabinet_worn_long", Color(0.17, 0.37, 0.31), "", 0.0, {"mono": 1.0, "ban": 0.6, "nham": 0.9}],
	"chop_nau": ["wood_cabinet_worn_long", Color(0.36, 0.22, 0.14), "", 0.0, {"mono": 1.0, "ban": 0.6, "nham": 0.9}],
	"chop_kem": ["wood_cabinet_worn_long", Color(0.68, 0.62, 0.49), "", 0.0, {"mono": 1.0, "ban": 0.6, "nham": 0.9}],
	"sat_gi": ["rusty_corrugated_iron", Color(0.40, 0.23, 0.14), "", 0.0, {}],
	"mai_ton": ["corrugated_iron_02", Color(0.42, 0.50, 0.54), "rusty_corrugated_iron", 0.12, {"ban": 0.5}],
	"ton_rao": ["worn_corrugated_iron", Color(0.36, 0.44, 0.40), "rusty_corrugated_iron", 0.2, {"mono": 1.0, "ban": 0.6, "chan": 0.9}],
	"ton_gi": ["rusty_corrugated_iron", null, "worn_corrugated_iron", 0.25, {"ban": 0.6}],
	"bat": ["painted_plaster_wall", Color(0.22, 0.34, 0.30), "", 0.0, {"mono": 1.0, "ban": 0.9, "nor_manh": 0.3, "nham": 1.1}],
	"bien_hieu": ["blue_metal_plate", Color(0.60, 0.09, 0.07), "", 0.0, {"mono": 1.0, "ban": 0.45, "nham": 1.6}],
	"nhua": ["plastered_wall_03", Color(0.76, 0.75, 0.71), "", 0.0, {"mono": 1.0, "ban": 0.35, "nor_manh": 0.15, "nham": 0.5}],
	"nhua_do": ["plastered_wall_03", Color(0.66, 0.10, 0.07), "", 0.0, {"mono": 1.0, "ban": 0.4, "nor_manh": 0.15, "nham": 0.45}],
	"nhua_xanh": ["plastered_wall_03", Color(0.10, 0.28, 0.55), "", 0.0, {"mono": 1.0, "ban": 0.4, "nor_manh": 0.15, "nham": 0.45}],
	"nhua_xanhnhat": ["plastered_wall_03", Color(0.60, 0.72, 0.78), "", 0.0, {"mono": 1.0, "ban": 0.35, "nor_manh": 0.15, "nham": 0.45}],
	"nhua_xanhla": ["plastered_wall_03", Color(0.08, 0.30, 0.15), "", 0.0, {"mono": 1.0, "ban": 0.7, "nor_manh": 0.2, "nham": 0.55}],
	"nhua_cam": ["plastered_wall_03", Color(0.76, 0.32, 0.07), "", 0.0, {"mono": 1.0, "ban": 0.7, "nor_manh": 0.2, "nham": 0.55}],
	"nhua_den": ["plastered_wall_03", Color(0.09, 0.09, 0.10), "", 0.0, {"mono": 1.0, "ban": 0.4, "nor_manh": 0.2, "nham": 0.55}],
	"vai": ["painted_plaster_wall", Color(0.60, 0.56, 0.50), "", 0.0, {"mono": 1.0, "ban": 0.3, "nor_manh": 0.4, "nham": 1.3}],
	"vai_dam": ["painted_plaster_wall", Color(0.25, 0.20, 0.17), "", 0.0, {"mono": 1.0, "ban": 0.4, "nor_manh": 0.4, "nham": 1.2}],
	"vai_do": ["painted_plaster_wall", Color(0.45, 0.07, 0.08), "", 0.0, {"mono": 1.0, "ban": 0.3, "nor_manh": 0.3, "nham": 1.3}],
	"bia": ["painted_plaster_wall", Color(0.55, 0.45, 0.33), "", 0.0, {"mono": 1.0, "ban": 0.6, "nor_manh": 0.3}],
	"giay": ["painted_plaster_wall", Color(0.84, 0.83, 0.78), "", 0.0, {"mono": 1.0, "ban": 0.35, "nor_manh": 0.2}],
	"ni_xanh": ["painted_plaster_wall", Color(0.09, 0.30, 0.19), "", 0.0, {"mono": 1.0, "ban": 0.3, "nor_manh": 0.15, "nham": 1.4}],
	"ni_do": ["painted_plaster_wall", Color(0.45, 0.06, 0.07), "", 0.0, {"mono": 1.0, "ban": 0.3, "nor_manh": 0.15, "nham": 1.2}],
	"rao_chan": ["blue_metal_plate", Color(0.80, 0.33, 0.08), "rusty_metal_02", 0.12, {"mono": 1.0, "ban": 0.6, "nham": 1.6}],
	"vang": ["blue_metal_plate", Color(0.86, 0.64, 0.22), "", 0.0, {"mono": 1.0, "nham": 0.9, "kim": 1.0, "nor_manh": 0.2}],
}
## Riêng từng nơi: chân tường sơn màu kiểu nhà cũ, nền gạch khác.
const RIENG: Dictionary = {
	"phong_tro/tuong_trong": {"son_cao": 1.35, "son_mau": Color(0.52, 0.62, 0.57), "ban": 0.6, "chan": 0.8, "b_phu": 0.2},
	"nha_ba_nam/tuong_trong": {"a_dich": Color(0.80, 0.77, 0.62), "ban": 0.45},
	"bida/tuong_trong": {"son_cao": 1.4, "son_mau": Color(0.40, 0.48, 0.45), "ban": 0.6},
	"nha_chu_no/tuong_trong": {"a_dich": Color(0.70, 0.68, 0.60), "ban": 0.6},
	"quan_pho/tuong_trong": {"a_dich": Color(0.80, 0.77, 0.67), "ban": 0.55},
	"quan_com/tuong_trong": {"a_dich": Color(0.72, 0.79, 0.72), "ban": 0.55},
	"quan_pho/gach_nen": {"a": "floor_tiles_08", "a_dich": Color(0.50, 0.38, 0.31)},
	"quan_com/gach_nen": {"a": "interior_tiles", "a_dich": Color(0.66, 0.60, 0.50)},
	"nha_ba_nam/gach_nen": {"a": "gach_bong"},
	"tiem_vang/tuong_trong": {"a_dich": Color(0.88, 0.85, 0.78), "ban": 0.12, "chan": 0.1, "b_phu": 0.0},
	"tiem_vang/da": {"a": "marble_01", "a_dich": Color(0.82, 0.77, 0.68), "nham": 0.4, "ban": 0.2},
	"linh_kien/tuong_trong": {"a_dich": Color(0.86, 0.86, 0.84), "ban": 0.15, "chan": 0.2, "b_phu": 0.02},
	"sieu_thi/tuong_trong": {"a_dich": Color(0.87, 0.88, 0.87), "ban": 0.12, "chan": 0.15, "b_phu": 0.0},
	"sieu_thi/tran": {"a_dich": Color(0.88, 0.88, 0.87), "ban": 0.12},
	"tiem_vang/tran": {"a_dich": Color(0.88, 0.87, 0.84), "ban": 0.12},
	"nha_cho_thue/tuong_trong": {"a_dich": Color(0.86, 0.84, 0.78), "ban": 0.18, "chan": 0.2, "b_phu": 0.03},
	"bida/gach_nen": {"a": "terrazzo_tiles", "a_dich": Color(0.52, 0.46, 0.40)},
	"nha_chu_no/gach_nen": {"a": "floor_tiles_06", "a_dich": Color(0.55, 0.50, 0.46)},
}
var ts: Dictionary
var nhieu: NoiseTexture2D
var kho: Dictionary = {}


func _init() -> void:
	ts = JSON.parse_string(FileAccess.get_file_as_string("res://textures/ph/thong_so.json"))
	nhieu = null


func _anh(a: String, k: String) -> Texture2D:
	if a == "gach_bong":
		return load("res://textures/rieng/gach_bong_%s.jpg" % k)
	return load(P + a + "_" + k + ".jpg")


func _nhuom(a: String, dich: Variant, mono: bool = false) -> Vector3:
	if dich == null or not ts.has(a):
		return Vector3.ONE
	var l: Color = (dich as Color).srgb_to_linear()
	var t: Array = ts[a]["tb"]
	if mono:
		var y: float = 0.2126 * t[0] + 0.7152 * t[1] + 0.0722 * t[2]
		return Vector3(l.r, l.g, l.b) / y
	return Vector3(l.r / t[0], l.g / t[1], l.b / t[2])


func _tl(a: String) -> Vector2:
	if a == "gach_bong":
		return Vector2(2.5, 2.5)
	return Vector2(1.0 / float(ts[a]["co"][0]), 1.0 / float(ts[a]["co"][1]))


## Trời tối dần (0..1): bật đèn trong cửa sổ, đèn đường, biển hiệu.
func dat_toi(toi: float, gio: float) -> void:
	var khuya: float = clampf((gio - 21.0) / 3.0, 0.0, 1.0) if gio > 12.0 else 1.0
	if kho.has("kinh_toi"):
		(kho["kinh_toi"] as ShaderMaterial).set_shader_parameter("toi", toi)
		(kho["kinh_toi"] as ShaderMaterial).set_shader_parameter("ti_le", lerpf(0.55, 0.12, khuya))
	if kho.has("den_duong"):
		var d: StandardMaterial3D = kho["den_duong"]
		d.emission_enabled = toi > 0.02
		d.emission = Color(1.0, 0.76, 0.46)
		d.emission_energy_multiplier = 9.0 * toi
	if kho.has("chu_bien"):
		(kho["chu_bien"] as StandardMaterial3D).emission_energy_multiplier = lerpf(0.25, 2.2, toi)


func lay(khu: String, ten: String) -> Material:
	if ten == "kinh_toi" and not kho.has(ten):
		var c: ShaderMaterial = ShaderMaterial.new()
		c.shader = preload("res://shaders/cua_so.gdshader")
		kho[ten] = c
	if ten == "den_nha" and not kho.has(ten):
		var dn: ShaderMaterial = ShaderMaterial.new()
		dn.shader = preload("res://shaders/den_nha.gdshader")
		kho[ten] = dn
	if khu.begins_with("nt") and ten == "tran":
		ten = "tt_trang"
	var rg: Dictionary = RIENG.get(khu + "/" + ten, {})
	var k: String = khu + "/" + ten if not rg.is_empty() else ten
	if kho.has(k):
		return kho[k]
	var m: Material = _do_vat(ten)
	if m == null:
		m = _tron(ten)
	if m == null:
		if ten == "gach_bong":
			m = _hai_lop("gach_bong", null, "", 0.0, {"ban": 0.4}, rg)
		elif CT.has(ten):
			var c: Array = CT[ten]
			m = _hai_lop(c[0], c[1], c[2], c[3], c[4], rg)
	kho[k] = m
	return m


func _hai_lop(a: String, dich: Variant, b: String, phu: float, them: Dictionary, rg: Dictionary) -> ShaderMaterial:
	var t: Dictionary = them.duplicate()
	t.merge(rg, true)
	if t.has("a"):
		a = t["a"]
		dich = null
	dich = t.get("a_dich", dich)
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/be_mat.gdshader")
	for k in ["mau", "nor", "arm"]:
		m.set_shader_parameter("a_" + k, _anh(a, k))
		if b != "":
			m.set_shader_parameter("b_" + k, _anh(b, k))
	m.set_shader_parameter("a_tl", _tl(a))
	m.set_shader_parameter("a_nhuom", _nhuom(a, dich, t.has("mono")))
	m.set_shader_parameter("nhieu", load("res://textures/rieng/nhieu.png"))
	if b != "":
		m.set_shader_parameter("b_tl", _tl(b))
		m.set_shader_parameter("b_nhuom", _nhuom(b, t.get("b_dich")))
		m.set_shader_parameter("b_phu", phu)
	for k in ["mono", "ban", "vet", "chan", "nen", "nham", "kim", "nor_manh", "trong", "son_cao", "son_mau", "b_phu"]:
		if t.has(k) and (k != "b_phu" or b != ""):
			m.set_shader_parameter(k, t[k])
	return m


const VD: GDScript = preload("res://scripts/vat_lieu_do.gd")


func _do_vat(ten: String) -> ShaderMaterial:
	if not VD.DO.has(ten) and not VD.ANH.has(ten):
		return null
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = preload("res://shaders/do_vat.gdshader")
	m.set_shader_parameter("nhieu", load("res://textures/rieng/nhieu.png"))
	if VD.ANH.has(ten):
		var a: Array = VD.ANH[ten]
		m.set_shader_parameter("co_anh", true)
		m.set_shader_parameter("anh", load("res://textures/rieng/%s.jpg" % a[0]))
		m.set_shader_parameter("nham", a[1])
		m.set_shader_parameter("bong", a[2])
		m.set_shader_parameter("van", a[3])
		m.set_shader_parameter("tl_anh", a[4])
		m.set_shader_parameter("ban", 0.12)
		m.set_shader_parameter("bui", 0.05)
		return m
	var c: Array = VD.DO[ten]
	m.set_shader_parameter("mau", c[0])
	m.set_shader_parameter("nham", c[1])
	m.set_shader_parameter("kim", c[2])
	m.set_shader_parameter("bong", c[3])
	m.set_shader_parameter("ban", c[4])
	m.set_shader_parameter("bui", c[5])
	m.set_shader_parameter("van", c[6])
	if c.size() > 7:
		m.set_shader_parameter("bun", c[7])
		m.set_shader_parameter("vet", c[8])
	return m


## Vật liệu trơn: kính, sứ, màn hình, sơn xe, đèn, dây.
func _tron(ten: String) -> Material:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	match ten:
		"kinh":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.62, 0.70, 0.68, 0.13)
			m.roughness = 0.04
			m.metallic_specular = 0.7
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"kinh_xe":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.60, 0.66, 0.65, 0.09)
			m.roughness = 0.05
			m.metallic_specular = 0.55
		"kinh_canh":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(0.50, 0.62, 0.60, 0.30)
			m.roughness = 0.04
			m.metallic_specular = 0.85
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"kinh_mo":
			m.albedo_color = Color(0.62, 0.70, 0.68)
			m.roughness = 0.38
			m.metallic_specular = 0.6
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"man_hinh":
			m.albedo_color = Color(0.015, 0.015, 0.02)
			m.roughness = 0.12
		"su":
			m.albedo_color = Color(0.86, 0.87, 0.86)
			m.roughness = 0.14
		"den":
			m.albedo_color = Color(1, 1, 1)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.97, 0.9)
			m.emission_energy_multiplier = 5.0
		"den_duong":
			m.albedo_color = Color(0.8, 0.8, 0.78)
			m.roughness = 0.3
		"chu_bien":
			m.albedo_color = Color(0.95, 0.83, 0.36)
			m.emission_enabled = true
			m.emission = Color(0.9, 0.7, 0.25)
			m.emission_energy_multiplier = 0.25
			m.roughness = 0.4
		"day_dien", "cao_su":
			m.albedo_color = Color(0.035, 0.035, 0.037)
			m.roughness = 0.75
		"son_do", "son_den", "son_trang", "son_xanh":
			m.albedo_color = {"son_do": Color(0.5, 0.04, 0.04), "son_den": Color(0.03, 0.03, 0.035), "son_trang": Color(0.8, 0.8, 0.78), "son_xanh": Color(0.05, 0.13, 0.33)}[ten]
			m.roughness = 0.35
			m.clearcoat_enabled = true
			m.clearcoat = 0.8
			m.clearcoat_roughness = 0.12
		_:
			return null
	return m
