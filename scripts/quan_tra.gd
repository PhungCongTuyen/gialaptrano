class_name QuanTra
extends Node3D
## Quán trà đá của bà: đồ đạc rời, bà pha trà, đem ra bàn khách, thu cốc về rửa, sáng dọn ra, tối dọn vào.
## Gọi món: goi(chỗ, "tra" | "ngot"). Khách uống xong: uong_xong(chỗ). Giờ: dat_gio(h) (nhảy xa thì bày sẵn, nhích ít thì bà tự làm).

signal da_dat(cho: int)          ## bà vừa đặt đồ uống xuống trước mặt khách
signal loi(cau: String)

const D0: float = 0.15           ## mặt vỉa hè
const NEN: float = 0.30          ## nền nhà
const MB: float = 0.61           ## mặt bàn gỗ
const GIO_MO: float = 5.5
const GIO_DONG: float = 21.5
const GHE_BA: Vector3 = Vector3(-20.3, D0, -11.87)
const LAM: float = PI                                      ## hướng ngồi làm việc (nhìn ra đường)
const RA: float = PI - 0.42                                ## lúc đứng lên / ngồi xuống người hơi quay sang phải, phía lối ra
const CHO_PHA: Vector3 = Vector3(-20.13, MB, -12.43)
const CHO_KHAN: Vector3 = Vector3(-20.035, MB, -12.56)
const YAW_ROT: float = 4.71                                ## hướng vòi ấm khi rót: sang trái
const CUA: Vector3 = Vector3(-17.35, NEN, -10.02)
const DE_O: Vector3 = Vector3(-19.33, D0, -13.30)
const TRONG: Vector3 = Vector3(-16.55, NEN, -7.95)          ## chỗ bà đứng khi quán nghỉ
const BAN: Array = [[Vector3(-18.75, D0, -12.25), 0.015], [Vector3(-17.45, D0, -12.75), 0.117]]
## ghế khách: [bàn, vị trí, xoay, màu]
const GHE: Array = [
	[0, Vector3(-19.25, D0, -12.29), 1.042, "do"], [0, Vector3(-18.23, D0, -12.27), 3.254, "xanh"], [0, Vector3(-18.72, D0, -12.78), 6.268, "do"],
	[1, Vector3(-17.96, D0, -12.80), 0.529, "xanh"], [1, Vector3(-16.95, D0, -12.69), 5.668, "do"], [1, Vector3(-17.45, D0, -13.27), 3.579, "do"], [1, Vector3(-17.41, D0, -12.21), 0.374, "xanh"]]
const DUNG_BAN: Array = [Vector3(-18.75, D0, -11.72), Vector3(-17.84, D0, -12.36)]      ## chỗ bà đứng khi bưng tới bàn
const CHONG: Vector3 = Vector3(-21.32, D0, -12.72)
const NAC_GHE: float = 0.052
const MAU_NGOT: Array = [Color(0.95, 0.42, 0.05), Color(0.10, 0.035, 0.02), Color(0.55, 0.78, 0.20)]
const CHU: Dictionary = {
	"moi": ["Cháu ngồi xuống đây cho mát.", "Uống gì nào cháu ơi?"], "tra": ["Có ngay đây.", "Đợi bà tí nhé."], "ngot": ["Có ngay, chai này mát lắm."],
	"dat_tra": ["Trà đá của cháu đây.", "Mời cháu uống nước."], "dat_ngot": ["Nước của cháu đây."], "don": ["Bà xin cái cốc nhé.", "Để bà dọn cho."], "nghi": ["Thôi, nghỉ sớm vậy."],
}

const QUAY_AM: float = -0.75                               ## xoay ghế sang phải để lấy ấm
const QUAY_DA: float = 0.15                                ## xoay ghế sang trái để xúc đá
const QUAY_THAU: float = 0.10
const Y_XUC: float = 2.95                                   ## lòng muôi hướng ra xa người khi xúc
const Y_DO: float = 0.98                                    ## và hướng sang phải khi đổ vào cốc
var MUOI_NGHI: Transform3D = _muoi_o(Y_XUC, 0.80, Vector3(0, 0.178, 0.0))


static func _muoi_o(y: float, g: float, p: Vector3) -> Transform3D:          ## muôi hướng y, chúc g, lòng muôi ở p
	var q: Basis = Basis(Vector3.UP, y) * Basis(Vector3.RIGHT, g)
	return Transform3D(q, p - q * Vector3(0, -0.020, 0.112))


const MIENG: Vector3 = Vector3(-0.80, 0, -0.45)              ## miệng cốc ngả về phía tay phải khi rửa (hệ người)
var dang: String = ""                     ## đang làm gì (để soi lỗi)
var bd: Node3D
var ba: NguoiDong
var mon: Dictionary = {}                  ## tên -> Node3D
var chuyen_do: Dictionary = {}            ## tên -> số liệu bưng bê
var coc: Array = []                       ## {n, tra, da, muc, o (ô trên khay, -1 = đang dùng)}
var chai: Array = []                      ## {n, nuoc, muc, loai, o, het, nap}
var ghe_do: Array = []                    ## 14 ghế: 0-6 ghế khách, 7 ghế bà, 8 kê thau, 9 kê giỏ ấm, 10-13 để dành
var khach: Array = []                     ## theo chỗ: {tt: "" | "goi" | "co" | "xong", mon, vat}
var hang_doi: Array = []
var trang: String = ""                    ## "mo", "dong", "bay", "don"
var _doi: int = 0                         ## tăng lên là mọi việc đang làm phải bỏ
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _luoi: AStarGrid2D
var canh_l: Node3D
var canh_r: Node3D
var o_mo: float = 1.0
var _voi: MeshInstance3D
var _rot: Dictionary = {}
var _ban_tay: Array = []


# ================================================================ dựng
func dung(b: Node3D) -> void:
	bd = b
	_rng.seed = 77
	var va: Node = bd.find_child("va_tra_da", true, false)
	if va != null:
		va.get_parent().remove_child(va)
		va.free()
	for n in ["ban", "gio", "am", "khay", "hang", "ket", "thau", "xo_da", "muoi", "khan", "khay_1", "khay_2", "o_de", "o"]:
		mon[n] = _tao("qt_" + n)
	for i in 2:
		mon["ban_%d" % i] = _tao("qt_ban_nhua")
	_dung_khan()
	_va(mon["ban"], Vector3(1.05, 0.62, 0.60), 0.31)
	_va(mon["ban_0"], Vector3(0.52, 0.44, 0.52), 0.22)
	_va(mon["ban_1"], Vector3(0.52, 0.44, 0.52), 0.22)
	_va(mon["o_de"], Vector3(0.30, 0.9, 0.30), 0.45)
	mon["o_de"].position = DE_O
	for m in ["o", "ban", "ban_0", "ban_1"]:
		for x in mon[m].find_children("*", "MeshInstance3D", true, false):
			x.visibility_range_end = 95.0
	for i in 14:
		var g: Node3D = _tao("ghe_thap", {"nhua_ghe": "nhua_ghe_" + (GHE[i][3] if i < 7 else ["xanh", "do", "do", "do", "xanh", "do", "do"][i - 7])})
		_va(g, Vector3(0.28, 0.27, 0.28), 0.135)
		ghe_do.append(g)
	for i in 10:
		var c: Node3D = _tao("qt_coc")
		var vt: ShaderMaterial = ShaderMaterial.new()
		vt.shader = preload("res://shaders/coc.gdshader")
		vt.render_priority = 2                 # vẽ sau mặt nước trong chậu
		(c.get_child(0) as MeshInstance3D).material_override = vt
		var t: MeshInstance3D = _nuoc(Color(0.66, 0.38, 0.10), 1.0)
		var d: Node3D = _tao("qt_da")
		d.reparent(c, false)
		c.add_child(t)
		coc.append({"n": c, "tra": t, "da": d, "muc": 0.0, "co_da": false, "o": i, "r0": 0.0245, "r1": 0.0315, "day": 0.011, "cao": 0.082})
	for i in 12:
		var l: int = i % 3
		var c: Node3D = _tao("qt_chai_%d" % (l + 1))
		var t: MeshInstance3D = _nuoc(MAU_NGOT[l], 0.86 if l != 1 else 0.96)
		c.add_child(t)
		var np: Node3D = _tao("qt_nap")
		np.reparent(c, false)
		np.position.y = 0.206
		chai.append({"n": c, "tra": t, "muc": 1.0, "o": i, "het": false, "nap": np, "r0": 0.0285, "r1": 0.0285, "day": 0.006, "cao": 0.150})
	for i in GHE.size():
		khach.append({"tt": "", "mon": "", "vat": {}})
	var nt: MeshInstance3D = _nuoc(Color(0.62, 0.70, 0.72), 0.34)
	(nt.mesh as CylinderMesh).top_radius = 0.168
	(nt.mesh as CylinderMesh).bottom_radius = 0.140
	(nt.mesh as CylinderMesh).height = 0.066
	nt.position.y = 0.042
	nt.visible = true
	mon["thau"].add_child(nt)
	_voi = MeshInstance3D.new()
	var cv: CylinderMesh = CylinderMesh.new()
	cv.top_radius = 0.0042
	cv.bottom_radius = 0.0028
	cv.height = 1.0
	cv.radial_segments = 10
	_voi.mesh = cv
	_voi.material_override = _vl_nuoc(Color(0.68, 0.40, 0.12), 1.0)
	_voi.visible = false
	add_child(_voi)
	_cua()
	_khai_bao()
	_cho_vat(0)
	ba = NguoiDong.new()
	ba.name = "ba_tra"
	add_child(ba)
	ba.cao_dat = func(p: Vector3) -> float: return cao_nen(p)
	ba.ne_mep = _ne_mep
	ba.dung("ba_tra")
	ba.nen_cx = ["vui", 0.35]
	ba.cam_xuc("vui", 0.35)
	ba.chu_y = bd.nguoi
	_ban_tay = [ba.tay["l"], ba.tay["r"]]


const MEP: float = -10.145            ## mép ngưỡng cửa
const MEP_BAC: float = -10.465        ## mép bậc thềm
const BAC_X: Array = [-18.07, -16.63]          ## bậc chỉ có trước cửa
static func cao_nen(p: Vector3) -> float:
	return NEN if p.z > MEP else (0.285 if p.z > MEP_BAC and p.x > BAC_X[0] and p.x < BAC_X[1] else D0)


## Bàn chân (p: khớp ngón cái, y: hướng) phải nằm trọn trên một bậc: mũi được thò ra khỏi mép, gót và mũi không cắm vào bậc cao hơn
static func _ne_mep(p: Vector3, y: float) -> Vector3:
	if p.z < -11.0 or p.z > -9.8:
		return p
	var hx: float = sin(y)
	var toi_x: float = maxf(0.080 * hx, -0.180 * hx) + 0.045          # bàn chân vươn về phía x lớn
	var lui_x: float = maxf(-0.080 * hx, 0.180 * hx) + 0.045
	if p.x + toi_x < BAC_X[0] or p.x - lui_x > BAC_X[1]:
		return p
	var h: float = cos(y)
	var cao: float = maxf(0.080 * h, -0.180 * h) + 0.045 * absf(hx)          # phần bàn chân vươn về phía trong nhà
	var nhat: float = 9.0
	var kq: Vector3 = p
	for v in [[MEP + 0.005, 9.0], [MEP_BAC + 0.015, MEP - cao - 0.005], [-99.0, MEP_BAC - cao - 0.010]]:
		if v[0] > v[1]:
			continue
		var z: float = clampf(p.z, v[0], v[1])
		if absf(z - p.z) < nhat:
			nhat = absf(z - p.z)
			kq = Vector3(p.x, p.y, z)
	if p.z > MEP_BAC - cao - 0.010 and p.z < MEP:          # bước xuống ở cạnh bên của bậc
		for x in [BAC_X[0] - toi_x - 0.01, BAC_X[1] + lui_x + 0.01]:
			if absf(x - p.x) < nhat and (x < BAC_X[0]) == (p.x < (BAC_X[0] + BAC_X[1]) * 0.5):
				nhat = absf(x - p.x)
				kq = Vector3(x, p.y, p.z)
	return kq


func _tao(ten: String, doi: Dictionary = {}) -> Node3D:
	var g: Node3D = Node3D.new()
	var m: MeshInstance3D = MeshInstance3D.new()
	if not bd._luoi_rieng.has(ten):
		bd._luoi_rieng[ten] = bd._lay_luoi(ten)
	m.mesh = bd._luoi_rieng[ten]
	for i in m.mesh.get_surface_count():
		var v: Material = m.mesh.surface_get_material(i)
		var t: String = str(v.get_meta("ten", "")) if v != null else ""
		if doi.has(t):
			m.set_surface_override_material(i, bd.kho.lay("", doi[t]))
	m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	m.visibility_range_end = 40.0
	g.name = ten
	g.set_meta("mau", ten)
	g.add_child(m)
	add_child(g)
	return g


func _vl_nuoc(c: Color, a: float) -> StandardMaterial3D:
	var v: StandardMaterial3D = StandardMaterial3D.new()
	v.albedo_color = Color(c.r, c.g, c.b, a)
	if a < 0.5:              # nước trong cốc, chai phải là chất đặc: nằm sau lớp thuỷ tinh trong suốt mới hiện được
		v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	v.roughness = 0.05
	v.metallic_specular = 0.5
	return v


func _nuoc(c: Color, a: float) -> MeshInstance3D:
	var m: MeshInstance3D = MeshInstance3D.new()
	var cy: CylinderMesh = CylinderMesh.new()
	cy.radial_segments = 24
	cy.rings = 1
	m.mesh = cy
	m.material_override = _vl_nuoc(c, a)
	m.visible = false
	m.visibility_range_end = 18.0
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


func _va(n: Node3D, kt: Vector3, y: float) -> void:
	var b: StaticBody3D = StaticBody3D.new()
	var c: CollisionShape3D = CollisionShape3D.new()
	var h: BoxShape3D = BoxShape3D.new()
	h.size = kt
	c.shape = h
	c.position.y = y
	b.name = "Va"
	b.add_child(c)
	n.add_child(b)


func _cham(n: Node3D, co: bool) -> void:
	for b in n.find_children("Va", "StaticBody3D", true, false):
		(b as StaticBody3D).collision_layer = 1 if co else 0


## Mức nước trong cốc / chai: 0..1
func muc(v: Dictionary, m: float) -> void:
	v["muc"] = clampf(m, 0.0, 1.0)
	var t: MeshInstance3D = v["tra"]
	t.visible = m > 0.015
	if t.visible:
		var cy: CylinderMesh = t.mesh
		cy.height = maxf(0.002, v["cao"] * m)
		cy.bottom_radius = v["r0"]
		cy.top_radius = lerpf(v["r0"], v["r1"], m)
		t.position.y = v["day"] + cy.height * 0.5
	if v.has("da"):
		v["da"].visible = v["co_da"]
		v["da"].position.y = maxf(0.010, v["day"] + v["cao"] * m - 0.030)


func _cua() -> void:
	for n in bd.get_children():
		if n is MeshInstance3D and String(n.name).begins_with("cc_kinh__sc_trang") and (n as Node3D).position.distance_to(CUA) < 0.3:
			n.queue_free()
	var g: Node3D = Node3D.new()
	add_child(g)
	g.position = CUA
	g.rotation.y = PI
	canh_l = _tao("qt_canh_l", {"son_canh": "sc_trang"})
	canh_r = _tao("qt_canh_r", {"son_canh": "sc_trang"})
	canh_l.reparent(g, false)
	canh_r.reparent(g, false)
	canh_l.position = Vector3(-0.55, 0, 0)
	canh_r.position = Vector3(0.55, 0, 0)
	for m in [canh_l, canh_r]:
		(m.get_child(0) as MeshInstance3D).visibility_range_end = 60.0


# ================================================================ số liệu: chỗ ban ngày, chỗ ban đêm, cách bưng
static func _t(p: Vector3, y: float = 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, y), p)


func _khai_bao() -> void:
	# ngay / dem: chỗ đặt; xa: khoảng đứng; rel: hướng món so với người; cam: nửa bề rộng nắm, độ cao, lùi (về phía người); bung: chỗ món so với ngực; kieu bàn tay
	chuyen_do = {
		"ban": {"ngay": _t(Vector3(-20.50, D0, -12.65)), "dem": _t(Vector3(-15.80, D0, -10.53), PI), "xa": 0.66, "rel": PI * 0.5, "cam": [0.300, 0.449, 0.355], "bung": Vector3(0, -0.62, 0.62), "kieu": "ban", "nghieng": -0.10},
		"ban_0": {"ngay": _t(BAN[0][0], BAN[0][1]), "dem": _t(Vector3(-14.92, D0, -10.47), PI), "xa": 0.42, "rel": PI, "cam": [0.269, 0.409, 0.150], "bung": Vector3(0, -0.60, 0.41), "kieu": "ban", "sym": PI * 0.5},
		"ban_1": {"ngay": _t(BAN[1][0], BAN[1][1]), "dem": _t(Vector3(-14.92, D0 + 0.058, -10.47), PI), "xa": 0.42, "rel": PI, "cam": [0.269, 0.409, 0.150], "bung": Vector3(0, -0.60, 0.41), "kieu": "ban", "sym": PI * 0.5},
		"thau": {"ngay": _t(Vector3(-20.42, MB, -12.50)), "dem": _t(Vector3(-16.42, NEN, -9.55)), "xa": 0.36, "rel": PI, "cam": [0.199, 0.114, 0.03], "bung": Vector3(0, -0.26, 0.31), "kieu": "ban"},
		"xo_da": {"ngay": _t(Vector3(-20.85, D0 + 0.269, -12.00)), "dem": _t(Vector3(-15.94, NEN, -9.58)), "xa": 0.34, "rel": PI, "cam": [0.160, 0.190, 0.0], "bung": Vector3(0, -0.34, 0.28), "kieu": "quai"},
		"khay": {"ngay": _t(Vector3(-20.80, MB, -12.49)), "dem": _t(Vector3(-15.48, NEN, -9.55)), "xa": 0.32, "rel": PI, "cam": [0.184, 0.008, 0.03], "bung": Vector3(0, -0.22, 0.30), "kieu": "ban"},
		"gio": {"ngay": _t(Vector3(-19.76, D0 + 0.269, -12.33)), "dem": _t(Vector3(-15.36, NEN, -8.75)), "xa": 0.34, "rel": PI, "cam": [0.146, 0.170, 0.0], "bung": Vector3(0, -0.34, 0.28), "kieu": "quai"},
		"hang": {"ngay": _t(Vector3(-20.42, MB, -12.80)), "dem": _t(Vector3(-15.80, NEN, -8.85)), "xa": 0.32, "rel": PI, "cam": [0.315, 0.009, 0.05], "bung": Vector3(0, -0.24, 0.29), "kieu": "ban"},
		"ket": {"ngay": _t(Vector3(-20.62, D0, -12.50)), "dem": _t(Vector3(-16.45, NEN, -8.75)), "xa": 0.64, "rel": PI, "cam": [0.179, 0.104, 0.09], "bung": Vector3(0, -0.34, 0.27), "kieu": "ban", "keo": 0.42},
	}


## Chỗ nắm hai tay: mỗi món có hai đoạn mép; tay vòng quanh mép sao cho cổ tay thoải mái cả lúc nhấc, lúc bưng, lúc đặt
func _hinh(n: Node3D) -> Array:
	return HinhDo.cua(String(n.get_meta("mau", "")))


## Chỗ đặt bàn tay b để cầm món n: chọn hướng nắm thuận cổ tay ở mọi tư thế, rồi áp lòng bàn tay vào mặt món đồ
func _chon(b: String, n: Node3D, kieu: String, o: Vector3, truc: Vector3, r: float, the: Array, lui: float = 0.082, nghieng: float = 0.35, duoc: Callable = Callable(), ho_: float = 0.0) -> Transform3D:
	var h: Array = _hinh(n)
	var kq: Variant = await ba.tinh_ngam(func(m: NguoiDong) -> Transform3D:
		var c: Transform3D = m.chon_cam(b, o, truc, r, the, lui, nghieng, duoc)
		var g: float = m.gia_cam
		c = m.ap_long(b, h, c, ho_, kieu)
		m.gia_cam = g
		m.khep_tay(b, h, c, kieu)          # tính luôn dáng ngón, lát nữa chỉ việc lấy ra
		return c)
	return kq


## Hướng bàn tay lách vào món đồ (hệ bàn tay) theo kiểu cầm
const TIEP: Dictionary = {"om": Vector3(-0.055, 0.030, 0), "quai": Vector3(-0.020, 0.060, 0), "can": Vector3(-0.030, 0.045, 0), "muoi": Vector3(-0.030, 0.050, 0), "kep": Vector3(-0.045, 0.035, 0), "ban": Vector3(-0.055, 0.030, 0), "ep": Vector3(-0.020, 0.055, 0), "phang": Vector3(-0.010, 0.060, 0), "khan": Vector3(-0.010, 0.050, 0)}


## Bàn tay b với tới, xoè vừa cỡ, khép ngón ôm đúng món n
func _nam_vat(b: String, n: Node3D, cam: Transform3D, kieu: String, T: float, vong: Vector3 = Vector3.ZERO, hinh: Array = []) -> void:
	var g: Array = ba.khep_tay(b, hinh if hinh.size() > 0 else _hinh(n), cam, kieu)
	ba.dua_tay(b, ba.nguon_vat.bind(n, cam), T, vong, false, TIEP[kieu])
	ba.nam(b, g, T * 0.97, BanTay.mo(kieu))


## Chỗ nắm hai tay ở hai mép bên của món đồ
func _cam_hai(ten: String, the: Array) -> Array:
	var c: Dictionary = chuyen_do[ten]
	var n: Node3D = _nut(ten)
	var q: Basis = Basis(Vector3.UP, -c["rel"])          # người -> món
	var r: Array = []
	for b in ["l", "r"]:
		var s: float = 1.0 if b == "l" else -1.0
		var o: Vector3 = q * Vector3(c["cam"][0] * s, c["cam"][1], -c["cam"][2])
		var ngoai: Vector3 = q * Vector3(s, 0, 0)
		var tr: Vector3 = q * Vector3(0, 0, 1)
		var tot: float = 1e9
		var kq: Transform3D
		if c["kieu"] == "ep":                 # ép hai lòng bàn tay vào hai thành ghế, ngón chúc xuống trước, ngón cái đè lên mặt
			for i in 9:
				var a: float = -1.35 + i * 0.15
				var f: Vector3 = tr * cos(a) + Vector3.UP * sin(a)
				var m: Transform3D = Transform3D(NguoiDong._khung(f, ngoai), o + ngoai * 0.03 - f * 0.085)
				var g: float = 0.0
				for k in the.size():
					var x: Transform3D = the[k]
					g += ba._gia_cam(b, x.orthonormalized() * m, ba._cx_toi(b, x * o))
				if g < tot:
					tot = g
					kq = m
			kq = ba.ap_long(b, _hinh(n), kq, 0.0, "ep")
		elif c["kieu"] == "quai":
			kq = await _chon(b, n, "quai", o, tr, 0.0062, the, 0.086, 0.4, func(m: Transform3D) -> bool: return m.basis.y.y > 0.1)
		else:                                  # bốn ngón luồn dưới mép, ngón cái đè trên
			var duoc: Callable = func(m: Transform3D) -> bool: return m.basis.y.dot(ngoai) > 0.25 and m.basis.x.y < 0.35 and m.basis.y.y < 0.35
			for h in [1.0, -1.0]:
				var m: Transform3D = await _chon(b, n, "ban", o, tr * h, 0.010, the, 0.088, 0.7, duoc)
				if ba.gia_cam < tot:
					tot = ba.gia_cam
					kq = m
		if ba.soi: print("      hai tay ", ten, " ", b, " gia %.2f" % tot)
		r.append(kq)
	return r


func _xa(ten: String, t: Transform3D) -> float:
	var x: float = float(_so(ten)["xa"])
	if ten.begins_with("ghe_") and t.origin.y > D0 + 0.25:
		return 0.47 if t.origin.x > -15.4 else 0.53
	return x


## Đứng phía nào để nhấc / đặt: các hướng mà món đồ đối xứng, chọn phía thoáng nhất rồi gần nhất
func _chon_huong(ten: String, t: Transform3D, rel: float) -> float:
	var c: Dictionary = _so(ten)
	var y0: float = t.basis.get_euler().y - rel
	var sym: float = c.get("sym", PI)
	_nap_vat_can(["!" + ten])
	var tot: float = 1e9
	var kq: float = y0
	for i in int(roundf(TAU / sym)):
		var y: float = y0 + i * sym
		var p: Vector3 = t.origin - Vector3(sin(y), 0, cos(y)) * _xa(ten, t)
		var h: float = ho(p.x, p.z)
		var gia: float = maxf(0.0, 0.34 - h) * 6.0 + (20.0 if h < 0.12 else 0.0) + 0.25 * Vector2(p.x - ba.global_position.x, p.z - ba.global_position.z).length()
		if gia < tot:
			tot = gia
			kq = y
	return kq


# ================================================================ tìm đường
const O: float = 0.08
const X0: int = -291
const Z0: int = -190
const NX: int = 118
const NZ: int = 114
var _vat_can: Array = []                   ## [x, z, nửa rộng, nửa sâu, xoay]
var _tuong: PackedInt32Array = PackedInt32Array()


func _nap_vat_can(bo: Array) -> void:
	_vat_can.clear()
	var cam: Array = []
	for v in ba.vat_theo:
		cam.append(v[0])
	for t in [["ban", 0.525, 0.30], ["ban_0", 0.265, 0.265], ["ban_1", 0.265, 0.265], ["thau", 0.20, 0.20], ["o_de", 0.21, 0.21], ["gio", 0.15, 0.13], ["xo_da", 0.16, 0.15], ["hang", 0.315, 0.135], ["khay", 0.18, 0.12], ["ket", 0.18, 0.14]]:
		if not mon[t[0]] in cam and not ("!" + t[0]) in bo and (mon[t[0]].global_position.y < 0.45 or t[0].begins_with("ban")):
			var g: Transform3D = mon[t[0]].global_transform
			var co: float = 0.10 if t[0] in bo else 0.0
			_vat_can.append([g.origin.x, g.origin.z, maxf(0.03, t[1] - co), maxf(0.03, t[2] - co), g.basis.get_euler().y])
	for i in ghe_do.size():
		var g: Transform3D = ghe_do[i].global_transform
		if not ghe_do[i] in cam and not ("!ghe_%d" % i) in bo and ghe_do[i].get_parent() == self and g.origin.y < 0.55:
			var co: float = 0.10 if ("ghe_%d" % i) in bo else 0.0
			_vat_can.append([g.origin.x, g.origin.z, 0.155 - co, 0.155 - co, g.basis.get_euler().y])
	if cua_mo > 0.5:
		for x in [0.55, -0.55]:
			_vat_can.append([CUA.x + x, CUA.z - 0.28, 0.045, 0.26, 0.0])
	if mon["ban"].global_position.z > -11.5:
		for t in [["o", 0.05, 0.05]]:
			var g: Transform3D = mon[t[0]].global_transform
			_vat_can.append([g.origin.x, g.origin.z, t[1], t[2], 0.0])


## Khoảng cách từ điểm tới vật cản gần nhất (âm = nằm trong)
func ho(x: float, z: float) -> float:
	var m: float = 9.0
	for v in _vat_can:
		var dx: float = x - v[0]
		var dz: float = z - v[1]
		if absf(dx) > 1.6 or absf(dz) > 1.6:
			continue
		var c: float = cos(v[4])
		var s: float = sin(v[4])
		var a: float = absf(dx * c - dz * s) - v[2]
		var b: float = absf(dx * s + dz * c) - v[3]
		m = minf(m, Vector2(maxf(a, 0.0), maxf(b, 0.0)).length() + minf(maxf(a, b), 0.0))
	return minf(m, ho_tuong(x, z))


func ho_tuong(x: float, z: float) -> float:          ## tường nhà bà: chỉ hở ở cửa
	if z < -10.22:
		return -10.22 - z if absf(x - CUA.x) > 0.53 else Vector2(0.53 - absf(x - CUA.x), -10.22 - z).length()
	if z < -9.92:
		return 0.53 - absf(x - CUA.x)
	return minf(minf(x + 17.92, -15.08 - x), z + 9.92 if absf(x - CUA.x) > 0.53 else 1.0)


func _nap_duong(ban: float) -> void:
	if _luoi == null:
		_luoi = AStarGrid2D.new()
		_luoi.region = Rect2i(X0, Z0, NX, NZ)
		_luoi.cell_size = Vector2(O, O)
		_luoi.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_luoi.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		_luoi.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		_luoi.update()
		for i in NX * NZ:
			if ho_tuong((X0 + i % NX) * O, (Z0 + i / NX) * O) < 0.20 or Z0 + i / NX < -181:
				_tuong.append(i)
	_luoi.fill_solid_region(_luoi.region, false)
	_luoi.fill_weight_scale_region(_luoi.region, 1.0)
	for i in _tuong:
		_luoi.set_point_solid(Vector2i(X0 + i % NX, Z0 + i / NX), true)
	for v in _vat_can:                 # chỉ xét các ô quanh từng vật
		var R: float = Vector2(v[2], v[3]).length() + ban + 0.22
		var c: float = cos(v[4])
		var s: float = sin(v[4])
		for ix in range(maxi(X0, int((v[0] - R) / O)), mini(X0 + NX, int((v[0] + R) / O) + 1)):
			for iz in range(maxi(Z0, int((v[1] - R) / O)), mini(Z0 + NZ, int((v[1] + R) / O) + 1)):
				var dx: float = ix * O - v[0]
				var dz: float = iz * O - v[1]
				var a: float = maxf(absf(dx * c - dz * s) - v[2], 0.0)
				var b: float = maxf(absf(dx * s + dz * c) - v[3], 0.0)
				var d: float = sqrt(a * a + b * b)
				var q: Vector2i = Vector2i(ix, iz)
				if d < ban:
					_luoi.set_point_solid(q, true)
				elif d < ban + 0.20:
					_luoi.set_point_weight_scale(q, maxf(_luoi.get_point_weight_scale(q), 1.0 + 9.0 * (ban + 0.20 - d)))


func _o_trong(p: Vector3) -> Vector2i:
	var c: Vector2i = Vector2i(clampi(roundi(p.x / O), X0, X0 + NX - 1), clampi(roundi(p.z / O), Z0, Z0 + NZ - 1))
	if not _luoi.is_point_solid(c):
		return c
	for r in range(1, 12):
		var tot: Vector2i = c
		var kc: float = 1e9
		for dx in range(-r, r + 1):
			for dz in range(-r, r + 1):
				var q: Vector2i = c + Vector2i(dx, dz)
				if _luoi.is_in_boundsv(q) and not _luoi.is_point_solid(q):
					var d: float = Vector2(q.x * O - p.x, q.y * O - p.z).length()
					if d < kc:
						kc = d
						tot = q
		if kc < 1e8:
			return tot
	return c


## Đường đi đã làm tròn góc, luôn cách đồ đạc ít nhất `ban` (tự hạ dần nếu chỗ quá chật)
func duong_toi(d: Vector3, bo: Array = [], rong: float = 0.27) -> Array:
	_nap_vat_can(bo)
	var a: Vector3 = ba.global_position
	return await ba.tinh_ngam(func(_m: NguoiDong) -> Array: return _tim_duong(a, d, rong))


func _tim_duong(a: Vector3, d: Vector3, rong: float) -> Array:
	var ds: PackedVector2Array = PackedVector2Array()
	var ban: float = rong
	while true:
		_nap_duong(ban)
		var o1: Vector2i = _o_trong(a)
		var o2: Vector2i = _o_trong(d)
		ds = _luoi.get_point_path(o1, o2)
		if ds.size() > 0 or ban < 0.13:
			break
		ban -= 0.03
	var P: Array = [Vector2(a.x, a.z)]
	for q in ds:
		if P[0].distance_to(q) > 0.10 and Vector2(d.x, d.z).distance_to(q) > 0.10:
			P.append(q)
	P.append(Vector2(d.x, d.z))
	# kéo căng dây rồi làm tròn: mỗi điểm dịch về trung điểm hai bên nếu vẫn đủ xa vật cản
	for lan in 26:
		for i in range(1, P.size() - 1):
			var m: Vector2 = (P[i - 1] + P[i + 1]) * 0.5
			var h: float = ho(m.x, m.y)
			if h >= ban or h >= ho(P[i].x, P[i].y) - 0.0005:
				P[i] = m
	var r: Array = []
	for i in range(1, P.size()):
		r.append(Vector3(P[i].x, 0, P[i].y))
	return r


# ================================================================ việc nhỏ. Hàm nào cũng trả false nếu phải bỏ dở
func _con(k: int) -> bool:
	return k == _doi


func _toi(k: int, p: Vector3, y: float, v: float = 0.86, bo: Array = [], chan: Dictionary = {}, rong: float = 0.27, som: float = 0.0) -> bool:
	if not _con(k):
		return false
	var ds: Array = await duong_toi(p, bo, rong)
	if not _con(k):
		return false
	await ba.di(ds, y, v, chan, false, som)
	return _con(k)


func _quay(k: int, lech: float) -> bool:          ## đang ngồi: xoay ghế lệch so với hướng làm việc
	await ba.quay_ghe(LAM + lech)
	return _con(k)


const GOC_CUA: float = 1.60
var cua_mo: float = 0.0                    ## 0 khép, 1 mở hết (hai cánh mở ra phía phố)


func _dat_cua(m: float) -> void:
	cua_mo = m
	canh_l.rotation.y = -m * GOC_CUA
	canh_r.rotation.y = m * GOC_CUA


func _cho_canh(c: Node3D, m: float) -> Transform3D:
	return (c.get_parent() as Node3D).global_transform * Transform3D(Basis(Vector3.UP, m * GOC_CUA * (-1.0 if c == canh_l else 1.0)), c.position)


## Bà tự tay mở / khép cửa: hai tay cầm hai tay kéo, vừa bước vừa đẩy ra hoặc kéo vào.
## trong: đứng trong nhà (mặt nhìn ra phố) hay đứng ngoài hè (mặt nhìn vào nhà)
func _cua_tay(k: int, mo_: bool, trong: bool) -> bool:
	dang = "cua"
	var y: float = PI if trong else 0.0
	var z0: float = -9.53 if trong == mo_ else (-10.10 if trong else -10.82)
	var z1: float = -10.10 if trong else -10.82
	if trong and not mo_: z1 = -9.53
	if not trong:
		z0 = -10.42 if mo_ else -10.82
		z1 = -10.82 if mo_ else -10.42
	if not await _toi(k, Vector3(CUA.x, 0, z0), y, 0.8, [], {}, 0.20, 0.10):
		return false
	var m0: float = 0.0 if mo_ else 1.0
	var nguoi: Callable = func(u: float) -> Transform3D:
		var q: Vector3 = Vector3(CUA.x, 0, lerpf(z0, z1, u))
		q.y = ba.cao_dat.call(q)
		return _t(q, y)
	var xoay_tay: Dictionary = {}
	ba.nhin_vat = func() -> Vector3: return Vector3(CUA.x, NEN + 1.0, CUA.z)
	for b in ["l", "r"]:
		var c: Node3D = canh_l if (b == "r") == trong else canh_r
		var p: Vector3 = Vector3(0.488 if c == canh_l else -0.488, 1.05, -0.040 if trong else 0.080)
		var the: Array = []
		for u in [0.0, 0.25, 0.5, 0.75, 1.0]:
			the.append([_cho_canh(c, u if mo_ else 1.0 - u), nguoi.call(u), 0.0])
		var ben: float = -1.0 if trong else 1.0
		var duoc: Callable = func(m: Transform3D) -> bool: return (m.origin.z - p.z) * ben > 0.025
		var cam: Transform3D = await ba.tinh_ngam(func(m: NguoiDong) -> Transform3D: return m.chon_cam(b, p, Vector3.UP, 0.008, [the[0], the[1]], 0.084, 0.5, duoc))
		var cam0: Transform3D = cam
		var h: Array = [["ong", [p - Vector3(0, 0.10, 0), p + Vector3(0, 0.10, 0)], 0.008], HinhDo._h(Vector3(p.x * 0.56, 1.1, 0.02), Vector3(0.274, 1.1, 0.020))]
		cam = await ba.tinh_ngam(func(m: NguoiDong) -> Transform3D:
			var c1: Transform3D = m.ap_long(b, h.slice(0, 1), cam0, 0.0, "can")
			m.khep_tay(b, h, c1, "can")
			return c1)
		_nam_vat(b, c, cam, "can", 0.85 if b == "r" else 0.95, Vector3.ZERO, h)
		var gc: Array = await ba.tinh_ngam(func(m: NguoiDong) -> Array: return m.xoay_quanh(b, cam, p, the, duoc))
		xoay_tay[b] = [c, cam, p, gc]
	await ba.cho(0.93)
	if not _con(k): return false
	ba.nhin_vat = Callable()
	ba.can_cho({}, 1.6)
	ba.di([Vector3(CUA.x, 0, z1)], y, 0.42, {}, true)
	await get_tree().process_frame
	while ba._lt.size() > 0:
		var u: float = clampf(ba.tien() * 1.12, 0.0, 1.0)
		u = u * u * (3.0 - 2.0 * u)
		_dat_cua(u if mo_ else 1.0 - u)
		for b in xoay_tay:                # bàn tay xoay quanh thanh nắm theo cánh cửa, không giữ cứng một góc
			var x: Array = xoay_tay[b]
			ba.tay[b].nguon = ba.nguon_vat.bind(x[0], ba.quanh(x[1], x[2], ba.noi_goc(x[3], u)))
		await get_tree().process_frame
		if not _con(k): return false
	_dat_cua(1.0 if mo_ else 0.0)
	ba.tha_tay("l", 0.75)
	ba.tha_tay("r", 0.80)
	ba.can_cho({}, 0.6)
	await ba.cho(0.30)
	return _con(k)


## Bưng hai tay: tới chỗ món, nắm, nhấc, đi tới chỗ mới, đặt xuống
func _bung(k: int, ten: String, dich: Transform3D, kem: Array = [], tha: bool = true) -> bool:
	if not await _nhac(k, ten, NAN, [dich]):
		return false
	return await _ha(k, ten, dich, tha)


func _nut(ten: String) -> Node3D:
	return ghe_do[int(ten.substr(4))] if ten.begins_with("ghe_") else mon[ten]


func _so(ten: String) -> Dictionary:
	if ten.begins_with("ghe_"):
		return {"xa": 0.38, "rel": 0.0, "cam": [0.127, 0.215, 0.0], "bung": Vector3(0, -0.40, 0.29), "kieu": "ep", "sym": PI * 0.5}
	return chuyen_do[ten]


func _nhac(k: int, ten: String, y: float = NAN, dich: Array = []) -> bool:
	dang = "nhac_" + ten
	var n: Node3D = _nut(ten)
	if not chuyen_do.has(ten):
		chuyen_do[ten] = _so(ten).duplicate()
	var c: Dictionary = chuyen_do[ten]
	if is_nan(y):
		y = _chon_huong(ten, n.global_transform, _so(ten)["rel"])
	var p: Vector3 = n.global_position - Vector3(sin(y), 0, cos(y)) * _xa(ten, n.global_transform)
	if not await _toi(k, p, y, 0.92, [ten], {}, 0.27, 0.20):
		return false
	var toi: Transform3D = ba.the_cuoi()          # tay với ra trong lúc đặt nốt bước chân cuối
	c["rel"] = angle_difference(toi.basis.get_euler().y, n.global_rotation.y)
	var nay: Transform3D = n.global_transform
	var xoay_: Basis = Basis(Vector3.RIGHT, float(c.get("nghieng", 0.0))) * Basis(Vector3.UP, c["rel"])
	var the: Array = [nay, toi * Transform3D(xoay_, ba._vi_nguc() + c["bung"])]
	if dich.size() > 0:              # lúc đặt: độ cao so với chân ở chỗ đặt
		the.append(toi * Transform3D(xoay_, Vector3(0, dich[0].origin.y - (NEN if dich[0].origin.z > -10.2 else D0), _xa(ten, dich[0]))))
	var cam: Array = await _cam_hai(ten, the)
	c["cam2"] = cam
	ba.nhin_vat = func() -> Vector3: return n.global_position + Vector3(0, 0.15, 0)
	_nam_vat("l", n, cam[0], c["kieu"], 1.05)
	_nam_vat("r", n, cam[1], c["kieu"], 1.10)
	ba.can_cho({"l": nay * cam[0], "r": nay * cam[1]}, 1.0)
	await ba.cho(1.06)
	if not _con(k):
		return false
	_cham(n, false)
	if c.has("keo") and nay.origin.z < -11.5:          # két nằm trong gầm bàn: kéo ra khỏi mép bàn rồi mới nhấc
		var ra: Transform3D = Transform3D(nay.basis, nay.origin - Vector3(sin(y), 0, cos(y)) * float(c["keo"]) + Vector3(0, 0.015, 0))
		ba.cam_vat(n, ba.nguon_co_dinh.bind(ra), 0.8)
		ba.can_cho({"l": ra * cam[0], "r": ra * cam[1]}, 0.8)
		await ba.cho(0.80)
		if not _con(k): return false
	ba.cam_vat(n, ba.nguon_nguc.bind(Transform3D(xoay_, c["bung"])), 1.05, Vector3(0, 0.17 if ten.begins_with("ghe") or ten.begins_with("ban_") else (0.12 if c.has("keo") else (0.03 if nay.origin.y < 0.5 else 0.09)), 0))
	ba.can_cho({}, 1.15)
	await ba.cho(1.0 if ten.begins_with("ghe") or ten.begins_with("ban_") else 0.82)          # món xếp chồng: nhấc hẳn ra khỏi chồng rồi mới bước
	ba.nhin_vat = Callable()
	return _con(k)


func _ha(k: int, ten: String, dich: Transform3D, tha: bool = true, v: float = 0.76, bo: Array = []) -> bool:
	var n: Node3D = _nut(ten)
	var c: Dictionary = chuyen_do[ten]
	var y: float = _chon_huong(ten, dich, c["rel"])
	dang = "bung_" + ten
	if not await _toi(k, dich.origin - Vector3(sin(y), 0, cos(y)) * _xa(ten, dich), y, v, [ten] + bo, {}, float(c.get("ban", 0.33)), 0.12):
		return false
	dang = "ha_" + ten
	var d: Transform3D = Transform3D(Basis(Vector3.UP, y + c["rel"]), dich.origin)
	ba.nhin_vat = func() -> Vector3: return d.origin + Vector3(0, 0.1, 0)
	var cam: Array = c["cam2"]
	if c.has("keo") and d.origin.z < -11.5:            # hạ xuống trước mép bàn rồi đẩy vào gầm
		var ra: Transform3D = Transform3D(d.basis, d.origin - Vector3(sin(y), 0, cos(y)) * float(c["keo"]) + Vector3(0, 0.015, 0))
		ba.can_cho({"l": ra * cam[0], "r": ra * cam[1]}, 1.05)
		ba.cam_vat(n, ba.nguon_co_dinh.bind(ra), 1.15)
		await ba.cho(0.95)
		if not _con(k): return false
	ba.can_cho({"l": d * cam[0], "r": d * cam[1]}, 1.05)
	ba.cam_vat(n, ba.nguon_co_dinh.bind(d), 1.15, Vector3(0, 0.05, 0))
	await ba.cho(1.15)
	if not _con(k):
		return false
	ba.tha_vat(n)
	n.global_transform = d
	_cham(n, true)
	if tha:
		ba.tha_tay("l", 0.85)
		ba.tha_tay("r", 0.90)
		ba.can_cho({}, 1.0)
		await ba.cho(0.42)
	ba.nhin_vat = Callable()
	return _con(k)


func _noi(loai: String) -> void:
	var ds: Array = CHU[loai]
	var c: String = ds[_rng.randi() % ds.size()]
	ba.noi(c)
	loi.emit(c)


# ================================================================ ngồi
func _tg() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI), GHE_BA)


## Đi tới trước ghế, bước cuối đã quay lưng về ghế, vừa hạ người vừa xoay nốt về phía bàn: một cử động liền
func _ngoi(k: int) -> bool:
	if ba.ngoi_w > 0.5:
		return true
	dang = "ngoi"
	var g: Transform3D = _t(GHE_BA, RA)
	var t: Transform3D = ba._cho_dung(g)
	var ch: Dictionary = {}
	var gc: Transform3D = _t(GHE_BA, LAM - 0.16)
	for b in ["l", "r"]:
		ch[b] = [gc * Vector3(ba.dang_ngoi["_ball_" + b].x, 0.0, ba.dang_ngoi["_ball_" + b].z + ba.LUI_CHAN), LAM - 0.16 + ba._choai(b)]
	var dg: Array = await duong_toi(t.origin, ["!ghe_7"], 0.24)
	if not _con(k): return false
	ba.di(dg, RA, 0.80, ch)
	await ba.xong_buoc()
	if not _con(k): return false
	await ba.ngoi_xuong(_tg())          # vừa hạ người vừa xoay nốt về phía bàn
	if not _con(k): return false
	ba.nhich_chan(0.0)                  # ngồi yên rồi mới duỗi chân ra chỗ thoải mái
	return true


func _dung(k: int) -> bool:
	if ba.ngoi_w > 0.5:
		dang = "dung"
		var lech: float = absf(angle_difference(ba.ghe.basis.get_euler().y, RA))
		ba.quay_ghe(RA, 0.72, ba.LUI_CHAN)          # xoay ra và rụt chân luôn thể, gần xong thì chúi người lấy đà
		if lech > 0.04:
			await ba.cho(0.72 * clampf(0.55 + lech / 1.1, 0.6, 1.5) * 0.30)
			if not _con(k): return false
			ba.truot("cui", 0.18, 0.45)
		await ba.xong_di()
		if not _con(k):
			return false
		await ba.dung_day()
	return _con(k)


# ================================================================ cốc, chai
func _cho_coc(i: int) -> Transform3D:          ## ô cốc úp trên khay (hệ của khay)
	return Transform3D(Basis(), Vector3(-0.130 + (i % 4) * 0.086, 0.005, -0.072 + (i / 4) * 0.078))


func _cho_chai(i: int) -> Transform3D:
	return Transform3D(Basis(), Vector3(-0.1294 + (i % 4) * 0.0862, 0.008, 0.0885 - (i / 4) * 0.0885))


const COC_O: Vector3 = Vector3(0, 0.044, 0)          ## chỗ nắm trên thân cốc
const CHAI_O: Vector3 = Vector3(0, 0.118, 0)
const LEN: Vector3 = Vector3.UP


func _huong(n: Node3D) -> float:
	return n.global_basis.orthonormalized().get_euler(EULER_ORDER_YXZ).y


## Vật cầm trước ngực, xoay sao cho cổ tay thoải mái. p: so với ngực
func _truoc_nguc(b: String, cam: Transform3D, p: Vector3, gan: float = NAN) -> Transform3D:
	var g: Transform3D = ba.the_cuoi()
	var w: Vector3 = g * (ba._vi_nguc() + p)
	var t: Transform3D = ba.xoay_hop(b, cam, w, Basis.IDENTITY, gan)
	return Transform3D(g.basis.inverse() * t.basis, p)


func _cam_truoc(b: String, n: Node3D, cam: Transform3D, p: Vector3, T: float, vong: float = 0.03) -> void:
	ba.cam_vat(n, ba.nguon_nguc.bind(_truoc_nguc(b, cam, p, _huong(n))), T, Vector3(0, vong, 0))


func _lay_mot(k: int, b: String, n: Node3D, cam: Transform3D, kieu: String, T: float = 0.7, vong: float = 0.0, hinh: Array = []) -> bool:
	ba.nhin_vat = func() -> Vector3: return n.global_position + Vector3(0, 0.05, 0)
	_nam_vat(b, n, cam, kieu, T, Vector3(0, vong, 0), hinh)
	ba.can_cho({b: n.global_transform.orthonormalized() * cam}, T * 0.80)
	await ba.cho(T * 0.95)
	return _con(k)


## qua: các chỗ phải đi qua trên đường (cả quãng là một cử động liền)
func _dua_vat(k: int, b: String, n: Node3D, cam: Transform3D, dich: Transform3D, T: float, vong: float = 0.05, qua: Array = [], phan: float = 1.0, dat: bool = false) -> bool:          # phan < 1: chưa tới hẳn đã sang cử động sau, giữ nguyên đà
	ba.cam_vat(n, ba.nguon_co_dinh.bind(dich), T, Vector3(0, vong, 0), qua)
	ba.dat_dung[n] = dat
	ba.can_cho({b: dich * cam}, T)
	await ba.cho(T * phan)
	return _con(k)


func _doi_cha(n: Node3D, cha: Node) -> void:
	var t: Transform3D = n.global_transform
	n.reparent(cha, false)
	n.global_transform = t


## Pha một cốc trà đá, bà đang ngồi. Trả về cốc
func _pha_tra(k: int) -> Dictionary:
	dang = "lay_coc"
	var c: Dictionary = {}
	var gan: float = -1e9
	for x in coc:              # lấy cốc gần người nhất
		if x["o"] >= 0 and x["n"].global_position.x + x["n"].global_position.z > gan:
			gan = x["n"].global_position.x + x["n"].global_position.z
			c = x
	if c.is_empty():
		return {}
	ba.quay_ghe(LAM)          # tay với ra ngay trong lúc xoay về bàn
	var n: Node3D = c["n"]
	_doi_cha(n, self)
	c["o"] = -1
	var p0: Transform3D = n.global_transform
	var cam: Transform3D = await _chon("l", n, "om", COC_O, LEN, 0.030, [[p0, _tg()], [Transform3D(p0.basis, CHO_PHA), _tg()]], 0.082, 0.35, Callable(), 0.003)
	if not await _lay_mot(k, "l", n, cam, "om", 0.95):
		return {}
	if not await _dua_vat(k, "l", n, cam, ba.xoay_hop("l", cam, CHO_PHA), 0.95, 0.085, [], 1.0, true):
		return {}
	ba.tha_vat(n)
	ba.tha_tay("l", 0.75)
	# tay trái cầm muôi (ngón cái chỉ về lòng muôi), xúc ra xa người rồi đưa sang đổ vào cốc
	dang = "xuc_da"
	var m: Node3D = mon["muoi"]
	var xo: Vector3 = mon["xo_da"].global_position
	var nguoi_da: Transform3D = _t(GHE_BA, LAM + QUAY_DA)
	var goc: Transform3D = m.global_transform
	var y1: float = Y_XUC
	var y2: float = Y_DO
	var tren: Vector3 = CHO_PHA + Vector3(0, 0.132, 0)
	var xuc1: Transform3D = _muoi_o(y1, 0.92, xo + Vector3(0.0, 0.196, 0.045))
	var xuc2: Transform3D = _muoi_o(y1, 0.45, xo + Vector3(0.0, 0.186, -0.030))
	var xuc3: Transform3D = _muoi_o(y1, -0.02, xo + Vector3(0.0, 0.315, -0.020))
	var do1: Transform3D = _muoi_o(y2, 0.0, tren + Vector3(0, 0.022, 0))
	var do2: Transform3D = _muoi_o(y2, 0.98, tren + Vector3(0, 0.012, 0))
	ba.quay_ghe(LAM + QUAY_DA)
	var cm: Transform3D = await _chon("l", m, "muoi", Vector3(0, 0.001, -0.018), Vector3.BACK, 0.006, [[goc, nguoi_da], [xuc2, nguoi_da], [do1, _tg()], [do2, _tg()]], 0.079, 0.40)
	if not await _lay_mot(k, "l", m, cm, "muoi", 1.0):
		return {}
	_doi_cha(m, self)
	ba.nhin_vat = func() -> Vector3: return xo + Vector3(0, 0.2, 0)
	ba.cam_vat(m, ba.nguon_co_dinh.bind(xuc3), 1.35, Vector3.ZERO, [xuc1, xuc2])
	ba.can_cho({"l": xuc2 * cm}, 0.7)
	await ba.cho(0.78)
	if not _con(k): return {}
	var dm: Node3D = _tao("qt_da")          # đá nằm trong lòng muôi
	dm.reparent(m, false)
	dm.position = Vector3(0, -0.018, 0.112)
	dm.scale = Vector3.ONE * 0.86
	await ba.cho(0.40)
	ba.nhin_vat = func() -> Vector3: return CHO_PHA + Vector3(0, 0.08, 0)
	ba.quay_ghe(LAM)
	if not await _dua_vat(k, "l", m, cm, do1, 1.05, 0.03, [], 0.88):
		dm.queue_free()
		return {}
	if not await _dua_vat(k, "l", m, cm, do2, 0.42, 0.0):
		dm.queue_free()
		return {}
	dm.queue_free()
	c["co_da"] = true
	muc(c, 0.0)
	c["da"].position.y = 0.075
	create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).tween_property(c["da"], "position:y", 0.010, 0.28)
	await ba.cho(0.12)
	# trả muôi vào xô
	ba.quay_ghe(LAM + QUAY_DA)
	if not await _dua_vat(k, "l", m, cm, goc, 1.30, 0.0, [_muoi_o(lerp_angle(y2, y1, 0.8), 0.60, xo + Vector3(0.03, 0.30, 0.0))]):
		return {}
	ba.tha_vat(m)
	_doi_cha(m, mon["xo_da"])
	m.global_transform = goc
	ba.tha_tay("l", 0.8)
	# xoay sang phải nhấc ấm khỏi giỏ
	dang = "lay_am"
	var a: Node3D = mon["am"]
	var am0: Transform3D = a.global_transform
	var nhac: Transform3D = Transform3D(am0.basis, am0.origin + Vector3(-0.01, 0.215, 0.0))
	var nguoi_am: Transform3D = _t(GHE_BA, LAM + QUAY_AM)
	var mieng: Vector3 = CHO_PHA + Vector3(0, 0.106, 0)
	var dat_am: Callable = func(g: float) -> Transform3D:
		var q: Basis = Basis(Vector3.UP, YAW_ROT) * Basis(Vector3.RIGHT, g)
		return Transform3D(q, mieng - q * Vector3(0, 0.171, 0.136))
	var ca: Transform3D = await _chon("r", a, "quai", Vector3(0, 0.290, 0), Vector3.BACK, 0.0085, [[am0, nguoi_am], [nhac, nguoi_am], [dat_am.call(0.1), _tg()], [dat_am.call(0.78), _tg()]], 0.086, 0.30, func(x: Transform3D) -> bool: return x.basis.y.y > 0.0)
	ba.nhin_vat = func() -> Vector3: return a.global_position + Vector3(0, 0.2, 0)
	ba.quay_ghe(LAM + QUAY_AM)          # mắt nhìn, người xoay, tay với: gối lên nhau
	await ba.cho(0.18)
	if not _con(k) or not await _lay_mot(k, "r", a, ca, "quai", 1.15):
		return {}
	_doi_cha(a, self)
	if not await _dua_vat(k, "r", a, ca, nhac, 0.70, 0.0, [], 0.72):
		return {}
	# quay lại bàn, tay trái giữ cốc, rót
	dang = "rot"
	ba.nhin_vat = func() -> Vector3: return CHO_PHA + Vector3(0, 0.08, 0)
	ba.quay_ghe(LAM)
	var cl: Transform3D = await _chon("l", n, "om", Vector3(0, 0.038, 0), LEN, 0.029, [n.global_transform], 0.082, 0.35, Callable(), 0.003)
	_nam_vat("l", n, cl, "om", 0.95)
	ba.cam_vat(a, ba.nguon_co_dinh.bind(dat_am.call(0.10)), 1.0, Vector3(0, 0.03, 0))
	ba.can_cho({"r": dat_am.call(0.4) * ca, "l": n.global_transform * cl}, 1.0)
	await ba.cho(0.95)
	if not _con(k):
		return {}
	ba.cam_vat(a, ba.nguon_co_dinh.bind(dat_am.call(0.60)), 0.55)
	await ba.cho(0.42)
	if not _con(k):
		return {}
	_rot = {"am": a, "coc": c, "t": 0.0}
	ba.cam_vat(a, ba.nguon_co_dinh.bind(dat_am.call(0.78)), 1.9)
	while _rot.size() > 0 and c["muc"] < 0.86:
		await get_tree().process_frame
		if not _con(k):
			_rot = {}
			return {}
		muc(c, c["muc"] + get_process_delta_time() / 2.3)
	ba.cam_vat(a, ba.nguon_co_dinh.bind(dat_am.call(0.12)), 0.45)
	await ba.cho(0.16)
	_rot = {}
	await ba.cho(0.10)
	# cất ấm vào giỏ
	dang = "cat_am"
	ba.tha_tay("l", 0.8)
	ba.nhin_vat = func() -> Vector3: return am0.origin + Vector3(0, 0.15, 0)
	ba.quay_ghe(LAM + QUAY_AM)
	if not await _dua_vat(k, "r", a, ca, nhac, 0.95, 0.03, [], 0.85):
		return {}
	if not await _dua_vat(k, "r", a, ca, am0, 0.70, 0.0, [], 1.0, true):
		return {}
	ba.tha_vat(a)
	_doi_cha(a, mon["gio"])
	a.global_transform = am0
	return c


# ================================================================ phục vụ khách
func _cho_vat(cho: int) -> Vector3:          ## chỗ đặt cốc trước mặt khách
	if _cho_vat_luu.is_empty():
		for c in GHE.size():          # trước mặt người ấy, không đè mép đĩa, cách đồ người bên cạnh
			var tam: Vector3 = BAN[GHE[c][0]][0]
			var d: Vector3 = (GHE[c][1] as Vector3) - tam
			d.y = 0.0
			d = d.normalized()
			var muon: Vector3 = tam + d * 0.165 + d.cross(Vector3.UP) * 0.06
			var dia: Vector3 = tam + DIA
			var tot: float = 1e9
			var kq: Vector3 = muon
			for i in 43:
				for j in 43:
					var p: Vector3 = tam + Basis(Vector3.UP, BAN[GHE[c][0]][1]) * Vector3((i - 21) * 0.01, 0, (j - 21) * 0.01)
					var g: float = p.distance_to(muon) + maxf(0.0, 0.145 - Vector2(p.x - dia.x, p.z - dia.z).length()) * 30.0
					for x in _cho_vat_luu:
						g += maxf(0.0, 0.150 - Vector2(p.x - x.x, p.z - x.z).length()) * 30.0
					for x in GHE.size():
						if x != c and Vector2(p.x - GHE[x][1].x, p.z - GHE[x][1].z).length() < Vector2(p.x - GHE[c][1].x, p.z - GHE[c][1].z).length() + 0.03:
							g += 1.0
					if g < tot:
						tot = g
						kq = p
			_cho_vat_luu.append(Vector3(kq.x, D0 + 0.4200, kq.z))
	return _cho_vat_luu[cho]


var _cho_vat_luu: Array = []
const DIA: Vector3 = Vector3(0.03, 0.4197, 0.03)          ## chỗ để đĩa hướng dương / gạt tàn trên bàn khách


func goi(cho: int, m: String) -> bool:
	if trang != "mo" or khach[cho]["tt"] != "":
		return false
	khach[cho] = {"tt": "goi", "mon": m, "vat": {}}
	hang_doi.append(["phuc_vu", cho])
	return true


func uong_xong(cho: int) -> void:
	if khach[cho]["tt"] == "co":
		khach[cho]["tt"] = "xong"
		hang_doi.append(["don", cho])


## Chỗ bà đứng để với tới ghế khách `cho`: sát mép bàn, không giẫm lên ghế, gần chỗ đặt cốc nhất
var _cho_dung_luu: Dictionary = {}
func cho_dung(cho: int) -> Vector3:
	if _cho_dung_luu.has(cho):
		return _cho_dung_luu[cho]
	var b: int = GHE[cho][0]
	var tam: Vector3 = BAN[b][0]
	var dv: Vector3 = _cho_vat(cho)
	var tot: float = 1e9
	var kq: Vector3 = DUNG_BAN[b]
	_nap_vat_can(["!" + ["ban_0", "ban_1"][b]])
	for i in 72:
		for xa in [0.45, 0.48, 0.52, 0.57, 0.62]:
			var h: Vector3 = Vector3(sin(i * TAU / 72.0), 0, cos(i * TAU / 72.0))
			var lb: Vector3 = Basis(Vector3.UP, -BAN[b][1]) * h * xa
			if maxf(absf(lb.x), absf(lb.z)) < 0.45:              # mũi chân được thò vào gầm bàn một chút, thân thì không
				continue
			var p: Vector3 = tam + h * xa
			var hh: float = ho(p.x, p.z)
			if hh < 0.17:
				continue
			var gia: float = Vector2(p.x - dv.x, p.z - dv.z).length() + maxf(0.0, 0.24 - hh) * 1.2 + (0.12 if p.z < tam.z else 0.0)
			var khach_: Vector3 = GHE[cho][1]
			gia += maxf(0.0, 0.42 - Vector2(p.x - khach_.x, p.z - khach_.z).length()) * 2.0
			if gia < tot:
				tot = gia
				kq = p
	_cho_dung_luu[cho] = kq
	return kq


func _huong_toi(p: Vector3, d: Vector3, ban: Vector3) -> float:          ## mặt quay về giữa bàn và chỗ đặt
	var h: Vector3 = d.lerp(ban, 0.35) - p
	return atan2(h.x, h.z)


func _phuc_vu(k: int, cho: int) -> bool:
	var m: String = khach[cho]["mon"]
	_noi(m)
	if not await _ngoi(k):
		return false
	var tra: bool = m == "tra"
	var v: Dictionary = {}
	if tra:
		v = await _pha_tra(k)
	else:
		v = await _lay_chai(k)
	if v.is_empty():
		return false
	khach[cho]["vat"] = v
	var n: Node3D = v["n"]
	# tay phải cầm đồ uống, xoay ghế, đứng lên
	dang = "cam_di"
	ba.quay_ghe(LAM)
	var o: Vector3 = COC_O if tra else CHAI_O
	var b: int = GHE[cho][0]
	var dv: Vector3 = _cho_vat(cho)
	var ds: Vector3 = cho_dung(cho)
	var yd: float = _huong_toi(ds, dv, BAN[b][0])
	# xoay người về bàn trước, tay theo sau; chọn cách nắm cho dáng ngồi đã quay thẳng chứ không phải dáng đang vặn về phía ấm
	var cam: Transform3D = await _chon("r", n, "om", o, LEN, 0.030, [[n.global_transform.orthonormalized(), Transform3D(Basis(Vector3.UP, LAM), GHE_BA), 1.0], [_t(dv), _t(ds, yd), 0.0, true]], 0.082, 0.48, Callable(), 0.003)          # lấy đúng góc cốc đang xoay
	if not _con(k): return false
	if not await _lay_mot(k, "r", n, cam, "om", 1.20):
		return false
	ba.nhin_vat = Callable()
	_cam_truoc("r", n, cam, Vector3(-0.20, -0.17 if tra else -0.23, 0.31), 0.8)
	ba.can_cho({}, 0.8)
	await ba.cho(0.18)
	if not await _dung(k):
		return false
	dang = "dem_ra"
	if not await _toi(k, ds, yd, 0.78, [], {}, 0.27, 0.15):
		return false
	dang = "dat_ban"
	ba.nhin_vat = func() -> Vector3: return dv
	if not await _dua_vat(k, "r", n, cam, ba.xoay_hop("r", cam, dv, Basis.IDENTITY, _huong(n), _do_ban(b, cho)), 1.10, 0.03 + 0.09 * _ban_dong(b, cho), [], 1.0, true):
		return false
	ba.tha_vat(n)
	khach[cho]["tt"] = "co"
	da_dat.emit(cho)
	ba.tha_tay("r", 0.85, "xoe", 0.22 * _ban_dong(b, cho))
	ba.can_cho({}, 1.0)
	await ba.cho(0.20)
	ba.nhin_vat = Callable()
	ba.cam_xuc("vui", 0.85)
	_noi("dat_tra" if tra else "dat_ngot")
	await ba.cho(0.8)
	return _con(k)


const QUAY_KET: float = -0.35                               ## xoay ghế sang phải cho chân trái tránh ra khỏi lối rút chai


func _thu_tu(o: int) -> int:
	return (o / 4) * 4 + 3 - o % 4


## Đường rút chai: [nhấc khỏi ngăn, ra khỏi gầm bàn, trước mép bàn, lên cao, trên mặt bàn]
func _duong_chai(p: Vector3) -> Array:
	return [p + Vector3(0, 0.119, 0), Vector3(maxf(p.x, -20.56), p.y + 0.119, -12.28), Vector3(-20.50, p.y + 0.20, -12.19), Vector3(-20.43, MB + 0.03, -12.21), Vector3(-20.24, MB + 0.05, -12.28)]


## Bà ngồi, xoay sang trái một chút, với xuống gầm bàn rút một chai, đặt lên bàn vặn nắp sẵn cho khách
func _lay_chai(k: int) -> Dictionary:
	dang = "lay_chai"
	var v: Dictionary = {}
	for x in chai:              # lấy chai ở cột ngoài cùng, hàng trước
		if x["o"] >= 0 and not x["het"] and (v.is_empty() or _thu_tu(x["o"]) < _thu_tu(v["o"])):
			v = x
	if v.is_empty():
		for x in chai:              # hết hàng: coi như nhà vừa bỏ thêm két mới
			if x["o"] >= 0:
				x["het"] = false
				x["nap"].visible = true
				muc(x, 1.0)
				v = x
				break
	if v.is_empty():
		return {}
	var n: Node3D = v["n"]
	var nguoi: Transform3D = _t(GHE_BA, LAM + QUAY_KET)
	ba.quay_ghe(LAM + QUAY_KET)
	var p0: Transform3D = n.global_transform
	var D: Array = _duong_chai(p0.origin)
	var cam: Transform3D = await _chon("l", n, "om", Vector3(0, 0.172, 0), LEN, 0.021, [[p0, nguoi], [_t(D[1]), nguoi], [_t(CHO_PHA), _tg()]], 0.086, 0.8, func(x: Transform3D) -> bool: return x.origin.y > 0.185, 0.002)
	if not await _lay_mot(k, "l", n, cam, "om", 1.25):
		return {}
	_doi_cha(n, self)
	# nhấc thẳng khỏi ngăn, rút ra khỏi gầm, vòng lên trước mép bàn rồi mới đặt lên bàn
	var x1: Transform3D = ba.xoay_hop("l", cam, D[2])
	if not await _dua_vat(k, "l", n, cam, x1, 1.35, 0.0, [Transform3D(p0.basis, D[0]), Transform3D(p0.basis, D[1])], 0.86):
		return {}
	ba.quay_ghe(LAM)
	ba.nhin_vat = func() -> Vector3: return CHO_PHA + Vector3(0, 0.15, 0)
	if not await _dua_vat(k, "l", n, cam, ba.xoay_hop("l", cam, CHO_PHA), 1.55, 0.0, [ba.xoay_hop("l", cam, D[3]), ba.xoay_hop("l", cam, D[4])], 1.0, true):
		return {}
	ba.tha_vat(n)
	v["o_cu"] = v["o"]
	v["o"] = -1
	if not await _van_nap(k, v):
		return {}
	return v


var _luu_kep: Array = []
## Tay trái giữ thân chai trên bàn, tay phải vặn nắp, bỏ nắp xuống bàn
func _van_nap(k: int, v: Dictionary) -> bool:
	dang = "van_nap"
	var n: Node3D = v["n"]
	# tay trái đang ở cổ chai: tuột xuống giữ thân chai
	var cl: Transform3D = await _chon("l", n, "om", Vector3(0, 0.080, 0), LEN, 0.031, [n.global_transform], 0.082, 0.35)
	var np: Transform3D = (v["nap"] as Node3D).global_transform.orthonormalized()
	var nap: Node3D = v["nap"]
	if _luu_kep.is_empty():          # chỗ đặt chai cố định nên chỉ cần tính một lần
		var cho_nap: Transform3D = _t(np.origin)
		_luu_kep = await ba.tinh_ngam(func(m: NguoiDong) -> Array: return m.chon_kep("r", Vector3(0, 0.009, 0), 0.0147, [cho_nap]))
	var K: Array = _luu_kep
	np = _t(np.origin)
	var cn: Transform3D = K[0]
	var so: Array = [-1.0, 1.0]          # [pha vê -1..1, độ nới ngón 0..1]
	var tren: Callable = func() -> Transform3D:          # bàn tay chỉ lắc nhẹ ở cổ tay, phần còn lại là đầu ngón vê
		return Transform3D(Basis(Vector3.UP, so[0] * 0.17) * np.basis, np.origin) * cn
	var ngon: Callable = func() -> Array:
		var g: Array = NguoiDong.pha_dang(K[2], K[3] if so[0] > 0.0 else K[1], absf(so[0]))
		return NguoiDong.pha_dang(g, K[4], so[1])
	ba.nhin_vat = func() -> Vector3: return np.origin
	ba.dua_tay("l", ba.nguon_vat.bind(n, cl), 0.75, Vector3.ZERO, false, TIEP["om"])
	ba.nam("l", ba.khep_tay("l", _hinh(n), cl, "om"), 0.78, BanTay.mo("om"))
	ba.dua_tay("r", tren, 0.95, Vector3.ZERO, false, TIEP["kep"])
	ba.nam("r", ngon.call(), 0.90)
	ba.can_cho({"l": n.global_transform * cl, "r": np * cn}, 0.8)
	await ba.cho(0.94)
	ba.khoa_khuyu["r"] = true
	ba.khoa_khuyu["l"] = true
	ba.ngon_song["r"] = ngon
	for i in 3:
		if not _con(k):
			return false
		var y0: float = nap.rotation.y
		var h0: float = nap.position.y
		var tw: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(x: float) -> void: so[1] = x, 1.0, 0.0, 0.16)          # khép ngón kẹp nắp
		tw.tween_method(func(x: float) -> void:
			so[0] = x
			nap.rotation.y = y0 + (x + 1.0) * 0.55
			nap.position.y = h0 + (x + 1.0) * 0.0008, -1.0, 1.0, 0.46)
		if i < 2:
			tw.tween_method(func(x: float) -> void: so[1] = x, 0.0, 1.0, 0.13)      # nới ra
			tw.tween_method(func(x: float) -> void: so[0] = x, 1.0, -1.0, 0.30)     # xoay về lấy nhịp mới
		await tw.finished
	ba.khoa_khuyu["r"] = false
	ba.khoa_khuyu["l"] = false
	var tr: Transform3D = nap.global_transform
	nap.visible = false
	var roi: Node3D = _tao("qt_nap")
	roi.global_transform = tr
	v["nap_roi"] = roi
	var tay_nap: Transform3D = tr.orthonormalized().affine_inverse() * ba.tay_that("r")
	ba.ngon_song.erase("r")
	ba._nam_ngay("r", ngon.call())
	ba.dua_tay("r", ba.nguon_vat.bind(roi, tay_nap), 0.001, Vector3.ZERO, false)
	var dat: Vector3 = CHO_PHA + Vector3(0.115, 0.0005, 0.030)
	ba.cam_vat(roi, ba.nguon_co_dinh.bind(Transform3D(tr.basis, dat)), 0.95, Vector3.ZERO, [Transform3D(tr.basis, tr.origin + Vector3(0.02, 0.035, 0.0)), Transform3D(tr.basis, dat + Vector3(-0.01, 0.06, 0))])
	await ba.cho(0.95)
	ba.tha_vat(roi)
	roi.global_transform = Transform3D(Basis(Vector3.UP, tr.basis.get_euler().y), dat)
	ba.tha_tay("l", 0.7, BanTay.mo("om"))
	get_tree().create_timer(9.0).timeout.connect(func() -> void:
		if is_instance_valid(roi): roi.queue_free())
	return _con(k)


## Khách uống xong: ra lấy cốc / chai, lau bàn, về ngồi rửa cốc hoặc cất chai xuống gầm
## Khăn có ba hình: trải trên bàn, gấp lót dưới bàn tay khi lau, vo gọn trong nắm tay khi cầm đi. Bàn tay ở nguyên một chỗ so với khăn, chỉ ngón khép lại.
var _kc: Transform3D = Transform3D.IDENTITY
var _kg: Dictionary = {}


func _khan_cam() -> Transform3D:
	if _kg.is_empty():
		_kc = ba.ap_long("r", HinhDo.cua("khan_lot"), Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(0.0, 0.05, -0.085)), 0.0, "phang")
		_kg = {"lot": ba.khep_tay("r", HinhDo.cua("khan_lot"), _kc, "phang"), "nam": ba.khep_tay("r", HinhDo.cua("khan_nam"), _kc, "khan")}
	return _kc


## Bàn tay úp phẳng trên khăn; khăn xoay theo hướng tay cho cổ tay thẳng
func _khan_tai(b: String, p: Vector3) -> Transform3D:
	return ba.xoay_hop(b, _khan_cam(), p)


## Khăn là vải mô phỏng (khan.gd); nút mon["khan"] chỉ giữ chỗ bàn tay đang nhắm tới
var khan: Khan
func _dung_khan() -> void:
	(mon["khan"].get_child(0) as MeshInstance3D).visible = false
	khan = Khan.new()
	var v: ShaderMaterial = ShaderMaterial.new()
	v.shader = preload("res://shaders/khan.gdshader")
	khan.material_override = v
	khan.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	khan.visibility_range_end = 40.0
	khan.san = D0
	khan.tay = func() -> Transform3D: return ba.tay_that("r")
	khan.mat = [[mon["ban"], 0.525, 0.300, MB - D0], [mon["ban_0"], 0.262, 0.262, 0.420], [mon["ban_1"], 0.262, 0.262, 0.420], [mon["thau"], 0.125, 0.125, 0.155]]
	khan.chan = func() -> Array:
		var r: Array = []
		for b in ["l", "r"]:
			var P: Dictionary = ba._P
			r.append([ba.global_transform * (P["thigh_" + b] as Vector3), ba.global_transform * (P["calf_" + b] as Vector3), 0.082])
			r.append([ba.global_transform * (P["calf_" + b] as Vector3), ba.global_transform * (P["foot_" + b] as Vector3), 0.066])
		return r
	add_child(khan)


## lot: bàn tay úp phẳng miết khăn; nam_: vo trong nắm tay; cả hai 0: buông cho khăn tự nằm
func _khan_hinh(lot: float, nam_: float, T: float = 0.45) -> void:
	var kh: Node3D = mon["khan"]
	khan.bam = kh.get_parent()
	if T <= 0.0:
		khan.dat_phang(kh.global_transform, kh.get_parent())
	elif nam_ > 0.5:
		khan.nam(T)
	elif lot > 0.5:
		khan.up(T)
	else:
		khan.tha()


## Úp tay lên khăn, các ngón vo khăn vào nắm tay rồi nhấc lên
func _cam_khan(k: int, T: float = 0.95) -> bool:
	var kh: Node3D = mon["khan"]
	var cam: Transform3D = _khan_cam()
	var kt: Vector3 = khan.tam()
	kt = Vector3(kt.x, kh.global_position.y, kt.z)          # khăn đang nằm lệch đâu thì với tới đó
	kh.global_transform = Transform3D(_khan_tai("r", kt).basis, kt)
	ba.nhin_vat = func() -> Vector3: return kh.global_position
	ba.dua_tay("r", ba.nguon_vat.bind(kh, cam), T, Vector3.ZERO, false, TIEP["phang"])
	ba.nam("r", _kg["lot"], T)
	ba.can_cho({"r": kh.global_transform * cam}, T)
	await ba.cho(T * 0.95)
	if not _con(k): return false
	_khan_hinh(0.0, 1.0, 0.42)
	ba.nam("r", _kg["nam"], 0.42)
	await ba.cho(0.10)
	ba.cam_vat(kh, ba.nguon_co_dinh.bind(Transform3D(kh.global_basis, kh.global_position + Vector3(0, 0.045, 0))), 0.34)
	await ba.cho(0.24)
	return _con(k)


## Đặt khăn xuống p: chạm bàn thì ngón mở ra, khăn trải dưới lòng bàn tay
func _ha_khan(k: int, p: Vector3, T: float = 0.85, vong: float = 0.02) -> bool:
	var kh: Node3D = mon["khan"]
	var t: Transform3D = _khan_tai("r", p)
	if not await _dua_vat(k, "r", kh, _khan_cam(), Transform3D(t.basis, p + Vector3(0, 0.030, 0)), T, vong, [], 0.90):
		return false
	_khan_hinh(1.0, 0.0, 0.36)
	ba.nam("r", _kg["lot"], 0.36)
	ba.cam_vat(kh, ba.nguon_co_dinh.bind(t), 0.34)
	await ba.cho(0.24)
	return _con(k)


## Chỗ lau: gần chỗ khách vừa đặt cốc nhất mà khăn không quệt vào đĩa gạt tàn
## Trên bàn b còn đồ của khách khác thì tay phải đi vòng cao lên, đồ đang cầm giơ cao hơn
func _ban_dong(b: int, cho: int) -> float:
	return 1.0 if _do_ban(b, cho).size() > 0 else 0.0


func _do_ban(b: int, cho: int) -> Array:          ## chỗ các cốc, chai của người khác trên bàn b
	var r: Array = []
	for i in khach.size():
		if i != cho and GHE[i][0] == b and khach[i]["vat"].size() > 0 and khach[i]["tt"] in ["co", "xong"]:
			r.append(khach[i]["vat"]["n"].global_position)
	return r


func _cho_lau(b: int, dv: Vector3, cho: int) -> Array:          ## [chỗ lau, khoảng trống quanh đó]
	var d: Vector3 = mon["khay_%d" % (b + 1)].global_position
	var tot: float = 1e9
	var kq: Vector3 = dv
	var tranh: Array = []
	for i in khach.size():
		if i != cho and khach[i]["vat"].size() > 0 and khach[i]["tt"] in ["co", "xong"] and GHE[i][0] == b:
			tranh.append(khach[i]["vat"]["n"].global_position)
	var trong_: float = 9.0
	for i in 13:
		for j in 13:
			var p: Vector3 = BAN[b][0] + Basis(Vector3.UP, BAN[b][1]) * Vector3((i - 6) * 0.024, 0, (j - 6) * 0.024)
			p.y = dv.y
			var g: float = Vector2(p.x - dv.x, p.z - dv.z).length() + maxf(0.0, 0.225 - Vector2(p.x - d.x, p.z - d.z).length()) * 20.0
			var h: float = 9.0
			for x in tranh:
				h = minf(h, Vector2(p.x - x.x, p.z - x.z).length())
			g += maxf(0.0, 0.235 - h) * 20.0
			if g < tot:
				tot = g
				kq = p
				trong_ = h
	return [kq, trong_]


func _don_khach(k: int, cho: int) -> bool:
	var v: Dictionary = khach[cho]["vat"]
	var n: Node3D = v["n"]
	var la_tra: bool = khach[cho]["mon"] == "tra"
	# cầm theo khăn lau
	var kh: Node3D = mon["khan"]
	var co_khan: bool = ba.ngoi_w > 0.5
	if co_khan:
		dang = "lay_khan"
		ba.quay_ghe(LAM - 0.15)
		if not _con(k): return false
		if not await _cam_khan(k):
			return false
		_cam_truoc("r", kh, _khan_cam(), Vector3(-0.25, -0.13, 0.31), 0.8, 0.02)
		ba.can_cho({}, 0.8)
		ba.nhin_vat = Callable()
		await ba.cho(0.18)
		if not await _dung(k):
			return false
		_cam_truoc("r", kh, _khan_cam(), Vector3(-0.22, -0.25, 0.23), 0.8, 0.0)          # đứng rồi thì buông tay thấp xuống cho khăn rũ
	var b: int = GHE[cho][0]
	var tam: Vector3 = BAN[b][0]
	var ds: Vector3 = cho_dung(cho)
	dang = "ra_ban"
	if not await _toi(k, ds, _huong_toi(ds, _cho_vat(cho), tam), 0.86, [], {}, 0.27, 0.15):
		return false
	dang = "nhat_coc"
	var dong: float = _ban_dong(b, cho)
	if co_khan and dong > 0.0:          # khăn đang rũ xuống: nhấc tay cầm khăn lên khỏi cốc của người khác
		_cam_truoc("r", kh, _khan_cam(), Vector3(-0.28, 0.0, 0.18), 0.8, 0.0)
	_noi("don")
	n.global_transform = _t(n.global_position)
	var cl: Transform3D = await _chon("l", n, "om", COC_O if la_tra else CHAI_O, LEN, 0.030, [n.global_transform.orthonormalized()], 0.082, 0.35, Callable(), 0.003)
	if not await _lay_mot(k, "l", n, cl, "om", 1.20, 0.10 * dong):
		return false
	_cam_truoc("l", n, cl, Vector3(0.20 + 0.06 * dong, (-0.18 if la_tra else -0.23) + 0.17 * dong, 0.31 - 0.10 * dong), 0.9, 0.05)
	if co_khan:              # lau mấy vòng chỗ vừa ngồi
		dang = "lau_ban"
		var dv: Vector3 = _cho_vat(cho)
		var cl_: Array = _cho_lau(b, dv, cho)
		var tl: Vector3 = cl_[0]
		var R: float = clampf(float(cl_[1]) - 0.185, 0.010, 0.048)          # bàn chật thì lau vòng nhỏ lại, không quệt vào cốc người bên cạnh
		var gl: Array = [0.0]
		ba.nhin_vat = func() -> Vector3: return tl
		if not await _ha_khan(k, tl + Vector3(R, 0.001, 0), 0.85, 0.02 + 0.08 * dong):
			return false
		var kl: Transform3D = kh.global_transform
		var lau: Callable = func() -> Transform3D: return Transform3D(kl.basis.rotated(Vector3.UP, 0.14 * sin(gl[0])), tl + Vector3(cos(gl[0]) * R, 0.001, sin(gl[0]) * R * 0.75))
		ba.cam_vat(kh, lau, 0.10)
		var tw: Tween = create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(x: float) -> void: gl[0] = x, 0.0, TAU * 2.5, 2.6)
		await tw.finished
		if not _con(k):
			return false
		_khan_hinh(0.0, 1.0, 0.42)
		ba.nam("r", _kg["nam"], 0.42)
		await ba.cho(0.06)
		_cam_truoc("r", kh, _khan_cam(), Vector3(-0.22, -0.23, 0.25), 0.9, 0.04 + 0.16 * dong)
	ba.can_cho({}, 0.9)
	ba.nhin_vat = Callable()
	khach[cho] = {"tt": "", "mon": "", "vat": {}}
	await ba.cho(0.45)
	if not await _ngoi(k):
		return false
	if co_khan:
		dang = "cat_khan"
		var treo: Vector3 = mon["thau"].global_position + (Vector3(-0.08, 0.145, 0.14) if la_tra else Vector3(-0.04, 0.09, 0.235))          # tay trái giữ cốc / chai yên trên miệng chậu
		ba.cam_vat(n, ba.nguon_co_dinh.bind(ba.xoay_hop("l", cl, treo)), 0.8)
		if not await _ha_khan(k, CHO_KHAN):
			return false
		ba.tha_vat(kh)
		_khan_hinh(0.0, 0.0, 0.5)
		ba.tha_tay("r", 0.65)
	if la_tra:
		return await _rua_coc(k, v, cl)
	return await _cat_chai(k, v, cl)


## Xoay sang chậu, hắt đá thừa, một tay giữ cốc nghiêng trong nước, tay kia lùa mấy ngón vào kỳ miệng cốc, tráng, vẩy, để lên khay
func _rua_coc(k: int, v: Dictionary, _cl0: Transform3D) -> bool:
	dang = "rua"
	var n: Node3D = v["n"]
	var mn: Vector3 = mon["thau"].global_position + Vector3(0, 0.076, 0)
	ba.nhin_vat = func() -> Vector3: return mn
	ba.quay_ghe(LAM + QUAY_THAU)
	var nb: Basis = ba.the_cuoi().basis
	var yc: float = _huong(n)          # cốc tròn: giữ nguyên hướng đang cầm, chỉ bàn tay xoay lại quanh cốc chứ cốc không quay tít kéo khuỷu theo
	var ng: Callable = func(g: float, y: float) -> Basis:          # nghiêng miệng cốc về phía tay phải một góc g
		var h: Vector3 = (nb * MIENG).normalized()
		return Basis(LEN.cross(h).normalized(), g) * Basis(LEN, y + yc)
	var o_: int = 0
	var co: Array = coc.map(func(x: Dictionary) -> int: return x["o"])
	while o_ in co:
		o_ += 1
	var khay: Vector3 = (mon["khay"].global_transform * _cho_coc(o_)).origin
	var p1: Vector3 = mn + nb * Vector3(-0.03, 0.150, 0.0)
	var p2: Vector3 = mn + nb * Vector3(0.035, -0.004, 0.0)
	var cl: Transform3D = await _chon("l", n, "om", Vector3(0, 0.040, 0), LEN, 0.029, [Transform3D(ng.call(1.10, 0.0), p2), Transform3D(ng.call(1.95, 0.0), p1), _t(khay, yc)], 0.082, 0.35, Callable(), 0.002)
	ba.nam("l", ba.khep_tay("l", _hinh(n), cl, "om"), 0.7)
	ba.dua_tay("l", ba.nguon_vat.bind(n, cl), 0.7, Vector3.ZERO, false)          # sửa lại tay cầm trong lúc đưa sang chậu
	if not await _dua_vat(k, "l", n, cl, Transform3D(ng.call(0.5, 0.0), p1), 1.05, 0.03, [], 0.85):
		return false
	if not await _dua_vat(k, "l", n, cl, Transform3D(ng.call(1.95, 0.0), p1), 0.55, 0.0):
		return false
	v["co_da"] = false
	muc(v, 0.0)
	await ba.cho(0.05)
	var ph: Array = [0.0]
	var nhung: Callable = func() -> Transform3D:
		return Transform3D(ng.call(1.10, 0.30 * sin(ph[0] * 0.5)), p2 + Vector3(0, 0.014 * sin(ph[0]), 0) + nb * Vector3(0.022 * sin(ph[0] * 0.5), 0, 0.010 * sin(ph[0])))
	ba.cam_vat(n, nhung, 0.6)
	# tay phải: ba ngón thọc vào lòng cốc, ngón cái ở ngoài, kẹp thành cốc mà kỳ vòng quanh miệng; ngón co duỗi theo nhịp
	var bt: BanTay = ba.ban_tay["r"]
	var truc: Vector3 = (ng.call(1.10, 0.0) as Basis) * LEN
	var tot: float = 1e9
	var goc_k: float = 0.0
	var dat_tay: Callable = func(a: float) -> Transform3D:          # hệ của cốc: ngón chúc vào miệng, lòng bàn tay quay ra phía thành cốc hướng a
		var ra: Vector3 = Vector3(sin(a), 0, cos(a))
		var B: Basis = NguoiDong._khung(Vector3.DOWN, -ra)
		return Transform3D(B, Vector3(0, 0.162, 0) - ra * 0.020)
	var cx: Array = ba.tinh_cui({"r": Transform3D(Basis(), p2 + truc * 0.162), "l": nhung.call() * cl})
	for i in 36:
		var g: float = 0.0
		for lech in [-0.3, 0.3]:
			g += ba._gia_cam("r", (nhung.call() as Transform3D) * dat_tay.call(i * TAU / 36.0 + lech), cx)
		if g < tot:
			tot = g
			goc_k = i * TAU / 36.0
	if ba.soi: print("      ky r gia %.2f" % tot, " cui ", cx)
	var K: Array = []
	for s_ in [-1.0, 0.0, 1.0]:          # ba dáng: ngón co (gần miệng), giữa, duỗi (sâu trong lòng cốc)
		var X: Transform3D = (dat_tay.call(goc_k) as Transform3D).affine_inverse()
		var d: Array = [[26, 22, 12, 0], [26, 22, 12, 0], [28, 24, 12, 0], [52, 50, 26, 0], [40, 0, 6, 6, 10]]
		for e in [[0, -0.55, 0.062], [1, 0.0, 0.056], [2, 0.55, 0.062], [4, -0.15, 0.080]]:
			var a: float = goc_k + float(e[1]) * (1.0 if bt.s < 0.0 else -1.0) + 0.22 * s_ * (1.0 if e[0] != 4 else -0.6)
			var y: float = float(e[2]) - 0.011 * s_ * (1.0 if e[0] != 4 else -0.5)
			var R: float = lerpf(0.0255, 0.0342, y / 0.095) + (0.0006 if e[0] == 4 else -0.0030)
			d[e[0]] = bt.toi_diem(e[0], d[e[0]], X * Vector3(sin(a) * R, y, cos(a) * R))
		K.append(d)
	var ky: Callable = func() -> Transform3D:
		return n.global_transform.orthonormalized() * dat_tay.call(goc_k + 0.34 * sin(ph[0] * 0.75))
	var ngon: Callable = func() -> Array:
		var x: float = sin(ph[0] * 1.5)
		return NguoiDong.pha_dang(K[1], K[2] if x > 0.0 else K[0], absf(x))
	ba.dua_tay("r", ky, 0.95, Vector3.ZERO, false, Vector3(-0.075, 0.0, 0))
	ba.nam("r", K[1], 0.95, [[14, 14, 8, -2], [14, 14, 8, 0], [16, 16, 8, 2], [50, 48, 26, 0], [30, -8, 20, 0, 0]])
	ba.can_cho({"l": nhung.call() * cl, "r": (nhung.call() as Transform3D) * dat_tay.call(goc_k)}, 0.8)
	await ba.cho(0.92)
	ba.ngon_song["r"] = ngon
	var tw: Tween = create_tween()
	tw.tween_method(func(x: float) -> void: ph[0] = x, 0.0, TAU * 4.0, 4.0)
	await tw.finished
	if not _con(k):
		return false
	ba.tha_tay("r", 0.8, [[10, 12, 8, -2], [10, 12, 8, 0], [12, 14, 8, 2], [30, 30, 16, 0], [24, -10, 20, 0, 0]])
	# nhấc lên, dốc, vẩy hai cái
	var doc: Transform3D = Transform3D(ng.call(2.0, 0.0), p1 + Vector3(0, 0.015, 0))
	if not await _dua_vat(k, "l", n, cl, doc, 0.65, 0.02, [], 0.85):
		return false
	for i in 2:
		if not await _dua_vat(k, "l", n, cl, Transform3D(doc.basis, doc.origin - Vector3(0, 0.040, 0)), 0.15, 0.0):
			return false
		if not await _dua_vat(k, "l", n, cl, doc, 0.19, 0.0):
			return false
	# để lại lên khay ngay bên cạnh
	dang = "cat_coc"
	ba.quay_ghe(LAM)
	ba.nhin_vat = func() -> Vector3: return khay
	if not await _dua_vat(k, "l", n, cl, ba.xoay_hop("l", cl, khay), 1.05, 0.07, [], 1.0, true):
		return false
	ba.tha_vat(n)
	v["o"] = o_
	_doi_cha(n, mon["khay"])
	ba.tha_tay("l", 0.8)
	ba.can_cho({}, 0.8)
	ba.nhin_vat = Callable()
	await ba.cho(0.55)
	return _con(k)


func _cat_chai(k: int, v: Dictionary, cl: Transform3D) -> bool:
	dang = "cat_chai"
	var n: Node3D = v["n"]
	v["het"] = true
	var o: int = v.get("o_cu", 0)
	var d: Transform3D = mon["ket"].global_transform * _cho_chai(o)
	var nguoi: Transform3D = _t(GHE_BA, LAM + QUAY_KET)
	ba.nhin_vat = func() -> Vector3: return d.origin
	var D: Array = _duong_chai(d.origin)
	# đặt chai xuống mép bàn, đổi chỗ nắm lên cổ chai rồi vòng xuống gầm
	if not await _dua_vat(k, "l", n, cl, ba.xoay_hop("l", cl, CHO_PHA), 1.0, 0.04, [], 1.0, true):
		return false
	var cc: Transform3D = await _chon("l", n, "om", Vector3(0, 0.172, 0), LEN, 0.021, [[d, nguoi], [_t(D[1]), nguoi], [_t(CHO_PHA), _tg()]], 0.086, 0.8, func(x: Transform3D) -> bool: return x.origin.y > 0.185, 0.002)
	ba.tha_vat(n)
	n.global_transform = ba.xoay_hop("l", cc, CHO_PHA)
	if not await _lay_mot(k, "l", n, cc, "om", 0.75):
		return false
	ba.quay_ghe(LAM + QUAY_KET)
	var x1: Transform3D = ba.xoay_hop("l", cc, D[2])
	if not await _dua_vat(k, "l", n, cc, x1, 1.25, 0.0, [ba.xoay_hop("l", cc, D[4]), ba.xoay_hop("l", cc, D[3])], 0.86):
		return false
	if not await _dua_vat(k, "l", n, cc, d, 1.35, 0.0, [Transform3D(d.basis, D[1]), Transform3D(d.basis, D[0])], 1.0, true):
		return false
	ba.tha_vat(n)
	n.reparent(mon["ket"], false)
	n.transform = _cho_chai(o)
	v["o"] = o
	ba.tha_tay("l", 0.85)
	ba.can_cho({}, 1.0)
	ba.nhin_vat = Callable()
	ba.quay_ghe(LAM)
	await ba.cho(0.7)
	return _con(k)


# ================================================================ ô
func _dat_o(m: float) -> void:          ## 1 = mở hết, 0 = cụp
	o_mo = m
	var x: MeshInstance3D = mon["o"].get_child(0)
	var t: float = (1.0 - m) * 4.0
	for i in 4:
		var j: int = x.find_blend_shape_by_name("nac_%d" % (i + 1))
		x.set_blend_shape_value(j, clampf(1.0 - absf(t - (i + 1)), 0.0, 1.0))


var o_yaw: float = 0.2
var o_yaw_dem: float = 0.2
var _o_rel: float = 0.0
func _con_chay(m: float) -> float:          ## độ cao con chạy trên cán
	return lerpf(1.07, 2.10, m)


func _o_dem() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, 0.185) * Basis(Vector3.UP, o_yaw_dem), Vector3(-18.13, D0, -10.62))


func _o_ngay() -> Transform3D:
	return _t(DE_O + Vector3(0, 0.10, 0), o_yaw)


func _cam_can(b: String, n: Node3D, h: float, _y: float) -> Transform3D:
	return await _chon(b, n, "can", Vector3(0, h, 0), LEN, 0.0185, [n.global_transform], 0.084, 0.3)


func _lay_o(k: int, p: Vector3, y: float) -> bool:
	dang = "o"
	if not await _toi(k, p, y, 0.95):
		return false
	var n: Node3D = mon["o"]
	var a: Transform3D = await _cam_can("r", n, 0.78, y)
	var b: Transform3D = await _cam_can("l", n, 0.60, y)
	ba.nhin_vat = func() -> Vector3: return n.global_position + Vector3(0, 0.9, 0)
	_nam_vat("r", n, a, "can", 0.85)
	_nam_vat("l", n, b, "can", 0.95)
	ba.can_cho({"r": n.global_transform * a, "l": n.global_transform * b}, 0.85)
	await ba.cho_tay()
	return _con(k)


func _cam_o_di(k: int, T: float = 0.9) -> bool:
	var n: Node3D = mon["o"]
	var tr: Vector3 = ba.global_basis.inverse() * n.global_basis.x
	_o_rel = atan2(-tr.z, tr.x)
	ba.cam_vat(n, ba.nguon_nguc.bind(Transform3D(Basis(Vector3.UP, _o_rel), Vector3(-0.03, -0.90, 0.30))), T)
	ba.can_cho({}, T)
	ba.nhin_vat = Callable()
	await ba.cho(T)
	return _con(k)


func _ra_o(k: int) -> bool:
	if not await _lay_o(k, _o_dem().origin + Vector3(0, 0, -0.34), 0.0):
		return false
	if not await _cam_o_di(k):
		return false
	var y: float = PI
	if not await _toi(k, DE_O + Vector3(0, 0, 0.36), y, 0.82, ["o_de"]):
		return false
	var n: Node3D = mon["o"]
	ba.nhin_vat = func() -> Vector3: return DE_O + Vector3(0, 0.4, 0)
	o_yaw = y + _o_rel
	ba.cam_vat(n, ba.nguon_co_dinh.bind(_t(DE_O + Vector3(0, 0.42, 0), o_yaw)), 0.9)
	await ba.cho(0.80)
	ba.cam_vat(n, ba.nguon_co_dinh.bind(_o_ngay()), 0.8)
	var a: Transform3D = await _cam_can("r", n, 0.78, y)
	ba.can_cho({"r": _o_ngay() * a}, 0.8)
	await ba.cho(0.8)
	if not _con(k):
		return false
	ba.tha_vat(n)
	n.global_transform = _o_ngay()
	return await _bat_o(k, 1.0)


func _bat_o(k: int, toi: float) -> bool:
	var n: Node3D = mon["o"]
	var y: float = PI
	var giu: Transform3D = await _cam_can("l", n, 0.86, y)
	_nam_vat("l", n, giu, "can", 0.6)
	ba.can_cho({}, 0.7)
	var c0: Transform3D = await _cam_can("r", n, 1.10, y)
	var c1: Transform3D = await _cam_can("r", n, 1.38, y)
	var chay: Callable = func() -> Transform3D:
		var h: float = clampf(_con_chay(o_mo) - 0.035, 1.02, 1.38)
		var c: Transform3D = c0.interpolate_with(c1, clampf((h - 1.10) / 0.28, 0.0, 1.0))
		c.origin.y = lerpf(c0.origin.y - 1.10, c1.origin.y - 1.38, clampf((h - 1.10) / 0.28, 0.0, 1.0)) + h
		return n.global_transform.orthonormalized() * c
	ba.dua_tay("r", chay, 0.75, Vector3.ZERO, false, TIEP["can"])
	ba.nam("r", ba.khep_tay("r", _hinh(n), c0, "can"), 0.78, BanTay.mo("can"))
	ba.nhin_vat = func() -> Vector3: return n.global_position + Vector3(0, 1.75, 0)
	await ba.cho(0.74)
	if not _con(k):
		return false
	var tw: Tween = create_tween()
	if toi > 0.5:
		tw.tween_method(_dat_o, 0.0, 0.36, 1.0).set_trans(Tween.TRANS_SINE)
		tw.tween_method(_dat_o, 0.36, 1.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_method(_dat_o, 1.0, 0.36, 0.75).set_trans(Tween.TRANS_SINE)
		tw.tween_method(_dat_o, 0.36, 0.0, 1.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_dat_o(toi)
	if toi > 0.5:
		ba.tha_tay("l", 0.8)
		ba.tha_tay("r", 0.8)
		await ba.cho(0.5)
	ba.nhin_vat = Callable()
	return _con(k)


func _cat_o(k: int) -> bool:
	dang = "o"
	var y: float = PI
	if not await _toi(k, DE_O + Vector3(0, 0, 0.36), y, 0.92, ["o_de"]):
		return false
	if not await _bat_o(k, 0.0):
		return false
	var n: Node3D = mon["o"]
	var a: Transform3D = await _cam_can("r", n, 0.78, y)
	var b: Transform3D = await _cam_can("l", n, 0.60, y)
	_nam_vat("r", n, a, "can", 0.7)
	_nam_vat("l", n, b, "can", 0.7)
	ba.can_cho({"r": n.global_transform * a, "l": n.global_transform * b}, 0.7)
	await ba.cho(0.68)
	ba.cam_vat(n, ba.nguon_co_dinh.bind(_t(DE_O + Vector3(0, 0.42, 0), o_yaw)), 0.9)
	ba.can_cho({}, 0.9)
	await ba.cho(0.76)
	if not _con(k) or not await _cam_o_di(k, 0.6):
		return false
	if not await _toi(k, _o_dem().origin + Vector3(0, 0, -0.34), 0.0, 0.82):
		return false
	o_yaw_dem = _o_rel
	ba.cam_vat(n, ba.nguon_co_dinh.bind(_o_dem()), 1.0)
	ba.can_cho({"r": _o_dem() * a, "l": _o_dem() * b}, 1.0)
	await ba.cho(1.0)
	ba.tha_vat(n)
	n.global_transform = _o_dem()
	ba.tha_tay("l", 0.7)
	ba.tha_tay("r", 0.8)
	ba.can_cho({}, 0.8)
	await ba.cho(0.5)
	return _con(k)


# ================================================================ ghế
func _chong(goc: Vector3, i: int, y: float = 0.2) -> Transform3D:
	return _t(goc + Vector3(0, i * NAC_GHE, 0), y + 0.03 * sin(i * 2.3))


## Nhấc cả chồng: ghế dưới cùng là chính, các ghế trên bám theo
func _gom(ds: Array) -> void:
	for i in range(1, ds.size()):
		_doi_cha(ghe_do[ds[i]], ghe_do[ds[0]])


func _tach(ds: Array) -> void:
	for i in range(1, ds.size()):
		_doi_cha(ghe_do[ds[i]], self)


func _bung_chong(k: int, ds: Array, dich: Transform3D) -> bool:
	_gom(ds)
	var r: bool = await _bung(k, "ghe_%d" % ds[0], dich)
	_tach(ds)
	return r


const DEM_A: Vector3 = Vector3(-14.92, D0 + 0.058 + 0.423, -10.47)
const DEM_B: Vector3 = Vector3(-15.95, D0 + 0.461, -10.50)         ## chồng ghế thứ hai để gọn trên mặt bàn gỗ
const TAM_A: Vector3 = Vector3(-18.30, D0, -11.32)          ## chồng ghế khách để tạm lúc bày
const DS_A: Array = [0, 1, 2, 3, 4, 5, 6]
const DS_B: Array = [13, 12, 11, 10, 7, 9, 8]


func _cho_ghe(i: int) -> Transform3D:
	if i < 7:
		return _t(GHE[i][1], GHE[i][2])
	if i == 7:
		return _tg() * _t(Vector3(0, 0, ba.dang_ngoi["_ghe_z"]))
	if i == 8:
		return _t(Vector3(-20.85, D0, -12.00), 0.0)
	if i == 9:
		return _t(Vector3(-19.76, D0, -12.33), 0.0)
	return _chong(CHONG, DS_B.find(i))


# ================================================================ sáng bày, tối dọn
func bay_san() -> void:
	_doi += 1
	trang = "mo"
	hang_doi.clear()
	_bo_het()
	for t in chuyen_do:
		if mon.has(t):
			mon[t].global_transform = chuyen_do_goc(t, "ngay")
	for i in 14:
		ghe_do[i].global_transform = _cho_ghe(i)
	mon["o"].global_transform = _o_ngay()
	_dat_o(1.0)
	mon["khan"].reparent(self, false)
	mon["khan"].global_transform = _t(CHO_KHAN, 0.2)
	for i in 2:
		mon["khay_%d" % (i + 1)].reparent(self, false)
		mon["khay_%d" % (i + 1)].global_transform = _t(BAN[i][0] + DIA, 0.6 + i)
	_dong_cua_ngay()
	ba.visible = true
	ba.dat_ngoi(_tg())
	_khan_hinh(0.0, 0.0, 0.0)
	_lam(_doi)


func nghi_san() -> void:
	_doi += 1
	trang = "dong"
	hang_doi.clear()
	_bo_het()
	for t in chuyen_do:
		if mon.has(t):
			mon[t].global_transform = chuyen_do_goc(t, "dem")
	for j in 7:
		ghe_do[DS_A[j]].global_transform = _chong(DEM_A, j, 0.0)
		ghe_do[DS_B[j]].global_transform = _chong(DEM_B, j, 0.0)
	mon["o"].global_transform = _o_dem()
	_dat_o(0.0)
	_bo_vao_thau()
	_dong_cua_ngay()
	ba.dat_cho(TRONG, 0.0)
	ba.visible = false


func chuyen_do_goc(t: String, luc: String) -> Transform3D:
	return chuyen_do[t][luc]


func _dong_cua_ngay() -> void:
	_dat_cua(0.0)


func _bo_vao_thau() -> void:
	var th: Node3D = mon["thau"]
	for i in 2:
		mon["khay_%d" % (i + 1)].reparent(th, false)
		mon["khay_%d" % (i + 1)].transform = _t(Vector3(0.0, 0.112 + i * 0.022, 0.0), 0.6 + i)
	mon["khan"].reparent(th, false)
	mon["khan"].transform = _t(Vector3(0.0, 0.160, 0.0), 0.2)
	_khan_hinh(0.0, 0.0, 0.0)


## Trả mọi thứ đang dở về đúng chỗ gốc của nó (cốc úp trên khay, chai trong két, ấm trong giỏ, muôi trong xô)
func _bo_het() -> void:
	ba.bo_vat()
	_rot = {}
	_voi.visible = false
	for i in khach.size():
		var v: Dictionary = khach[i]["vat"]
		if v.has("nap_roi") and is_instance_valid(v["nap_roi"]):
			v["nap_roi"].queue_free()
		khach[i] = {"tt": "", "mon": "", "vat": {}}
	for i in coc.size():
		var c: Dictionary = coc[i]
		c["n"].reparent(mon["khay"], false)
		c["n"].transform = _cho_coc(i)
		c["o"] = i
		c["co_da"] = false
		muc(c, 0.0)
	for i in chai.size():
		var c: Dictionary = chai[i]
		c["n"].reparent(mon["ket"], false)
		c["n"].transform = _cho_chai(i)
		c["o"] = i
		c["het"] = false
		c["nap"].visible = true
		muc(c, 1.0)
	mon["am"].reparent(mon["gio"], false)
	mon["am"].transform = _t(Vector3(0, 0.022, 0), YAW_ROT + QUAY_AM)
	mon["muoi"].reparent(mon["xo_da"], false)
	mon["muoi"].transform = MUOI_NGHI
	for i in 14:
		if ghe_do[i].get_parent() != self:
			ghe_do[i].reparent(self, false)
		_cham(ghe_do[i], true)
	for t in chuyen_do:
		if mon.has(t):
			_cham(mon[t], true)


## Sáng: mở cửa, ra ô, bày bàn ghế, bưng hàng ra, ngồi xuống
func bay_hang() -> void:
	if trang != "dong":
		nghi_san()
	_doi += 1
	var k: int = _doi
	trang = "bay"
	ba.visible = true
	ba.dat_cho(TRONG, PI)
	await ba.cho(0.3)
	if not await _cua_tay(k, true, true): return
	if not await _ra_o(k): return
	if not await _bung_chong(k, DS_A, _t(TAM_A)): return
	if not await _bung_chong(k, DS_B, _t(CHONG, 0.2)): return
	if not await _bung(k, "ban_1", chuyen_do["ban_1"]["ngay"]): return
	if not await _bung(k, "ban_0", chuyen_do["ban_0"]["ngay"]): return
	if not await _bung(k, "ban", chuyen_do["ban"]["ngay"]): return
	for i in [6, 5, 4, 3, 2, 1, 0]:
		if not await _bung(k, "ghe_%d" % i, _cho_ghe(i)): return
	for t in ["ket", "hang", "khay", "thau"]:
		if not await _bung(k, t, chuyen_do[t]["ngay"]): return
	if not await _chia_khay(k): return
	for i in [8, 9, 7]:
		if not await _bung(k, "ghe_%d" % i, _cho_ghe(i)): return
	if not await _bung(k, "xo_da", chuyen_do["xo_da"]["ngay"]): return
	if not await _bung(k, "gio", chuyen_do["gio"]["ngay"]): return
	if not await _cua_tay(k, false, false): return
	if not await _ngoi(k): return
	trang = "mo"
	_lam(k)





## Khay gạt tàn: lấy từ trong thau, đặt ra hai bàn; khăn để lên mặt bàn gỗ
var _kk: Transform3D = Transform3D.IDENTITY
var _kd: Array = []
func _khay_cam() -> Transform3D:          ## kẹp mép đĩa: ngón cái đè trên vành, ba ngón đỡ dưới
	if _kk == Transform3D.IDENTITY:
		var bt: BanTay = ba.ban_tay["r"]
		var g: Array = [[30, 24, 10, 0], [32, 26, 12, 0], [36, 30, 14, 0], [42, 36, 18, 0], [34, 0, 6, 6, 8]]
		var B: Basis = NguoiDong._khung(Vector3(0.10, -0.22, -1.0), Vector3(0.86, 0.50, 0.0))
		var giua: Vector3 = (bt.dau_ngon(4, g[4]) + (bt.dau_ngon(0, g[0]) + bt.dau_ngon(1, g[1])) * 0.5) * 0.5
		_kk = Transform3D(B, Vector3(0.0, 0.012, 0.091) - B * giua)
		var v: Transform3D = _kk.affine_inverse()
		_kd = g.duplicate(true)
		for e in [[4, Vector3(0.002, 0.0160, 0.090)], [0, Vector3(-0.012, 0.0072, 0.089)], [1, Vector3(0.010, 0.0072, 0.090)], [2, Vector3(0.031, 0.0072, 0.084)]]:
			_kd[e[0]] = bt.toi_diem(e[0], g[e[0]], v * (e[1] as Vector3))
		if ba.soi: print("      khay lệch ngón mm ", _kd)
	return _kk


func _lay_khay(k: int, n: Node3D, T: float = 1.0) -> bool:
	var cam: Transform3D = _khay_cam()
	ba.nhin_vat = func() -> Vector3: return n.global_position
	ba.dua_tay("r", ba.nguon_vat.bind(n, cam), T, Vector3.ZERO, false, Vector3(-0.06, 0.01, 0))
	var mo: Array = NguoiDong.pha_dang(_kd, _kd, 0.0)
	mo[4][2] += 16.0
	mo[4][1] -= 8.0
	ba.nam("r", _kd, T * 0.97, mo)
	ba.can_cho({"r": n.global_transform.orthonormalized() * cam}, T)
	await ba.cho(T * 0.95)
	return _con(k)


func _chia_khay(k: int) -> bool:
	dang = "chia_khay"
	var kh: Node3D = mon["khan"]
	var canh: Vector3 = Vector3(-20.30, 0, -11.95)          # đứng chỗ sẽ ngồi, trước mặt bàn
	_doi_cha(kh, self)
	if not await _toi(k, canh, LAM): return false
	if not await _cam_khan(k): return false
	if not await _ha_khan(k, CHO_KHAN, 0.9): return false
	ba.tha_vat(kh)
	_khan_hinh(0.0, 0.0, 0.5)
	ba.tha_tay("r", 0.6)
	for i in [1, 0]:
		var n: Node3D = mon["khay_%d" % (i + 1)]
		if not await _toi(k, canh, LAM): return false
		_doi_cha(n, self)
		n.global_transform = ba.xoay_hop("r", _khay_cam(), n.global_position)
		if not await _lay_khay(k, n): return false
		_cam_truoc("r", n, _khay_cam(), Vector3(-0.15, -0.22, 0.34), 0.8, 0.06)
		ba.can_cho({}, 0.8)
		ba.nhin_vat = Callable()
		await ba.cho(0.40)
		var tam: Vector3 = BAN[i][0]
		var ds: Vector3 = cho_dung(0 if i == 0 else 3)
		if not await _toi(k, ds, atan2(tam.x - ds.x, tam.z - ds.z), 0.80): return false
		if not await _dua_vat(k, "r", n, _khay_cam(), ba.xoay_hop("r", _khay_cam(), tam + DIA), 1.0, 0.05, [], 1.0, true): return false
		ba.tha_vat(n)
		ba.tha_tay("r", 0.8)
		ba.can_cho({}, 0.9)
		ba.nhin_vat = Callable()
		await ba.cho(0.5)
	return _con(k)


## Tối: thu khay, hàng, ghế, bàn, ô; vào nhà đóng cửa
func don_hang() -> void:
	if trang != "mo":
		bay_san()
	_doi += 1
	var k: int = _doi
	trang = "don"
	ba.bo_vat()
	_noi("nghi")
	if not await _dung(k): return
	if not await _bung(k, "ghe_7", _chong(CHONG, 4)): return
	if not await _cua_tay(k, true, false): return
	var th: Node3D = mon["thau"]
	for i in [0, 1]:
		var n: Node3D = mon["khay_%d" % (i + 1)]
		var tam: Vector3 = BAN[i][0]
		var ds: Vector3 = cho_dung(0 if i == 0 else 3)
		dang = "thu_khay"
		if not await _toi(k, ds, atan2(tam.x - ds.x, tam.z - ds.z)): return
		n.global_transform = ba.xoay_hop("r", _khay_cam(), n.global_position)
		if not await _lay_khay(k, n): return
		_cam_truoc("r", n, _khay_cam(), Vector3(-0.15, -0.22, 0.34), 0.8, 0.06)
		ba.can_cho({}, 0.8)
		ba.nhin_vat = Callable()
		await ba.cho(0.40)
		if not await _toi(k, Vector3(-20.30, 0, -11.95), LAM, 0.80): return
		if not await _dua_vat(k, "r", n, _khay_cam(), ba.xoay_hop("r", _khay_cam(), th.global_position + Vector3(0, 0.112 + i * 0.022, 0)), 0.95, 0.05, [], 1.0, true): return
		ba.tha_vat(n)
		_doi_cha(n, th)
		ba.tha_tay("r", 0.6)
		ba.can_cho({}, 0.7)
		ba.nhin_vat = Callable()
	var kh: Node3D = mon["khan"]
	dang = "thu_khan"
	if not await _toi(k, Vector3(-20.30, 0, -11.95), LAM, 0.80): return
	if not await _cam_khan(k): return
	if not await _dua_vat(k, "r", kh, _khan_cam(), Transform3D(_khan_tai("r", th.global_position).basis, th.global_position + Vector3(0, 0.185, 0)), 0.95, 0.04): return
	ba.tha_vat(kh)
	_doi_cha(kh, th)
	_khan_hinh(0.0, 0.0, 0.35)
	create_tween().tween_property(kh, "position:y", 0.160, 0.25)
	ba.tha_tay("r", 0.7)
	ba.can_cho({}, 0.8)
	ba.nhin_vat = Callable()
	await ba.cho(0.5)
	for t in ["gio", "xo_da"]:
		if not await _bung(k, t, chuyen_do[t]["dem"]): return
	for i in [9, 8]:
		if not await _bung(k, "ghe_%d" % i, _chong(CHONG, DS_B.find(i))): return
	for t in ["thau", "khay", "hang", "ket"]:
		if not await _bung(k, t, chuyen_do[t]["dem"]): return
	for i in [0, 1, 2, 3, 4, 5, 6]:
		if not await _bung(k, "ghe_%d" % i, _chong(TAM_A, i, 0.0)): return
	if not await _bung(k, "ban_0", chuyen_do["ban_0"]["dem"]): return
	if not await _bung(k, "ban_1", chuyen_do["ban_1"]["dem"]): return
	if not await _bung(k, "ban", chuyen_do["ban"]["dem"]): return
	if not await _bung_chong(k, DS_A, _t(DEM_A)): return
	if not await _bung_chong(k, DS_B, _t(DEM_B)): return
	if not await _cat_o(k): return
	if not await _toi(k, Vector3(CUA.x, 0, -9.35), PI, 0.86, [], {}, 0.20): return
	if not await _cua_tay(k, false, true): return
	dang = "ve"
	if not await _toi(k, TRONG, 0.0): return
	await ba.cho(0.3)
	if not _con(k): return
	nghi_san()
	if not _den_gio_nghi:              # trời lại sáng trong lúc đang dọn
		bay_hang()


# ================================================================ vòng việc trong ngày
func _lam(k: int) -> void:
	while _con(k) and trang == "mo":
		if hang_doi.size() > 0:
			var uu: int = 0
			while uu < hang_doi.size() and hang_doi[uu][0] != "phuc_vu":          # có người đang đợi nước thì làm nước trước, dọn bàn sau
				uu += 1
			var v: Array = hang_doi.pop_at(uu if uu < hang_doi.size() else 0)
			var ok: bool = false
			viec = true
			_dang_cho = v[1]
			if v[0] == "phuc_vu":
				ok = await _phuc_vu(k, v[1])
			else:
				ok = await _don_khach(k, v[1])
			viec = false
			if not ok:
				return
		else:
			if ba.ngoi_w < 0.5:
				if not await _ngoi(k):
					return
			elif _den_gio_nghi and khach.all(func(x: Dictionary) -> bool: return x["tt"] == ""):
				don_hang()
				return
			await get_tree().process_frame


var _den_gio_nghi: bool = false
var _dang_cho: int = -1                    ## đang phục vụ / dọn cho ghế nào
var viec: bool = false                     ## đang dở một việc phục vụ


func dat_gio(h: float, nhay: bool) -> void:
	var mo: bool = h >= GIO_MO and h < GIO_DONG
	_den_gio_nghi = not mo
	var xa: bool = bd.nguoi != null and bd.nguoi.global_position.distance_to(GHE_BA) > 60.0
	if trang == "" or nhay or xa:
		if mo and trang != "mo":
			bay_san()
		elif not mo and trang != "dong":
			nghi_san()
	elif mo and trang == "dong":
		bay_hang()


# ================================================================ dòng nước rót
func _process(_dt: float) -> void:
	if _rot.size() == 0:
		_voi.visible = false
		return
	var a: Node3D = _rot["am"]
	var c: Dictionary = _rot["coc"]
	var p: Vector3 = a.global_transform * Vector3(0, 0.170, 0.138)
	var q: Vector3 = c["n"].global_position + Vector3(0, c["day"] + c["cao"] * c["muc"], 0)
	q.x = lerpf(p.x, q.x, 0.8)
	q.z = lerpf(p.z, q.z, 0.8)
	var d: Vector3 = p - q
	_voi.visible = true
	var y: Vector3 = d.normalized()
	var x: Vector3 = y.cross(Vector3.FORWARD).normalized()
	_voi.global_transform = Transform3D(Basis(x, y * d.length(), x.cross(y)), (p + q) * 0.5)
